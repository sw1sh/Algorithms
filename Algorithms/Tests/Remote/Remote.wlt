BeginTestSection["Remote"]

(* isolate the store: an external measurement record is stamped with the local
   machine identity, which runs and stores a calibration *)
Wolfram`Algorithms`$AlgorithmsDataDirectory = CreateDirectory[];

(* The C template needs a working compiler. When the machine running the tests
   has none, the compiler-dependent assertions are skipped and the reason is
   recorded in $cCompilerSkipReason rather than reported as a failure. *)
$cCompilerProbe = Quiet @ Check[RunProcess[{"cc", "--version"}], $Failed];
$cCompilerAvailable = AssociationQ[$cCompilerProbe] && $cCompilerProbe["ExitCode"] === 0;
$cCompilerSkipReason = If[TrueQ[$cCompilerAvailable], None, "NoWorkingCCompilerAtCC"];
If[! TrueQ[$cCompilerAvailable],
	Print["SKIP\tC-template assertions\t", $cCompilerSkipReason]
];

(* a trivial kernel: a size-dependent loop the timed call runs in-process *)
$cSetup = "static long trivial_kernel(long n) { long s = 0, i; for (i = 0; i < n; i++) { s += i; } return s; }";
$cCall = "algorithm_sink = trivial_kernel(algorithm_input)";

VerificationTest[
	If[TrueQ[$cCompilerAvailable], $cCompilerSkipReason === None, StringQ[$cCompilerSkipReason]],
	True,
	TestID -> "C-Compiler-Availability-Is-Recorded"
]

VerificationTest[
	If[TrueQ[$cCompilerAvailable],
		Module[{record = ExternalBenchmark["C", $cSetup, $cCall, "Input" -> "1000", "Repetitions" -> 3]},
			{
				record["Status"],
				Length[record["Timings"]],
				record["Environment", "Language"]
			}
		],
		(* skipped: see $cCompilerSkipReason *)
		{"OK", 3, "C"}
	],
	{"OK", 3, "C"},
	TestID -> "C-Template-Compiles-Runs-And-Reports-Status-OK"
]

(* the external program prints bare numbers of seconds; the units are applied
   at the boundary where the JSON becomes a record, so the record a caller sees
   is v2 whatever the transport could carry *)
VerificationTest[
	If[TrueQ[$cCompilerAvailable],
		Module[{record = ExternalBenchmark["C", $cSetup, $cCall, "Input" -> "1000", "Repetitions" -> 3]},
			{
				MatchQ[record["Timings"], _QuantityArray],
				QuantityUnit[Median[record["Timings"]]],
				MatchQ[record["ColdTime"], Quantity[_?NumericQ, "Seconds"]],
				Positive[record["ColdTime"] / Quantity[1, "Seconds"]],
				KeyExistsQ[record, "ColdSeconds"]
			}
		],
		(* skipped: see $cCompilerSkipReason *)
		{True, "Seconds", True, True, False}
	],
	{True, "Seconds", True, True, False},
	TestID -> "C-Record-Carries-Times-As-Quantities"
]

VerificationTest[
	If[TrueQ[$cCompilerAvailable],
		Module[{record = ExternalBenchmark["C", $cSetup, $cCall, "Input" -> "1000", "Repetitions" -> 3]},
			{
				record["Methodology", "Clock"],
				record["Methodology", "Bridge"],
				record["Phase"],
				record["SchemaVersion"],
				StringStartsQ[record["Machine"], "WAR-M-"]
			}
		],
		(* skipped: see $cCompilerSkipReason *)
		{"clock_gettime(CLOCK_MONOTONIC)", "NotTimed", "WarmFirst", 2, True}
	],
	{"clock_gettime(CLOCK_MONOTONIC)", "NotTimed", "WarmFirst", 2, True},
	TestID -> "C-Record-Carries-The-Python-Template-Fields"
]

(* counts inside Methodology stay plain, the timing floor is a quantity, and the
   option takes either a quantity or a bare number of seconds *)
VerificationTest[
	If[TrueQ[$cCompilerAvailable],
		Module[{
			fromQuantity = ExternalBenchmark["C", $cSetup, $cCall, "Input" -> "1000", "Repetitions" -> 2,
				"MinimumBatchTime" -> Quantity[1, "Milliseconds"]]["Methodology"],
			fromNumber = ExternalBenchmark["C", $cSetup, $cCall, "Input" -> "1000", "Repetitions" -> 2,
				"MinimumBatchTime" -> 0.001]["Methodology"]
		},
			{
				MatchQ[fromQuantity["MinimumBatchTime"], Quantity[_?NumericQ, "Seconds"]],
				fromQuantity["MinimumBatchTime"] == Quantity[1, "Milliseconds"],
				fromNumber["MinimumBatchTime"] == fromQuantity["MinimumBatchTime"],
				IntegerQ[fromQuantity["BatchSize"]],
				fromQuantity["Batches"]
			}
		],
		(* skipped: see $cCompilerSkipReason *)
		{True, True, True, True, 2}
	],
	{True, True, True, True, 2},
	TestID -> "C-Timing-Floor-Option-Takes-A-Quantity-Or-Bare-Seconds"
]

VerificationTest[
	If[TrueQ[$cCompilerAvailable],
		Module[{environment = ExternalBenchmark["C", $cSetup, $cCall, "Input" -> "1000", "Repetitions" -> 3]["Environment"]},
			{
				StringQ[environment["CompilerIdentification"]] && StringLength[environment["CompilerIdentification"]] > 0,
				MemberQ[environment["CompilerOptions"], "-O3"],
				environment["InputSize"]
			}
		],
		(* skipped: see $cCompilerSkipReason *)
		{True, True, 1000}
	],
	{True, True, 1000},
	TestID -> "C-Record-Carries-Compiler-Identification-Flags-And-Input-Size"
]

VerificationTest[
	If[TrueQ[$cCompilerAvailable],
		MatchQ[
			ExternalBenchmark["C", "this is not valid c;", $cCall, "Repetitions" -> 2],
			Failure["CompilationFailed", data_Association /;
				StringQ[data["StandardError"]] && StringLength[data["StandardError"]] > 0]
		],
		(* skipped: see $cCompilerSkipReason *)
		True
	],
	True,
	TestID -> "C-Compilation-Failure-Gives-A-Failure-Carrying-Stderr"
]

VerificationTest[
	MatchQ[
		ExternalBenchmark["C", "", "algorithm_sink = 1", "Compiler" -> "wolfram-algorithms-no-such-compiler"],
		Failure["CompilerNotFound", _Association]
	],
	True,
	TestID -> "Absent-C-Compiler-Gives-A-Typed-Failure"
]

VerificationTest[
	ExternalBenchmark["Julia", "", "1 + 1"],
	Failure["UnsupportedLanguage", <|"Language" -> "Julia"|>],
	{ExternalBenchmark::lang},
	TestID -> "Unsupported-Language-Gives-A-Typed-Failure"
]

VerificationTest[
	Lookup[Options[ExternalBenchmark],
		{"Repetitions", "Warmup", "Input", "Compiler", "CompilerOptions", "MinimumBatchTime"}],
	{20, 2, "None", Automatic, {"-O3", "-march=native"}, Quantity[0.01, "Seconds"]},
	TestID -> "ExternalBenchmark-Option-Defaults"
]

VerificationTest[
	Lookup[Options[AlgorithmBenchmarkRemote],
		{"Map", TimeConstraint, "Repetitions", "Warmup", "PacletInstall"}],
	{False, Quantity[20, "Minutes"], 20, 2, Automatic},
	TestID -> "AlgorithmBenchmarkRemote-Option-Defaults"
]

(* The expression that will run on the worker is a value here: the submission
   builder gives it wrapped in Hold, so the harness mode, the paclet install and
   the harness symbols are all readable without submitting anything and without
   installing or benchmarking anything on the machine running the tests. *)

submission[mode_] := Wolfram`Algorithms`PackageScope`remoteBenchmarkSubmission[mode, Sort, Range[10], 20, 2]

VerificationTest[
	{
		Wolfram`Algorithms`PackageScope`remoteBenchmarkHarness[True],
		Wolfram`Algorithms`PackageScope`remoteBenchmarkHarness[False]
	},
	{"PacletInstall", "SelfContained"},
	TestID -> "PacletInstall-Option-Selects-The-Harness"
]

VerificationTest[
	MatchQ[submission["SelfContained"], _Hold],
	True,
	TestID -> "Submitted-Expression-Is-Built-Held"
]

VerificationTest[
	Cases[submission["SelfContained"], HoldPattern["Harness" -> mode_] :> mode, Infinity],
	{"SelfContained"},
	TestID -> "Self-Contained-Mode-Is-Recorded-In-The-Queued-Record"
]

VerificationTest[
	Cases[submission["PacletInstall"], HoldPattern["Harness" -> mode_] :> mode, Infinity],
	{"PacletInstall"},
	TestID -> "Paclet-Install-Mode-Is-Recorded-In-The-Queued-Record"
]

VerificationTest[
	{
		! FreeQ[submission["PacletInstall"], HoldPattern[PacletInstall[ResourceObject[_String]]]],
		! FreeQ[submission["PacletInstall"], HoldPattern[Needs["Wolfram`Algorithms`"]]],
		(* the harness symbols sit in head position: Symbol["…"][f, input, …] *)
		Sort @ Cases[submission["PacletInstall"], HoldPattern[Symbol[name_String]] :> name, Infinity, Heads -> True]
	},
	{
		True,
		True,
		{"Wolfram`Algorithms`AlgorithmBenchmark", "Wolfram`Algorithms`AlgorithmCalibrate",
		 "Wolfram`Algorithms`MachineCeilings", "Wolfram`Algorithms`MachineProfile",
		 "Wolfram`Algorithms`MachineState"}
	},
	TestID -> "Paclet-Install-Mode-Submits-The-Real-Harness"
]

VerificationTest[
	Cases[submission["PacletInstall"], HoldPattern[ResourceObject[uri_String]] :> uri, Infinity],
	{"https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms"},
	TestID -> "Paclet-Install-Mode-Installs-The-Published-Resource"
]

VerificationTest[
	FreeQ[submission["SelfContained"], HoldPattern[PacletInstall[___]] | HoldPattern[Needs[___]]],
	True,
	TestID -> "Self-Contained-Mode-Installs-Nothing"
]

(* the worker builds a v2 record itself: Quantity and QuantityArray are System
   symbols, so nothing has to be installed for the times to carry their unit *)
VerificationTest[
	{
		Cases[submission["SelfContained"], HoldPattern["SchemaVersion" -> version_] :> version, Infinity],
		! FreeQ[submission["SelfContained"], HoldPattern["ColdTime" -> Quantity[_, "Seconds"]]],
		! FreeQ[submission["SelfContained"], HoldPattern["Timings" -> QuantityArray[_, "Seconds"]]],
		FreeQ[submission["SelfContained"], "ColdSeconds"],
		(* the batch counts stay plain numbers *)
		Cases[submission["SelfContained"], HoldPattern["Methodology" -> methodology_] :> methodology, Infinity]
	},
	{
		{2},
		True,
		True,
		True,
		{<|"Warmup" -> 2, "Batches" -> 20, "BatchSize" -> 1, "Timed" -> "Apply", "Clock" -> "AbsoluteTiming"|>}
	},
	TestID -> "Self-Contained-Record-Is-Written-In-Schema-Version-2"
]

(* scope boundaries: out-of-scope input matches nothing and stays unevaluated *)

VerificationTest[
	MatchQ[ExternalBenchmark["C", 5, "algorithm_sink = 1"], _ExternalBenchmark],
	True,
	TestID -> "Non-String-C-Setup-Is-Left-Unevaluated"
]

VerificationTest[
	MatchQ[ExternalBenchmark[5, "", "1 + 1"], _ExternalBenchmark],
	True,
	TestID -> "Non-String-Language-Is-Left-Unevaluated"
]

VerificationTest[
	MatchQ[AlgorithmBenchmarkRemote[Sort, Range[10], "cloud"], _AlgorithmBenchmarkRemote],
	True,
	TestID -> "Non-Environment-Argument-Is-Left-Unevaluated"
]

EndTestSection[]
