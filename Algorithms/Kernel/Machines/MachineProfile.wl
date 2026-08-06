(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[MachineProfile]
PackageExported[MachineState]


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[sysctlString]
PackageScoped[sysctlNumber]


(* ::Section:: *)
(*UsageMessages*)


MachineProfile::usage = "MachineProfile[] gives a structured hardware descriptor of the current machine, including a stable \"MachineID\" derived from the hardware tuple. MachineProfile[\"Refresh\"] re-detects; MachineProfile[\"Ceilings\"] gives measured performance ceilings."
MachineState::usage = "MachineState[] gives the volatile machine state (OS build, governor, mitigations, process memory) recorded alongside each measurement."


(* ::Section:: *)
(*Function Definitions*)


(* Structured hardware descriptor — nothing like it exists in the language
   ($SystemID cannot distinguish an M1 from an M4; docs/PRIOR-ART.md section 5).

   Two-level identity (docs/REVIEW.md): the stable hardware tuple keys the machine;
   volatile patch state lives in MachineState[], recorded per measurement —
   hashing everything into one id orphans a fleet's measurements at every patch.

   Cache hierarchy is PER CORE TYPE: a flat hierarchy mis-describes every hybrid
   CPU (M3 Max: P-cores L1d 128KB / L2 16MB per 6-core cluster; E-cores 64KB /
   4MB per 4). Apple Silicon exposes no microcode: the key is (cpufamily, model,
   OS build). Per-field provenance in "DescriptorSource"; VM topology untrusted. *)

$machineProfileCache = None

MachineProfile[] := ($machineProfileCache = Replace[$machineProfileCache, None :> detectProfile[]])

MachineProfile["Refresh"] := ($machineProfileCache = None; MachineProfile[])

MachineProfile["Ceilings"] := MachineCeilings[]

detectProfile[] := Switch[$OperatingSystem,
	"MacOSX", macProfile[],
	"Unix", linuxProfile[],
	_, fallbackProfile[]
]

(* ---- macOS ---- *)

$sysctlCache = None

sysctlAll[] := ($sysctlCache = Replace[$sysctlCache, None :> Replace[
	runCommand["Sysctl", "-a"], {
		out_String :> Association @ Cases[
			StringSplit[out, "\n"],
			line_ /; StringContainsQ[line, ": "] :> Rule @@ StringSplit[line, ": ", 2]
		],
		_ :> <||>
	}]])

sysctlString[key_String] := Replace[Lookup[sysctlAll[], key], {
	value_String :> StringTrim[value],
	_ :> Missing["NotAvailable", key]
}]

sysctlNumber[key_String] := Replace[sysctlString[key], {
	value_String /; StringMatchQ[value, NumberString] :> ToExpression[value],
	_ :> Missing["NotAvailable", key]
}]

macPerfLevel[level_Integer] :=
	With[{prefix = "hw.perflevel" <> IntegerString[level] <> "."},
		DeleteMissing @ <|
			"Name" -> sysctlString[prefix <> "name"],
			"PhysicalCores" -> sysctlNumber[prefix <> "physicalcpu"],
			"LogicalCores" -> sysctlNumber[prefix <> "logicalcpu"],
			"L1DataBytes" -> sysctlNumber[prefix <> "l1dcachesize"],
			"L1InstructionBytes" -> sysctlNumber[prefix <> "l1icachesize"],
			"L2Bytes" -> sysctlNumber[prefix <> "l2cachesize"],
			"CoresPerL2" -> sysctlNumber[prefix <> "cpusperl2"]
		|>
	]

macProfile[] := Module[{levelCount, levels, virtualized},
	levelCount = Replace[sysctlNumber["hw.nperflevels"], _Missing -> 1];
	levels = DeleteCases[Table[macPerfLevel[i], {i, 0, levelCount - 1}], <||>];
	virtualized = sysctlNumber["kern.hv_vmm_present"] === 1;
	assembleProfile[<|
		"Class" -> "CPU",
		"Model" -> sysctlString["machdep.cpu.brand_string"],
		"CPUFamily" -> sysctlString["hw.cpufamily"],
		"Architecture" -> $ProcessorType,
		"MicrocodeOrFirmware" -> Missing["NotExposed", "AppleSilicon"],
		"Cores" -> perfLevelAssociation[levels, {"PhysicalCores", "LogicalCores"}],
		"CacheHierarchy" -> perfLevelAssociation[levels, {"L1DataBytes", "L1InstructionBytes", "L2Bytes", "CoresPerL2"}],
		"CacheLineBytes" -> sysctlNumber["hw.cachelinesize"],
		"MemoryBytes" -> sysctlNumber["hw.memsize"],
		"Virtualization" -> If[virtualized, <|"Detected" -> True|>, None],
		"TopologyTrust" -> If[virtualized, "Untrusted", "Trusted"],
		"DescriptorSource" -> "Sysctl",
		"RawDump" -> Compress[sysctlAll[]]
	|>]
]

perfLevelAssociation[levels_List, keys_List] := Association @ MapIndexed[
	Replace[Lookup[#1, "Name"], _Missing :> "Level" <> IntegerString[First[#2]]] -> KeyTake[#1, keys] &,
	levels
]

(* ---- Linux ---- *)

readFile[path_String] := Quiet @ Check[StringTrim @ ReadString[path], Missing["NotAvailable", path]]

firstMatch[content_String, rule_] :=
	Replace[StringCases[content, rule, 1], {{match_} :> match, {} :> Missing["NotAvailable"]}]

linuxCacheIndex[dir_String] :=
	With[{level = readFile[FileNameJoin[{dir, "level"}]], type = readFile[FileNameJoin[{dir, "type"}]]},
		("L" <> Replace[level, _Missing -> "?"] <> Switch[type, "Data", "d", "Instruction", "i", _, ""]) ->
			DeleteMissing @ <|
				"Size" -> readFile[FileNameJoin[{dir, "size"}]],
				"SharedCPUs" -> readFile[FileNameJoin[{dir, "shared_cpu_list"}]],
				"LineBytes" -> Replace[readFile[FileNameJoin[{dir, "coherency_line_size"}]],
					value_String :> Quiet @ Check[ToExpression[value], Missing["Unparsed", value]]]
			|>
	]

linuxProfile[] := Module[{cpuinfo, lscpu, parsed, virtualization},
	cpuinfo = Replace[readFile["/proc/cpuinfo"], _Missing -> ""];
	lscpu = runCommand["lscpu", "-J"];
	parsed = Replace[lscpu, {
		out_String :> Quiet @ Check[
			Association @ Map[Lookup[#, "field"] -> Lookup[#, "data"] &,
				Lookup[Developer`ReadRawJSONString[out], "lscpu", {}]],
			<||>
		],
		_ :> <||>
	}];
	virtualization = Replace[runCommand["systemd-detect-virt"], out_String :> StringTrim[out]];
	assembleProfile[<|
		"Class" -> "CPU",
		"Model" -> Lookup[parsed, "Model name:", firstMatch[cpuinfo, "model name\t: " ~~ model : Except["\n"] .. :> model]],
		"Architecture" -> $ProcessorType,
		"MicrocodeOrFirmware" -> firstMatch[cpuinfo, "microcode\t: " ~~ code : Except["\n"] .. :> code],
		"Cores" -> <|"Default" -> <|"LogicalCores" -> $ProcessorCount|>|>,
		"CacheHierarchy" -> <|"Default" -> Association[
			linuxCacheIndex /@ FileNames["index*", "/sys/devices/system/cpu/cpu0/cache"]
		]|>,
		"MemoryBytes" -> Round[$SystemMemory],
		"Mitigations" -> Association @ Map[
			FileBaseName[#] -> readFile[#] &,
			FileNames["*", "/sys/devices/system/cpu/vulnerabilities"]
		],
		"Virtualization" -> Replace[virtualization, {
			kind_String /; kind =!= "none" :> <|"Detected" -> True, "Kind" -> kind|>,
			_ :> None
		}],
		"TopologyTrust" -> Replace[virtualization, {kind_String /; kind =!= "none" :> "Untrusted", _ :> "Trusted"}],
		"DescriptorSource" -> "LinuxSysfs",
		"RawDump" -> Compress[<|"cpuinfo" -> cpuinfo, "lscpu" -> lscpu|>]
	|>]
]

(* ---- fallback ---- *)

fallbackProfile[] := assembleProfile[<|
	"Class" -> "CPU",
	"Model" -> $ProcessorType,
	"Architecture" -> $ProcessorType,
	"Cores" -> <|"Default" -> <|"LogicalCores" -> $ProcessorCount|>|>,
	"MemoryBytes" -> Round[$SystemMemory],
	"TopologyTrust" -> "Untrusted",
	"DescriptorSource" -> "KernelBuiltins"
|>]

(* ---- assembly ---- *)

assembleProfile[fields_Association] := Join[
	<|
		"SystemID" -> $SystemID,
		"OperatingSystem" -> $OperatingSystem,
		"KernelVersion" -> $Version
	|>,
	fields,
	<|"MachineID" -> "WAR-M-" <> IntegerString[
		Hash[
			KeyTake[fields, {"Model", "CPUFamily", "Architecture", "Cores", "CacheHierarchy", "MemoryBytes"}],
			"SHA256"
		],
		16, 16
	]|>
]

(* One-minute load average, as a fraction of the logical core count. Contention
   is measurement provenance, not trivia: a ceiling measured on a busy machine
   is silently wrong forever, and this study caught exactly that (a cached fp64
   ceiling 7.15 times below the idle-machine value, taken while a dozen agents
   were running). Recording it makes a poisoned record self-identifying. *)
loadAverage[] := Replace[
	Quiet @ Check[
		Switch[$OperatingSystem,
			"MacOSX" | "Unix",
				ToExpression @ First @ StringCases[
					runCommand["uptime"],
					"load average" ~~ ("s" | "") ~~ ": " ~~ value : NumberString :> value
				],
			_, Missing["NotAvailable"]
		],
		Missing["NotAvailable"]
	],
	value_ ? NumericQ :> value
]

MachineState[] := DeleteMissing @ <|
	"OSBuild" -> Switch[$OperatingSystem,
		"MacOSX", sysctlString["kern.osversion"],
		"Unix", readFile["/proc/version"],
		_, Missing["NotAvailable"]
	],
	"LoadAverage" -> loadAverage[],
	"LoadPerCore" -> Replace[loadAverage[], value_ ? NumericQ :> Round[value / Max[$ProcessorCount, 1], 0.01]],
	"Governor" -> Switch[$OperatingSystem,
		"Unix", readFile["/sys/devices/system/cpu/cpu0/cpufreq/scaling_governor"],
		_, Missing["NotAvailable"]
	],
	"WolframVersion" -> $Version,
	"ProcessMemoryBytes" -> MemoryInUse[],
	"Timestamp" -> DateObject[TimeZone -> "UTC"]
|>
