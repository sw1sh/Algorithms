BeginTestSection["Measurement"]

(* isolate the store: benchmarks write measurement records *)
Wolfram`Algorithms`$AlgorithmsDataDirectory = CreateDirectory[];

VerificationTest[
	Module[{record = AlgorithmBenchmark[Total, Range[1000], MaxIterations -> 10]},
		{record["Status"], Head[record["Timings"]] === QuantityArray && Length[record["Timings"]] > 0,
		 MemberQ[{"SteadyState", "WarmFirst"}, record["Phase"]],
		 StringStartsQ[record["Machine"], "WAR-M-"],
		 record["SchemaVersion"]}
	],
	{"OK", True, True, True, 2},
	TestID -> "Benchmark-Record-Has-Mandatory-Fields"
]

(* units (docs/dev/units.md): dimensional fields carry quantities, counts stay plain *)
VerificationTest[
	Module[{record = AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5]},
		{QuantityQ[record["ColdTime"]],
		 QuantityUnit[record["ColdTime"]],
		 QuantityQ[Median[record["Timings"]]],
		 QuantityUnit[Median[record["Timings"]]],
		 IntegerQ[record["Methodology", "Batches"]],
		 IntegerQ[record["Methodology", "BatchSize"]]}
	],
	{True, "Seconds", True, "Seconds", True, True},
	TestID -> "Record-Carries-Units-On-Dimensional-Fields-Only"
]

(* the distribution keeps working: Median, Max, Min, Take, Sort, and ratios *)
VerificationTest[
	Module[{timings = AlgorithmBenchmark[Total, Range[100], MaxIterations -> 10]["Timings"]},
		{Min[timings] <= Median[timings] <= Max[timings],
		 Length[Take[timings, 2]],
		 Length[Sort[timings]] === Length[timings],
		 NumericQ[Median[timings] / Quantity[1, "Seconds"]]}
	],
	{True, 2, True, True},
	TestID -> "Timings-QuantityArray-Supports-Distribution-Statistics"
]

(* a record with no samples carries the empty distribution *)
VerificationTest[
	AlgorithmBenchmark[Function[input, $Failed], 1]["Timings"],
	{},
	TestID -> "Failed-Record-Carries-Empty-Distribution"
]

VerificationTest[
	AlgorithmBenchmark[Total, Range[100], "Verify" -> Function[{result, input}, result === 0]]["Status"],
	"WrongAnswer",
	TestID -> "Failing-Verifier-Gives-WrongAnswer"
]

VerificationTest[
	AlgorithmBenchmark[Function[input, $Failed], 1]["Status"],
	"Crash",
	TestID -> "Failed-Evaluation-Gives-Crash"
]

VerificationTest[
	AlgorithmBenchmark[Total, Range[100], "Verify" -> Function[{result, input}, "NotConverged"]]["Status"],
	"NotConverged",
	TestID -> "Verifier-Can-Report-NotConverged"
]

(* a time option takes a Quantity in any time unit or a bare number meaning seconds *)
VerificationTest[
	{Wolfram`Algorithms`PackageScope`toSeconds[0.01],
	 Wolfram`Algorithms`PackageScope`toSeconds[Quantity[10, "Milliseconds"]] == 0.01,
	 Wolfram`Algorithms`PackageScope`toTimeQuantity[0.01],
	 Wolfram`Algorithms`PackageScope`toTimeQuantity[Quantity[10, "Milliseconds"]] == Quantity[0.01, "Seconds"]},
	{0.01, True, Quantity[0.01, "Seconds"], True},
	TestID -> "Time-Option-Values-Accept-Quantity-Or-Seconds"
]

(* both forms drive the timing floor, and a larger floor batches harder *)
VerificationTest[
	{AlgorithmBenchmark[Total, Range[100], MaxIterations -> 3, "MinimumBatchTime" -> 0]["Methodology", "BatchSize"],
	 AlgorithmBenchmark[Total, Range[100], MaxIterations -> 3, "MinimumBatchTime" -> 0.02]["Methodology", "BatchSize"] >
		AlgorithmBenchmark[Total, Range[100], MaxIterations -> 3, "MinimumBatchTime" -> Quantity[0.2, "Milliseconds"]]["Methodology", "BatchSize"] > 1},
	{1, True},
	TestID -> "MinimumBatchTime-Drives-The-Timing-Floor"
]

VerificationTest[
	Module[{record = AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5, "Store" -> True], stored},
		stored = MeasurementStore[record["ID"]];
		{stored["Status"], stored["SchemaVersion"], QuantityQ[stored["ColdTime"]],
		 Head[stored["Timings"]] === QuantityArray}
	],
	{"OK", 2, True, True},
	TestID -> "Store-Round-Trip"
]

VerificationTest[
	Lookup[AlgorithmCalibrate[], {"Suite", "SchemaVersion"}],
	{"WAR-CAL-v1", 2},
	TestID -> "Calibration-Suite-Version"
]

VerificationTest[
	Map[QuantityUnit, Lookup[AlgorithmCalibrate[], {"SortRealsTime", "DenseDotTime", "HashTime"}]],
	{"Seconds", "Seconds", "Seconds"},
	TestID -> "Calibration-Timings-Carry-Seconds"
]

(* ---- the migration reader -------------------------------------------------- *)

(* a hand-built v1 record: unit-suffixed names, bare numbers, bare sample list *)
$v1Record = <|
	"SchemaVersion" -> 1,
	"Status" -> "OK",
	"ColdSeconds" -> 0.002,
	"Timings" -> {0.001, 0.0012, 0.0011},
	"Phase" -> "SteadyState",
	"Methodology" -> <|"Warmup" -> 2, "Batches" -> 3, "BatchSize" -> 8, "MinimumBatchSeconds" -> 0.01|>,
	"Calibration" -> <|"Suite" -> "WAR-CAL-v1", "DenseDotSeconds" -> 0.004|>,
	"QualityLevel" -> 1
|>;

VerificationTest[
	With[{upgraded = Wolfram`Algorithms`PackageScope`upgradeRecord[$v1Record]},
		{upgraded["SchemaVersion"],
		 upgraded["ColdTime"],
		 Head[upgraded["Timings"]],
		 Normal[upgraded["Timings"]],
		 upgraded["Methodology", "MinimumBatchTime"],
		 upgraded["Calibration", "DenseDotTime"],
		 KeyExistsQ[upgraded, "ColdSeconds"],
		 upgraded["Methodology", "Batches"]}
	],
	{2, Quantity[0.002, "Seconds"], QuantityArray,
	 {Quantity[0.001, "Seconds"], Quantity[0.0012, "Seconds"], Quantity[0.0011, "Seconds"]},
	 Quantity[0.01, "Seconds"], Quantity[0.004, "Seconds"], False, 3},
	TestID -> "Upgrade-Reader-Converts-V1-Record"
]

VerificationTest[
	With[{once = Wolfram`Algorithms`PackageScope`upgradeRecord[$v1Record]},
		Wolfram`Algorithms`PackageScope`upgradeRecord[once] === once
	],
	True,
	TestID -> "Upgrade-Reader-Is-Idempotent"
]

(* the index projection of a v2 record upgrades back to quantities *)
VerificationTest[
	With[{projected = Developer`ReadRawJSONString @ Developer`WriteRawJSONString[
			Wolfram`Algorithms`PackageScope`jsonSanitize[Wolfram`Algorithms`PackageScope`upgradeRecord[$v1Record]], "Compact" -> True]},
		With[{upgraded = Wolfram`Algorithms`PackageScope`upgradeRecord[projected]},
			{upgraded["ColdTime"], Head[upgraded["Timings"]], Normal[upgraded["Timings"]]}
		]
	],
	{Quantity[0.002, "Seconds"], QuantityArray,
	 {Quantity[0.001, "Seconds"], Quantity[0.0012, "Seconds"], Quantity[0.0011, "Seconds"]}},
	TestID -> "Upgrade-Reader-Reconstitutes-Index-Projection"
]

(* a v1 record on disk is not rewritten, and still reads back as v2 *)
VerificationTest[
	Module[{id = MeasurementStore[$v1Record], onDisk, readBack},
		onDisk = Import[FileNameJoin[{Wolfram`Algorithms`$AlgorithmsDataDirectory, "measurements", id <> ".wxf"}], "WXF"];
		readBack = MeasurementStore[id];
		{onDisk["SchemaVersion"], onDisk["ColdSeconds"],
		 readBack["SchemaVersion"], readBack["ColdTime"], Head[readBack["Timings"]]}
	],
	{1, 0.002, 2, Quantity[0.002, "Seconds"], QuantityArray},
	TestID -> "Stored-V1-Record-Is-Upgraded-On-Read-Not-On-Disk"
]

(* ---- the JSONL index -------------------------------------------------------- *)

VerificationTest[
	Wolfram`Algorithms`PackageScope`jsonSanitize[<|"Timings" -> QuantityArray[{0.1, 0.2}, "Seconds"]|>],
	<|"Timings" -> <|"Values" -> {0.1, 0.2}, "Unit" -> "\"Seconds\""|>|>,
	TestID -> "JSON-Projection-Handles-QuantityArray"
]

(* regression: WithLock on the index file itself deleted it on release (and
   hung on a pre-existing one); the sidecar lock keeps the JSONL index alive *)
VerificationTest[
	Module[{before = Length @ Normal @ MeasurementStore["Dataset"]},
		AlgorithmBenchmark[Reverse, Range[64], MaxIterations -> 4, "Store" -> True];
		Length[Normal @ MeasurementStore["Dataset"]] > before
	],
	True,
	TestID -> "JSONL-Index-Persists-Across-Appends"
]

(* regression: a QuantityArray must not reach the index as an InputForm string *)
VerificationTest[
	Module[{record = AlgorithmBenchmark[Total, Range[100], MaxIterations -> 4, "Store" -> True], row},
		row = First @ Select[Normal @ MeasurementStore["Dataset"], #["ID"] === record["ID"] &];
		{Head[row["Timings"]], QuantityUnit[Median[row["Timings"]]],
		 QuantityQ[row["ColdTime"]], row["SchemaVersion"]}
	],
	{QuantityArray, "Seconds", True, 2},
	TestID -> "JSONL-Index-Round-Trips-A-QuantityArray"
]

(* every row the index gives back is v2, including rows written as v1 *)
VerificationTest[
	Union @ Normal @ MeasurementStore["Dataset"][All, "SchemaVersion"],
	{2},
	TestID -> "Dataset-Rows-Are-All-Current-Schema"
]

EndTestSection[]
