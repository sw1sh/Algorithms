BeginTestSection["Measurement"]

(* isolate the store: benchmarks write measurement records *)
Wolfram`Algorithms`$AlgorithmsDataDirectory = CreateDirectory[];

VerificationTest[
	Module[{record = AlgorithmBenchmark[Total, Range[1000], MaxIterations -> 10]},
		{record["Status"], ListQ[record["Timings"]] && Length[record["Timings"]] > 0,
		 MemberQ[{"SteadyState", "WarmFirst"}, record["Phase"]],
		 StringStartsQ[record["Machine"], "WAR-M-"],
		 record["SchemaVersion"]}
	],
	{"OK", True, True, True, 1},
	TestID -> "Benchmark-Record-Has-Mandatory-Fields"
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

VerificationTest[
	Module[{record = AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5, "Store" -> True]},
		MeasurementStore[record["ID"]]["Status"]
	],
	"OK",
	TestID -> "Store-Round-Trip"
]

VerificationTest[
	Lookup[AlgorithmCalibrate[], {"Suite"}],
	{"WAR-CAL-v1"},
	TestID -> "Calibration-Suite-Version"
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

EndTestSection[]
