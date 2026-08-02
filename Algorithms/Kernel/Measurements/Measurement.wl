(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[AlgorithmBenchmark]
PackageExported[AlgorithmCalibrate]
PackageExported[MeasurementStore]


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[environmentRecord]


(* ::Section:: *)
(*UsageMessages*)


AlgorithmBenchmark::usage = "AlgorithmBenchmark[f, input] measures f[input] and gives a full measurement record: the complete timing distribution, cold-start time, phase, correctness, machine identity and state, calibration, and methodology. AlgorithmBenchmark[f, input, opts] controls repetitions, verification and storage."
AlgorithmCalibrate::usage = "AlgorithmCalibrate[] runs the fixed reference workload on this machine and gives its timing record, used to make measurements from different machines comparable to within a small factor."
MeasurementStore::usage = "MeasurementStore[] lists stored measurement ids. MeasurementStore[record] appends a measurement record. MeasurementStore[id] reads one back. MeasurementStore[\"Dataset\"] gives the lossy index as a Dataset."


(* ::Section:: *)
(*Function Definitions*)


(* The measurement record schema (docs/DESIGN.md 2.3): the ten mandatory fields
   established across SPEC, Hoefler–Belli and MLPerf — enforced in one schema,
   which no existing system does. Full distributions, never a mean: every
   project that stored summaries threw away its history irrecoverably.
   Steady state is DETECTED (relative spread of a trailing window), never
   assumed. QualityLevel is platform-bound and graded honestly: this in-kernel
   harness is QL1; QL2/QL3 need pinned cores and cgroups isolation (Linux
   runner, v1). *)

Options[AlgorithmBenchmark] = {
	MaxIterations -> 40,             (* measurement batches after warmup *)
	"Warmup" -> 2,
	TimeConstraint -> 60,            (* seconds, per single evaluation *)
	"Verify" -> None,                (* None or verifier[result, input] -> True|False|"NotConverged" *)
	"MinimumBatchSeconds" -> 0.01,   (* timing-floor discipline: batch sub-floor calls *)
	"SteadyStateTolerance" -> 0.05,  (* relative spread of the trailing window *)
	"Metadata" -> <||>,              (* caller-supplied: Implementation, Instance, AccuracyTarget, ... *)
	"Store" -> False
}

AlgorithmBenchmark[f_, input_, OptionsPattern[]] := Module[{
	timeLimit = OptionValue[TimeConstraint],
	verifier = OptionValue["Verify"],
	cold, result, status, verification, batchSize, timings, phase, record
},
	(* cold call: first evaluation, includes any autoloading and caching *)
	{cold, result} = Replace[
		TimeConstrained[AbsoluteTiming[Quiet @ Check[f[input], $benchmarkCrash]], timeLimit, {timeLimit, $benchmarkTimeout}],
		{seconds_, value_} :> {seconds, value}
	];
	status = Which[
		result === $benchmarkTimeout, "Timeout",
		result === $benchmarkCrash || MatchQ[result, _Failure | $Failed], "Crash",
		True, "OK"
	];
	verification = Which[
		status =!= "OK" || verifier === None, Missing["NotVerified"],
		True, verifier[result, input]
	];
	status = Replace[verification, {
		False -> "WrongAnswer",
		"NotConverged" -> "NotConverged",
		_ :> status
	}];
	If[status =!= "OK",
		Return @ assembleMeasurement[<|
			"Status" -> status,
			"ColdSeconds" -> cold,
			"Timings" -> {},
			"Phase" -> "Cold",
			"Methodology" -> <|"Warmup" -> 0, "Batches" -> 0, "BatchSize" -> 1, "Timed" -> "Apply", "Clock" -> "AbsoluteTiming"|>,
			"Correctness" -> correctnessField[verification, verifier],
			"Metadata" -> OptionValue["Metadata"]
		|>, OptionValue["Store"]]
	];
	(* warmup *)
	Do[f[input], {OptionValue["Warmup"]}];
	(* batch sub-floor calls so each timed sample is above the floor *)
	batchSize = Max[1, Ceiling[OptionValue["MinimumBatchSeconds"] / Max[cold, 10.^-7]]];
	{timings, phase} = collectTimings[
		f, input, batchSize,
		OptionValue[MaxIterations], OptionValue["SteadyStateTolerance"], timeLimit
	];
	record = assembleMeasurement[<|
		"Status" -> "OK",
		"ColdSeconds" -> cold,
		"Timings" -> timings,
		"Phase" -> phase,
		"Methodology" -> <|
			"Warmup" -> OptionValue["Warmup"],
			"Batches" -> Length[timings],
			"BatchSize" -> batchSize,
			"Timed" -> "Apply",
			"Clock" -> "AbsoluteTiming",
			"SteadyStateTolerance" -> OptionValue["SteadyStateTolerance"]
		|>,
		"Correctness" -> correctnessField[verification, verifier],
		"Metadata" -> OptionValue["Metadata"]
	|>, OptionValue["Store"]];
	record
]

(* per-call seconds, one sample per batch; stop when the trailing window's
   relative spread falls under the tolerance *)
collectTimings[f_, input_, batchSize_, maxBatches_, tolerance_, timeLimit_] := Module[{
	timings = {}, window = 8, sample, spread, budget = AbsoluteTime[] + timeLimit
},
	Do[
		sample = First @ AbsoluteTiming[Do[f[input], {batchSize}]] / batchSize;
		AppendTo[timings, sample];
		If[Length[timings] >= window,
			With[{trailing = Take[timings, -window]},
				spread = (Max[trailing] - Min[trailing]) / Median[trailing];
				If[spread < tolerance, Return[{timings, "SteadyState"}, Module]]
			]
		];
		If[AbsoluteTime[] > budget, Return[{timings, "WarmFirst"}, Module]],
		{maxBatches}
	];
	{timings, "WarmFirst"}
]

correctnessField[verification_, verifier_] := <|
	"Verified" -> Replace[verification, {True -> True, False -> False, _ :> Missing["NotVerified"]}],
	"By" -> If[verifier === None, None, "SuppliedVerifier"]
|>

assembleMeasurement[fields_Association, storeQ_] := Module[{record},
	record = Join[
		<|"SchemaVersion" -> 1|>,
		fields,
		<|
			"Machine" -> Lookup[MachineProfile[], "MachineID"],
			"MachineState" -> MachineState[],
			"Environment" -> environmentRecord[],
			"Calibration" -> Lookup[AlgorithmCalibrate[], "ID", Missing["NotAvailable"]],
			"QualityLevel" -> 1,
			"Timestamp" -> DateObject[TimeZone -> "UTC"],
			"Measurer" -> $Username
		|>
	];
	If[TrueQ[storeQ], record = Append[record, "ID" -> MeasurementStore[record]]];
	record
]

environmentRecord[] := <|
	"KernelVersion" -> $Version,
	"SystemID" -> $SystemID,
	"ProcessorCount" -> $ProcessorCount,
	"ParallelKernels" -> Length[Kernels[]]
|>

(* ---- calibration -------------------------------------------------------------

   A fixed, seeded reference workload measured on the same machine, stored with
   every measurement. Cross-machine normalization tops out at roughly a factor
   of 2 (Johnson, DIMACS TSP Challenge) — publishing the calibration lets the
   reader do that correction honestly rather than pretending it away. *)

$calibrationCache = None

AlgorithmCalibrate[] := ($calibrationCache = Replace[$calibrationCache, None :> runCalibration[]])

runCalibration[] := Module[{sortSeconds, dotSeconds, hashSeconds, record},
	BlockRandom[
		With[{values = RandomReal[1, 10^5]},
			Sort[values]; (* warm *)
			sortSeconds = bestOf[Sort[values]]
		];
		With[{a = RandomReal[1, {256, 256}], b = RandomReal[1, {256, 256}]},
			a . b;
			dotSeconds = bestOf[a . b]
		],
		RandomSeeding -> 0
	];
	With[{text = StringRepeat["wolfram algorithms calibration", 1000]},
		hashSeconds = bestOf[Hash[text, "SHA256"]]
	];
	record = <|
		"Suite" -> "WAR-CAL-v1",
		"Machine" -> Lookup[MachineProfile[], "MachineID"],
		"SortRealsSeconds" -> sortSeconds,
		"DenseDotSeconds" -> dotSeconds,
		"HashSeconds" -> hashSeconds,
		"Timestamp" -> DateObject[TimeZone -> "UTC"]
	|>;
	Append[record, "ID" -> storeAppend["calibrations", "WAR-CAL-", record]]
]

(* ---- store -------------------------------------------------------------------- *)

MeasurementStore[] := storeIDs["measurements"]

MeasurementStore[record_Association] := storeAppend["measurements", "WAR-MS-", record]

MeasurementStore[id_String] /; StringStartsQ[id, "WAR-MS-"] := storeRead["measurements", id]

MeasurementStore["Dataset"] := With[{index = FileNameJoin[{storeDirectory["measurements"], "index.jsonl"}]},
	If[FileExistsQ[index],
		Dataset[Developer`ReadRawJSONString /@ Select[StringSplit[ReadString[index], "\n"], # =!= "" &]],
		Dataset[{}]
	]
]
