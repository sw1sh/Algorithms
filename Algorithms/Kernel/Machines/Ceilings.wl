(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[MachineCeilings]


(* ::Section:: *)
(*PackageScoped*)


(* the read-time upgrade for a ceilings record, shared so a layer that embeds
   one (a study snapshot, a remote worker record) normalizes it the same way *)
PackageScoped[upgradeCeilings]


(* ::Section:: *)
(*UsageMessages*)


MachineCeilings::usage = "MachineCeilings[] gives measured performance ceilings of the current machine (floating-point peak, memory-bandwidth ladder, pointer-chase latency, branch-predictability delta), cached per machine and suite version. MachineCeilings[\"Refresh\"] re-measures. Records read back are given in the current schema form whatever form they were stored in; nothing on disk is rewritten."


(* ::Section:: *)
(*Function Definitions*)


(* Measured machine ceilings. No canonical, citable, versioned record of these
   exists anywhere: every roofline plot re-derives them inconsistently
   (docs/PRIOR-ART.md section 3.2). v0 ships "WL-CEIL-v1": ceilings achievable from
   the Wolfram kernel, kernel-relative by construction and graded QualityLevel 1;
   the C-microkernel suite is a v1 deliverable. Records are append-only, keyed
   by (MachineID, suite version).

   Units follow docs/dev/units.md: the throughput, bandwidth, latency and timing
   ceilings are quantities, the quality level and the branch ratio are
   dimensionless, and records read back in the current schema whatever form they
   were written in (upgradeCeilings below). *)

$ceilingsSuite = "WL-CEIL-v1"

(* The NEWEST matching record wins. Picking an arbitrary one (directory order)
   meant a re-measurement could never supersede a bad reading, so a ceiling
   taken under load stayed authoritative forever. Records are append-only, so
   superseding is exactly the intended mechanism. *)
MachineCeilings[] := Module[{machineID = Lookup[MachineProfile[], "MachineID"], matching},
	matching = Select[
		upgradeCeilings /@ Cases[storeRead["ceilings", #] & /@ storeIDs["ceilings"], _Association],
		#["Machine"] === machineID && #["Suite"] === $ceilingsSuite &
	];
	If[matching === {},
		MachineCeilings["Refresh"],
		Last @ SortBy[matching, AbsoluteTime @ Lookup[#, "Timestamp", DateObject[{1900}]] &]
	]
]

MachineCeilings["Refresh"] := Module[{record},
	record = upgradeCeilings @ <|
		"Suite" -> $ceilingsSuite,
		"Machine" -> Lookup[MachineProfile[], "MachineID"],
		"MachineState" -> MachineState[],
		"PeakThroughput" -> floatingPointPeak[],
		"AchievableBandwidth" -> bandwidthLadder[],
		"PointerChase" -> pointerChase[],
		"BranchDelta" -> branchDelta[],
		"QualityLevel" -> 1,
		"Timestamp" -> DateObject[TimeZone -> "UTC"]
	|>;
	storeAppend["ceilings", "WAR-CEIL-", record];
	record
]

(* ---- the read-time upgrade (docs/dev/units.md rule 6) ----

   The ceilings records already on disk were written before the convention: they
   carry no schema version, the two BranchDelta timings are bare seconds under
   unit-suffixed names, and the nested MachineState reports process memory as a
   bare byte count. Reading routes every record through the shared upgradeRecord,
   which stamps the schema version and normalizes the keys it owns; BranchDelta
   is a ceilings-only sub-record, so its two renames happen here first, and the
   byte fields go through the machine layer's own upgradeByteFields. Writing
   takes the same route, so the version has one source. Nothing on disk is
   rewritten: the contention-poisoned reading this study superseded still reads,
   which is how it stays auditable. *)

$branchDeltaRenames = <|
	"PredictableSeconds" -> "PredictableTime",
	"UnpredictableSeconds" -> "UnpredictableTime"
|>

(* MapAt, not Append: an appended key moves to the end of the record, and the
   field order is what a reader of a stored record sees *)
upgradeCeilings[record_Association] := upgradeRecord @ upgradeByteFields @ If[
	AssociationQ @ Lookup[record, "BranchDelta"],
	MapAt[upgradeBranchDelta, record, Key["BranchDelta"]],
	record
]

upgradeBranchDelta[delta_Association] := Association @ KeyValueMap[
	With[{key = Lookup[$branchDeltaRenames, #1, #1]},
		key -> If[MemberQ[Values[$branchDeltaRenames], key], asBranchTime[#2], #2]
	] &,
	delta
]

(* a v2 quantity stays put, a v1 bare number means seconds, and the ratio and
   the kernel name are not times at all *)
asBranchTime[value : (_Quantity | _?NumberQ)] := toTimeQuantity[value]
asBranchTime[other_] := other

(* fp64 peak through BLAS: 2 n^3 flops in a dense matrix product *)
floatingPointPeak[] := Module[{n = 1024, a, b, seconds},
	BlockRandom[
		a = RandomReal[1, {n, n}];
		b = RandomReal[1, {n, n}],
		RandomSeeding -> 0
	];
	a . b; (* warm *)
	seconds = bestOf[a . b];
	<|"fp64" -> Quantity[2. n^3 / seconds / 10.^9, "Gigaflops"], "Kernel" -> "DenseDot1024"|>
]

(* streaming-read bandwidth at footprints spanning the cache hierarchy *)
bandwidthLadder[] := Association @ Map[
	Function[bytes,
		Module[{length = Max[Round[bytes / 8], 128], vector, repetitions, seconds},
			BlockRandom[vector = RandomReal[1, length], RandomSeeding -> 0];
			Total[vector]; (* warm *)
			repetitions = Max[1, Round[10.^7 / length]];
			seconds = bestOf[Do[Total[vector], {repetitions}]] / repetitions;
			IntegerString[bytes] -> Quantity[length * 8. / seconds / 10.^9, "Gigabytes" / "Seconds"]
		]
	],
	{32*^3, 256*^3, 4*^6, 64*^6, 512*^6}
]

(* dependent-load walk over a random permutation. The WVM loop overhead (a few
   nanoseconds per iteration) is significant against L1/L2 latencies, so only
   DRAM-scale footprints are meaningful; the record says so. *)
chaseKernel = Compile[{{permutation, _Integer, 1}, {steps, _Integer}},
	Module[{position = 1},
		Do[position = Compile`GetElement[permutation, position], {steps}];
		position
	],
	RuntimeOptions -> "Speed"
]

pointerChase[] := Append[
	Association @ Map[
		Function[bytes,
			Module[{length = Max[Round[bytes / 8], 64], permutation, steps, seconds},
				BlockRandom[permutation = PermutationList[RandomPermutation[length]], RandomSeeding -> 0];
				steps = Max[10^6, 4 length];
				chaseKernel[permutation, 10^4]; (* warm *)
				seconds = bestOf[chaseKernel[permutation, steps], 3];
				IntegerString[bytes] -> Quantity[seconds / steps * 10.^9, "Nanoseconds"]
			]
		],
		{4*^6, 64*^6, 512*^6}
	],
	"Caveat" -> "includes WVM loop overhead; meaningful at DRAM-scale footprints only"
]

branchKernel = Compile[{{values, _Integer, 1}},
	Module[{count = 0},
		Do[If[Compile`GetElement[values, i] > 0, count += 1], {i, Length[values]}];
		count
	],
	RuntimeOptions -> "Speed"
]

(* identical work, opposite branch predictability *)
branchDelta[] := Module[{n = 10^6, sorted, shuffled, predictable, unpredictable},
	sorted = Join[ConstantArray[-1, n/2], ConstantArray[1, n/2]];
	BlockRandom[shuffled = RandomSample[sorted], RandomSeeding -> 0];
	branchKernel[sorted]; branchKernel[shuffled]; (* warm *)
	predictable = bestOf[branchKernel[sorted]];
	unpredictable = bestOf[branchKernel[shuffled]];
	<|
		"PredictableTime" -> Quantity[predictable, "Seconds"],
		"UnpredictableTime" -> Quantity[unpredictable, "Seconds"],
		"Ratio" -> unpredictable / predictable,   (* dimensionless *)
		"Kernel" -> "WVMConditionalSum"
	|>
]
