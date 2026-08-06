(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[AlgorithmBenchmark]
PackageExported[AlgorithmCalibrate]
PackageExported[MeasurementStore]


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[environmentRecord]
PackageScoped[upgradeRecord]


(* ::Section:: *)
(*UsageMessages*)


AlgorithmBenchmark::usage = "AlgorithmBenchmark[f, input] measures f[input] and gives a full measurement record: the complete timing distribution, cold-start time, phase, correctness, machine identity and state, calibration, and methodology. AlgorithmBenchmark[f, input, opts] controls repetitions, verification and storage."
AlgorithmCalibrate::usage = "AlgorithmCalibrate[] runs the fixed reference workload on this machine and gives its timing record, used to make measurements from different machines comparable to within a small factor."
MeasurementStore::usage = "MeasurementStore[] lists stored measurement ids. MeasurementStore[record] appends a measurement record. MeasurementStore[id] reads one back. MeasurementStore[\"Dataset\"] gives the lossy index as a Dataset. Records read back are given in the current schema form whatever form they were stored in; nothing on disk is rewritten."


(* ::Section:: *)
(*Function Definitions*)


(* The measurement record schema (docs/DESIGN.md 2.3): the ten mandatory fields
   established across SPEC, Hoefler–Belli and MLPerf — enforced in one schema,
   which no existing system does. Full distributions, never a mean: every
   project that stored summaries threw away its history irrecoverably.
   Steady state is DETECTED (relative spread of a trailing window), never
   assumed. QualityLevel is platform-bound and graded honestly: this in-kernel
   harness is QL1; QL2/QL3 need pinned cores and cgroups isolation (Linux
   runner, v1).
   Units follow docs/dev/units.md: dimensional fields are quantities (ColdTime,
   Timings), counts and tolerances stay plain, and v1 records on disk are
   upgraded by upgradeRecord on the way out rather than rewritten. *)

Options[AlgorithmBenchmark] = {
	MaxIterations -> 40,             (* measurement batches after warmup *)
	"Warmup" -> 2,
	TimeConstraint -> 60,            (* System option: bare seconds, per single evaluation *)
	"Verify" -> None,                (* None or verifier[result, input] -> True|False|"NotConverged" *)
	"MinimumBatchTime" -> Quantity[0.01, "Seconds"],  (* timing floor: batch sub-floor calls; a bare number means seconds *)
	"SteadyStateTolerance" -> 0.05,  (* relative spread of the trailing window, dimensionless *)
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
			"ColdTime" -> Quantity[cold, "Seconds"],
			"Timings" -> {},   (* the empty distribution: QuantityArray[{}, "Seconds"] is {} *)
			"Phase" -> "Cold",
			"Methodology" -> <|"Warmup" -> 0, "Batches" -> 0, "BatchSize" -> 1, "Timed" -> "Apply", "Clock" -> "AbsoluteTiming"|>,
			"Correctness" -> correctnessField[verification, verifier],
			"Metadata" -> OptionValue["Metadata"]
		|>, OptionValue["Store"]]
	];
	(* warmup *)
	Do[f[input], {OptionValue["Warmup"]}];
	(* batch sub-floor calls so each timed sample is above the floor *)
	batchSize = Max[1, Ceiling[toSeconds[OptionValue["MinimumBatchTime"]] / Max[cold, 10.^-7]]];
	{timings, phase} = collectTimings[
		f, input, batchSize,
		OptionValue[MaxIterations], OptionValue["SteadyStateTolerance"], timeLimit
	];
	record = assembleMeasurement[<|
		"Status" -> "OK",
		"ColdTime" -> Quantity[cold, "Seconds"],
		"Timings" -> QuantityArray[timings, "Seconds"],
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
		<|"SchemaVersion" -> $measurementSchemaVersion|>,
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

runCalibration[] := Module[{sortTime, dotTime, hashTime, record},
	BlockRandom[
		With[{values = RandomReal[1, 10^5]},
			Sort[values]; (* warm *)
			sortTime = bestOf[Sort[values]]
		];
		With[{a = RandomReal[1, {256, 256}], b = RandomReal[1, {256, 256}]},
			a . b;
			dotTime = bestOf[a . b]
		],
		RandomSeeding -> 0
	];
	With[{text = StringRepeat["wolfram algorithms calibration", 1000]},
		hashTime = bestOf[Hash[text, "SHA256"]]
	];
	record = <|
		"SchemaVersion" -> $measurementSchemaVersion,
		"Suite" -> "WAR-CAL-v1",
		"Machine" -> Lookup[MachineProfile[], "MachineID"],
		"SortRealsTime" -> Quantity[sortTime, "Seconds"],
		"DenseDotTime" -> Quantity[dotTime, "Seconds"],
		"HashTime" -> Quantity[hashTime, "Seconds"],
		"Timestamp" -> DateObject[TimeZone -> "UTC"]
	|>;
	Append[record, "ID" -> storeAppend["calibrations", "WAR-CAL-", record]]
]

(* ---- schema and the read-time upgrade ------------------------------------------

   Stores are append-only, so a v1 record on disk stays a v1 record on disk: no
   function here rewrites one. Instead every read path runs the record through
   upgradeRecord, which renames the unit-suffixed v1 keys, gives their values
   units, reconstitutes the projections the lossy JSONL index stores, and leaves
   a v2 record untouched. Consumers therefore see v2 whatever the record was
   written in. The conventions are docs/dev/units.md. *)

$measurementSchemaVersion = 2

(* v1 key -> v2 key, applied to a record top level and to the sub-records it nests *)
$schemaRenames = <|
	"ColdSeconds" -> "ColdTime",
	"MedianSeconds" -> "MedianTime",
	"SortRealsSeconds" -> "SortRealsTime",
	"DenseDotSeconds" -> "DenseDotTime",
	"HashSeconds" -> "HashTime",
	"MinimumBatchSeconds" -> "MinimumBatchTime"
|>

(* v2 keys whose value is one time quantity, and the sub-records worth recursing into *)
$timeKeys = Values[$schemaRenames]
$nestedRecordKeys = {"Methodology", "Calibration", "CalibrationRecord"}

upgradeRecord[record_Association] := Join[
	<|"SchemaVersion" -> $measurementSchemaVersion|>,
	KeyDrop[upgradeFields[record], "SchemaVersion"]
]

upgradeFields[record_Association] := With[{renamed = KeyMap[Lookup[$schemaRenames, #, #] &, record]},
	Association @ KeyValueMap[#1 -> upgradeField[#1, #2] &, renamed]
]

upgradeField[key_, value_] := Which[
	key === "Timings", asTimings[value],
	MemberQ[$timeKeys, key], asTime[value],
	MemberQ[$nestedRecordKeys, key] && AssociationQ[value], upgradeFields[value],
	True, value
]

(* a v2 quantity stays put; a v1 bare number means seconds; an association is the
   JSONL index projection of one (docs/dev/units.md rule 8) *)
asTime[quantity_Quantity] := quantity
asTime[seconds_?NumericQ] := Quantity[seconds, "Seconds"]
asTime[projection_Association] /; KeyExistsQ[projection, "Value"] :=
	Quantity[projection["Value"], projectedUnit[projection["Unit"]]]
asTime[other_] := other

(* QuantityArray[{}, "Seconds"] is {}, so the empty distribution stays {} *)
asTimings[array_QuantityArray] := array
asTimings[{}] := {}
asTimings[samples : {__?NumericQ}] := QuantityArray[samples, "Seconds"]
asTimings[samples : {__Quantity}] := QuantityArray[samples]
asTimings[projection_Association] /; KeyExistsQ[projection, "Values"] :=
	QuantityArray[projection["Values"], projectedUnit[projection["Unit"]]]
asTimings[other_] := other

projectedUnit[unit_String] := With[{parsed = Quiet @ ToExpression[unit]},
	If[TrueQ @ Quiet @ KnownUnitQ[parsed], parsed, unit]
]
projectedUnit[unit_] := unit

(* ---- store -------------------------------------------------------------------- *)

MeasurementStore[] := storeIDs["measurements"]

MeasurementStore[record_Association] := storeAppend["measurements", "WAR-MS-", record]

MeasurementStore[id_String] /; StringStartsQ[id, "WAR-MS-"] :=
	Replace[storeRead["measurements", id], record_Association :> upgradeRecord[record]]

MeasurementStore["Dataset"] := With[{index = FileNameJoin[{storeDirectory["measurements"], "index.jsonl"}]},
	If[FileExistsQ[index],
		Dataset @ Replace[
			Developer`ReadRawJSONString /@ Select[StringSplit[ReadString[index], "\n"], # =!= "" &],
			record_Association :> upgradeRecord[record],
			{1}
		],
		Dataset[{}]
	]
]
