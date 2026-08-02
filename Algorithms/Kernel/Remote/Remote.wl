(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[AlgorithmBenchmarkRemote]
PackageExported[ExternalBenchmark]


(* ::Section:: *)
(*PackageScoped*)


(* none at the moment *)


(* ::Section:: *)
(*UsageMessages*)


AlgorithmBenchmarkRemote::usage = "AlgorithmBenchmarkRemote[f, input, env] submits a self-contained benchmark of f[input] as a batch job to a RemoteBatchSubmissionEnvironment (such as RemoteBatchSubmissionEnvironment[\"PrimeIntellect\", <||>]) and gives the job object; job[\"EvaluationResult\"] is the remote measurement record. AlgorithmBenchmarkRemote[f, inputs, env, \"Map\" -> True] submits one job per input."
ExternalBenchmark::usage = "ExternalBenchmark[\"Python\", setupCode, callCode, opts] benchmarks an external-language implementation with in-process self-timing (nothing is ever timed across the language bridge) and gives a measurement record with the external environment recorded."


(* ::Section:: *)
(*Function Definitions*)


(* Touch the batch framework once, quietly: its own loader imports
   GeneralUtilities`, whose InternalFailure collides with the copy this package
   hidden-imports, emitting a spurious shadow warning during paclet load. *)
Quiet @ Block[{$ContextPath = {"System`"}}, RemoteBatchSubmissionEnvironment];


(* Remote execution rides the existing batch-provider infrastructure:
   WolframInstitute/PrimeIntellect registers a BatchComputationProvider, so
   RemoteBatchSubmit[RemoteBatchSubmissionEnvironment["PrimeIntellect", <||>], ...]
   works once that paclet is installed and connected; AWSBatch/AzureBatch are
   built in. The PrimeIntellect provider declares ArrayJobs -> False, so sweeps
   are chunked into single jobs here rather than through RemoteBatchMapSubmit.

   The submitted expression is deliberately self-contained: workers need no
   Wolfram/Algorithms installation. It captures a reduced environment record
   (kernel version, core count, cpuinfo) inline; full MachineProfile records
   arrive with the published paclet (workers then PacletInstall it). *)

Options[AlgorithmBenchmarkRemote] = {
	"Map" -> False,
	TimeConstraint -> Quantity[20, "Minutes"],
	"Repetitions" -> 20,
	"Warmup" -> 2
}

AlgorithmBenchmarkRemote[f_, input_, env_RemoteBatchSubmissionEnvironment, opts : OptionsPattern[]] /; ! TrueQ[OptionValue[AlgorithmBenchmarkRemote, {opts}, "Map"]] :=
	With[{
		repetitions = OptionValue[AlgorithmBenchmarkRemote, {opts}, "Repetitions"],
		warmup = OptionValue[AlgorithmBenchmarkRemote, {opts}, "Warmup"]
	},
		RemoteBatchSubmit[env,
			Module[{cold, timings},
				cold = First @ AbsoluteTiming[f[input]];
				Do[f[input], {warmup}];
				timings = Table[First @ AbsoluteTiming[f[input]], {repetitions}];
				<|
					"SchemaVersion" -> 1,
					"Status" -> "OK",
					"ColdSeconds" -> cold,
					"Timings" -> timings,
					"Phase" -> "WarmFirst",
					"Methodology" -> <|"Warmup" -> warmup, "Batches" -> repetitions, "BatchSize" -> 1,
						"Timed" -> "Apply", "Clock" -> "AbsoluteTiming"|>,
					"Machine" -> "WAR-M-remote-unprofiled",
					"Environment" -> <|
						"KernelVersion" -> $Version,
						"SystemID" -> $SystemID,
						"ProcessorCount" -> $ProcessorCount,
						"CPUInfo" -> Quiet @ Check[ReadString["/proc/cpuinfo"], Missing["NotAvailable"]]
					|>,
					"QualityLevel" -> 1,
					"Timestamp" -> DateObject[TimeZone -> "UTC"]
				|>
			],
			TimeConstraint -> OptionValue[AlgorithmBenchmarkRemote, {opts}, TimeConstraint]
		]
	]

AlgorithmBenchmarkRemote[f_, inputs_List, env_RemoteBatchSubmissionEnvironment, opts : OptionsPattern[]] /; TrueQ[OptionValue[AlgorithmBenchmarkRemote, {opts}, "Map"]] :=
	Map[
		AlgorithmBenchmarkRemote[f, #, env, "Map" -> False, opts] &,
		inputs
	]

(* ---- external languages: never time across a bridge --------------------------

   Measured round-trip overhead through ExternalEvaluate is ~0.8 ms — larger
   than many benchmark subjects. The external code self-times in-process and
   returns a JSON record; the bridge carries only the finished numbers. *)

ExternalBenchmark::lang = "External benchmarking template for `1` is not available; supported: `2`."

$externalTemplates = <|
	"Python" -> StringTemplate["
import time, json, platform, os
`setup`
_input = (`input`)
_call = lambda: (`call`)
_call()  # cold + warm handled below
_cold_t0 = time.perf_counter_ns()
_call()
_cold = (time.perf_counter_ns() - _cold_t0) / 1e9
for _ in range(`warmup`):
    _call()
_timings = []
for _ in range(`repetitions`):
    _t0 = time.perf_counter_ns()
    _call()
    _timings.append((time.perf_counter_ns() - _t0) / 1e9)
json.dumps({
    'SchemaVersion': 1,
    'Status': 'OK',
    'ColdSeconds': _cold,
    'Timings': _timings,
    'Phase': 'WarmFirst',
    'Methodology': {'Warmup': `warmup`, 'Batches': `repetitions`, 'BatchSize': 1,
                    'Timed': 'Apply', 'Clock': 'perf_counter_ns', 'Bridge': 'NotTimed'},
    'Environment': {'Language': 'Python', 'Version': platform.python_version(),
                    'Implementation': platform.python_implementation(),
                    'ProcessorCount': os.cpu_count()}
})"]
|>

Options[ExternalBenchmark] = {
	"Repetitions" -> 20,
	"Warmup" -> 2,
	"Input" -> "None"
}

ExternalBenchmark[language_String, setup_String, call_String, OptionsPattern[]] :=
	Module[{template, code, raw},
		template = Lookup[$externalTemplates, language];
		If[MissingQ[template],
			Message[ExternalBenchmark::lang, language, Keys[$externalTemplates]];
			Return[Failure["UnsupportedLanguage", <|"Language" -> language|>]]
		];
		code = template[<|
			"setup" -> setup,
			"call" -> call,
			"input" -> OptionValue["Input"],
			"warmup" -> OptionValue["Warmup"],
			"repetitions" -> OptionValue["Repetitions"]
		|>];
		raw = ExternalEvaluate[language, code];
		Replace[raw, {
			json_String :> Join[
				Developer`ReadRawJSONString[json],
				<|
					"Machine" -> Lookup[MachineProfile[], "MachineID"],
					"MachineState" -> MachineState[],
					"Calibration" -> Lookup[AlgorithmCalibrate[], "ID", Missing["NotAvailable"]],
					"QualityLevel" -> 1,
					"Timestamp" -> DateObject[TimeZone -> "UTC"]
				|>
			],
			other_ :> Failure["ExternalBenchmarkFailed", <|"Result" -> other|>]
		}]
	]
