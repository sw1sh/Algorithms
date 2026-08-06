(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[AlgorithmBenchmarkRemote]
PackageExported[ExternalBenchmark]


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[remoteBenchmarkHarness]
PackageScoped[remoteBenchmarkSubmission]


(* ::Section:: *)
(*UsageMessages*)


AlgorithmBenchmarkRemote::usage = "AlgorithmBenchmarkRemote[f, input, env] submits a benchmark of f[input] as a batch job to a RemoteBatchSubmissionEnvironment (such as RemoteBatchSubmissionEnvironment[\"PrimeIntellect\", <||>]) and gives the job object; job[\"EvaluationResult\"] is the remote measurement record. AlgorithmBenchmarkRemote[f, inputs, env, \"Map\" -> True] submits one job per input. With \"PacletInstall\" -> True the submitted expression first installs the published Wolfram/Algorithms paclet resource and measures with the full AlgorithmBenchmark harness; with \"PacletInstall\" -> False the submitted expression is self-contained and needs no installation on the worker; the default Automatic uses the paclet harness when the published resource is reachable. The record carries \"Harness\" -> \"PacletInstall\" or \"Harness\" -> \"SelfContained\"."
ExternalBenchmark::usage = "ExternalBenchmark[\"Python\", setupCode, callCode, opts] benchmarks an external-language implementation with in-process self-timing (nothing is ever timed across the language bridge) and gives a measurement record with the external environment recorded. ExternalBenchmark[\"C\", setupCode, callCode, opts] compiles a self-contained C program that times callCode in-process with clock_gettime(CLOCK_MONOTONIC) and prints the measurement record as JSON; compilation is never part of any timing."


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

   Two harnesses, chosen by "PacletInstall":

     "SelfContained" - the submitted expression carries its own timing loop and
     a reduced environment record (kernel version, core count, cpuinfo). Workers
     need no Wolfram/Algorithms installation, and the record is explicitly a
     reduced one: "Machine" is the placeholder "WAR-M-remote-unprofiled".

     "PacletInstall" - the submitted expression installs the published paclet
     resource, loads it and calls the real AlgorithmBenchmark harness, so the
     returned record is a first-class measurement with MachineProfile,
     MachineState, MachineCeilings and AlgorithmCalibrate of the worker.

   The harness symbols are reached remotely through Symbol["Wolfram`Algorithms`..."]
   rather than written literally: a literal would be a local symbol of this very
   package, and RemoteBatchSubmit's IncludeDefinitions -> True would ship this
   kernel's definitions along with it, so the worker would measure with the
   submitting machine's copy instead of the published paclet it just installed.

   remoteBenchmarkSubmission gives the submitted expression wrapped in Hold, so
   the expression that will run on the worker is an inspectable value here: it
   is what the tests read the harness mode off, with nothing evaluated and
   nothing installed on the submitting machine.

   Units follow docs/dev/units.md: the self-contained worker record is written
   in v2 directly (Quantity and QuantityArray are System symbols, so a worker
   with no paclet installed can build it), and the records that arrive as JSON
   from an external language carry bare numbers that are given their units at
   the boundary where the JSON becomes a record. *)

$algorithmsPacletResourceURL = "https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms"

$algorithmsPacletResourceReachable = None

(* one probe per session: the answer only gates which expression is submitted *)
pacletResourceReachableQ[] := $algorithmsPacletResourceReachable = Replace[
	$algorithmsPacletResourceReachable,
	None :> TrueQ @ Quiet @ Check[
		MatchQ[
			URLRead[HTTPRequest[$algorithmsPacletResourceURL, <|"Method" -> "HEAD"|>], "StatusCode", TimeConstraint -> 20],
			200 | 301 | 302 | 303 | 307 | 308
		],
		False
	]
]

remoteBenchmarkHarness[True] := "PacletInstall"
remoteBenchmarkHarness[False] := "SelfContained"
remoteBenchmarkHarness[Automatic] := If[pacletResourceReachableQ[], "PacletInstall", "SelfContained"]

remoteBenchmarkSubmission["PacletInstall", f_, input_, repetitions_, warmup_] :=
	With[{
		resource = $algorithmsPacletResourceURL,
		benchmark = "Wolfram`Algorithms`AlgorithmBenchmark",
		profile = "Wolfram`Algorithms`MachineProfile",
		state = "Wolfram`Algorithms`MachineState",
		ceilings = "Wolfram`Algorithms`MachineCeilings",
		calibrate = "Wolfram`Algorithms`AlgorithmCalibrate"
	},
		Hold @ Module[{installed, record},
			installed = PacletInstall[ResourceObject[resource]];
			Needs["Wolfram`Algorithms`"];
			record = Symbol[benchmark][f, input, MaxIterations -> repetitions, "Warmup" -> warmup];
			Join[record, <|
				"MachineProfile" -> Symbol[profile][],
				"MachineState" -> Symbol[state][],
				"MachineCeilings" -> Symbol[ceilings][],
				"CalibrationRecord" -> Symbol[calibrate][],
				"Harness" -> "PacletInstall",
				"PacletResource" -> resource,
				"Paclet" -> Replace[installed, p_PacletObject :> <|"Name" -> p["Name"], "Version" -> p["Version"]|>]
			|>]
		]
	]

remoteBenchmarkSubmission["SelfContained", f_, input_, repetitions_, warmup_] :=
	Hold @ Module[{cold, timings},
		cold = First @ AbsoluteTiming[f[input]];
		Do[f[input], {warmup}];
		timings = Table[First @ AbsoluteTiming[f[input]], {repetitions}];
		<|
			"SchemaVersion" -> 2,
			"Status" -> "OK",
			"ColdTime" -> Quantity[cold, "Seconds"],
			"Timings" -> QuantityArray[timings, "Seconds"],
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
			"Harness" -> "SelfContained",
			"QualityLevel" -> 1,
			"Timestamp" -> DateObject[TimeZone -> "UTC"]
		|>
	]

Options[AlgorithmBenchmarkRemote] = {
	"Map" -> False,
	TimeConstraint -> Quantity[20, "Minutes"],
	"Repetitions" -> 20,
	"Warmup" -> 2,
	"PacletInstall" -> Automatic
}

AlgorithmBenchmarkRemote[f_, input_, env_RemoteBatchSubmissionEnvironment, opts : OptionsPattern[]] /;
	! TrueQ[OptionValue[AlgorithmBenchmarkRemote, {opts}, "Map"]] &&
	MatchQ[OptionValue[AlgorithmBenchmarkRemote, {opts}, "PacletInstall"], True | False | Automatic] :=
	With[{timeConstraint = OptionValue[AlgorithmBenchmarkRemote, {opts}, TimeConstraint]},
		Replace[
			remoteBenchmarkSubmission[
				remoteBenchmarkHarness[OptionValue[AlgorithmBenchmarkRemote, {opts}, "PacletInstall"]],
				f, input,
				OptionValue[AlgorithmBenchmarkRemote, {opts}, "Repetitions"],
				OptionValue[AlgorithmBenchmarkRemote, {opts}, "Warmup"]
			],
			(* RemoteBatchSubmit holds its arguments, so the built expression
			   reaches the worker unevaluated *)
			Hold[expression_] :> RemoteBatchSubmit[env, expression, TimeConstraint -> timeConstraint]
		]
	]

AlgorithmBenchmarkRemote[f_, inputs_List, env_RemoteBatchSubmissionEnvironment, opts : OptionsPattern[]] /;
	TrueQ[OptionValue[AlgorithmBenchmarkRemote, {opts}, "Map"]] &&
	MatchQ[OptionValue[AlgorithmBenchmarkRemote, {opts}, "PacletInstall"], True | False | Automatic] :=
	Map[
		AlgorithmBenchmarkRemote[f, #, env, "Map" -> False, opts] &,
		inputs
	]

(* ---- external languages: never time across a bridge --------------------------

   Measured round-trip overhead through ExternalEvaluate is ~0.8 ms, larger
   than many benchmark subjects. The external code self-times in-process and
   returns a JSON record; the bridge carries only the finished numbers. For a
   compiled language the same discipline covers the toolchain: compilation runs
   before any clock starts and is never part of a timing.

   JSON has no units, so the external program prints the v2 field names with
   plain numbers of seconds and the units are applied here, on the Wolfram side,
   by the same read-time upgrade the stores use. *)

ExternalBenchmark::lang = "External benchmarking template for `1` is not available; supported: `2`."

$externalLanguages = {"C", "Python"}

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
    'SchemaVersion': 2,
    'Status': 'OK',
    'ColdTime': _cold,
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
	"Input" -> "None",
	"Compiler" -> Automatic,
	"CompilerOptions" -> {"-O3", "-march=native"},
	"MinimumBatchTime" -> Quantity[0.01, "Seconds"]  (* timing floor; a bare number means seconds *)
}

(* the identity fields every external record is stamped with locally: the
   timings come from the external runtime, the machine identity from here *)
externalMeasurementIdentity[] := <|
	"Machine" -> Lookup[MachineProfile[], "MachineID"],
	"MachineState" -> MachineState[],
	"Calibration" -> Lookup[AlgorithmCalibrate[], "ID", Missing["NotAvailable"]],
	"QualityLevel" -> 1,
	"Timestamp" -> DateObject[TimeZone -> "UTC"]
|>

(* the boundary where the JSON becomes a record: the external side printed v2
   field names holding bare numbers of seconds, and upgradeRecord gives them
   their units (docs/dev/units.md rules 1, 3 and 6) before the local identity
   fields are stamped on *)
externalMeasurementRecord[json_Association] := Join[upgradeRecord[json], externalMeasurementIdentity[]]

ExternalBenchmark[language_String, setup_String, call_String, OptionsPattern[]] :=
	Module[{template, code, raw},
		template = Lookup[$externalTemplates, language];
		If[MissingQ[template],
			Message[ExternalBenchmark::lang, language, $externalLanguages];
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
			json_String :> externalMeasurementRecord[Developer`ReadRawJSONString[json]],
			other_ :> Failure["ExternalBenchmarkFailed", <|"Result" -> other|>]
		}]
	]

(* ---- C: compile ahead of the clock, time inside the process -----------------

   The generated program is self-contained: setup code lands at file scope
   (includes, helpers, buffers), the timed expression or block becomes the body
   of algorithm_call, and the program prints one Measurement-schema JSON record
   on stdout. ALGORITHM_INPUT is a compile-time constant so setup code can size
   static buffers with it; algorithm_input carries the same value at run time and
   is volatile, so the problem size is not constant-folded into the kernel and a
   size-dependent loop is really executed. algorithm_sink is volatile too, so a
   call whose result is otherwise unused is not optimized away at -O3.

   -march=native is not accepted by every compiler and target, so a rejection is
   recovered from by re-compiling without it rather than reported as a failure;
   the flags that were actually used are recorded in the program itself and come
   back inside the measurement record.

   C carries no units, so the macro holding the timing floor keeps the name that
   states its unit (ALGORITHM_MINIMUM_BATCH_SECONDS, a plain double) while the
   JSON key it prints is the v2 name "MinimumBatchTime", whose value becomes a
   quantity on the Wolfram side. *)

$cTemplate = StringTemplate["/* generated by Wolfram/Algorithms ExternalBenchmark[\"C\", ...] */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <time.h>
#include <unistd.h>

#ifndef __VERSION__
#define __VERSION__ \"Unknown\"
#endif

#define ALGORITHM_INPUT (`input`)
#define ALGORITHM_WARMUP `warmup`
#define ALGORITHM_REPETITIONS `repetitions`
#define ALGORITHM_MINIMUM_BATCH_SECONDS `minimumBatchSeconds`
#define ALGORITHM_COMPILER \"`compiler`\"
#define ALGORITHM_COMPILER_IDENTIFICATION \"`identification`\"
#define ALGORITHM_COMPILER_OPTIONS \"`options`\"

volatile long algorithm_sink = 0;
volatile long algorithm_input = ALGORITHM_INPUT;

`setup`

static void algorithm_call(void) {
	`call`;
}

static double algorithm_seconds(void) {
	struct timespec ts;
	clock_gettime(CLOCK_MONOTONIC, &ts);
	return (double) ts.tv_sec + (double) ts.tv_nsec * 1e-9;
}

int main(void) {
	double cold, t0, elapsed;
	double timings[ALGORITHM_REPETITIONS];
	long batch = 1, j;
	int i;
	t0 = algorithm_seconds();
	algorithm_call();
	cold = algorithm_seconds() - t0;
	for (i = 0; i < ALGORITHM_WARMUP; i++) { algorithm_call(); }
	/* timing-floor discipline: grow the batch until one timed region clears
	   ALGORITHM_MINIMUM_BATCH_SECONDS, then report per-call seconds. A single
	   sub-microsecond call is under the resolution of clock_gettime on some
	   platforms and would otherwise be recorded as exactly zero. */
	while (batch < 1000000000L) {
		t0 = algorithm_seconds();
		for (j = 0; j < batch; j++) { algorithm_call(); }
		elapsed = algorithm_seconds() - t0;
		if (elapsed >= ALGORITHM_MINIMUM_BATCH_SECONDS) { break; }
		batch *= 2;
	}
	for (i = 0; i < ALGORITHM_REPETITIONS; i++) {
		t0 = algorithm_seconds();
		for (j = 0; j < batch; j++) { algorithm_call(); }
		timings[i] = (algorithm_seconds() - t0) / (double) batch;
	}
	printf(\"{\\\"SchemaVersion\\\": 2, \\\"Status\\\": \\\"OK\\\", \\\"ColdTime\\\": %.17g, \\\"Timings\\\": [\", cold);
	for (i = 0; i < ALGORITHM_REPETITIONS; i++) {
		printf(\"%s%.17g\", i == 0 ? \"\" : \", \", timings[i]);
	}
	printf(\"], \\\"Phase\\\": \\\"WarmFirst\\\", \");
	printf(\"\\\"Methodology\\\": {\\\"Warmup\\\": %d, \\\"Batches\\\": %d, \\\"BatchSize\\\": %ld, \\\"MinimumBatchTime\\\": %.17g, \\\"Timed\\\": \\\"Apply\\\", \\\"Clock\\\": \\\"clock_gettime(CLOCK_MONOTONIC)\\\", \\\"Bridge\\\": \\\"NotTimed\\\"}, \",
		(int) ALGORITHM_WARMUP, (int) ALGORITHM_REPETITIONS, batch, (double) ALGORITHM_MINIMUM_BATCH_SECONDS);
	printf(\"\\\"Environment\\\": {\\\"Language\\\": \\\"C\\\", \\\"Compiler\\\": \\\"%s\\\", \\\"CompilerIdentification\\\": \\\"%s\\\", \\\"CompilerMacro\\\": \\\"%s\\\", \\\"CompilerOptions\\\": %s, \\\"ProcessorCount\\\": %ld, \\\"InputSize\\\": %ld}}\\n\",
		ALGORITHM_COMPILER, ALGORITHM_COMPILER_IDENTIFICATION, __VERSION__, ALGORITHM_COMPILER_OPTIONS,
		(long) sysconf(_SC_NPROCESSORS_ONLN), algorithm_input);
	return 0;
}
"]

cStringEscape[string_String] := StringReplace[string, {
	"\\" -> "\\\\", "\"" -> "\\\"", "\n" -> "\\n", "\r" -> "\\r", "\t" -> "\\t"
}]

defaultCCompiler[] := Replace[Environment["CC"], Except[_String?(StringLength[#] > 0 &)] -> "cc"]

(* the compiler identification string, or Missing["NotAvailable"] if the
   compiler cannot be run at all *)
cCompilerIdentification[compiler_String] := Module[{run},
	run = Quiet @ Check[RunProcess[{compiler, "--version"}], $Failed];
	If[! AssociationQ[run] || run["ExitCode"] =!= 0,
		Missing["NotAvailable"],
		First[StringSplit[run["StandardOutput"], "\n"], compiler]
	]
]

cCompileAttempt[compiler_, flags_, source_, directory_] := Module[{sourceFile, binary, run},
	sourceFile = FileNameJoin[{directory, "benchmark.c"}];
	binary = FileNameJoin[{directory, "benchmark"}];
	Export[sourceFile, source, "Text"];
	(* Libraries must follow the translation unit that needs them: GNU ld resolves
	   left to right, so -lm ahead of the source leaves sqrt undefined. Apple ld
	   does not care, which is exactly why this only surfaced when the study ran
	   on a Linux worker. Split the link libraries out and append them last. *)
	run = Quiet @ Check[
		RunProcess @ Join[
			{compiler},
			DeleteCases[flags, _String ? (StringStartsQ[#, "-l"] &)],
			{sourceFile, "-o", binary},
			Cases[flags, _String ? (StringStartsQ[#, "-l"] &)]
		],
		$Failed
	];
	<|
		"Flags" -> flags,
		"Binary" -> binary,
		"Source" -> source,
		"ExitCode" -> If[AssociationQ[run], run["ExitCode"], 1],
		"StandardError" -> If[AssociationQ[run], run["StandardError"], "the compiler could not be run"]
	|>
]

cBenchmarkSource[compiler_, identification_, flags_, setup_, call_, input_, warmup_, repetitions_, minimumBatchSeconds_] :=
	$cTemplate[<|
		"setup" -> setup,
		"call" -> call,
		"input" -> Replace[input, "None" -> "0"],
		"warmup" -> warmup,
		"repetitions" -> repetitions,
		"minimumBatchSeconds" -> ToString[CForm[N[minimumBatchSeconds]]],
		"compiler" -> cStringEscape[compiler],
		"identification" -> cStringEscape[identification],
		"options" -> cStringEscape[Developer`WriteRawJSONString[flags, "Compact" -> True]]
	|>]

ExternalBenchmark["C", setup_String, call_String, opts : OptionsPattern[]] := Module[{
	compiler, identification, flags, fallbackFlags, input, warmup, repetitions,
	minimumBatchSeconds, directory, attempt, run, json
},
	compiler = Replace[OptionValue[ExternalBenchmark, {opts}, "Compiler"], Automatic :> defaultCCompiler[]];
	identification = cCompilerIdentification[compiler];
	If[MissingQ[identification],
		Return @ Failure["CompilerNotFound", <|
			"MessageTemplate" -> "No C compiler was found: `1` could not be run.",
			"MessageParameters" -> {compiler},
			"Language" -> "C",
			"Compiler" -> compiler
		|>]
	];
	(* -lm is always linked: on Linux any use of the math library needs it, and
	   it is a no-op on macOS. It is part of the flags the record reports. *)
	flags = Append[Flatten[{OptionValue[ExternalBenchmark, {opts}, "CompilerOptions"]}], "-lm"];
	fallbackFlags = DeleteCases[flags, _String?(StringStartsQ[#, "-march="] &)];
	input = OptionValue[ExternalBenchmark, {opts}, "Input"];
	warmup = OptionValue[ExternalBenchmark, {opts}, "Warmup"];
	repetitions = OptionValue[ExternalBenchmark, {opts}, "Repetitions"];
	(* the option takes a quantity or a bare number of seconds; the generated C
	   program needs the bare number (docs/dev/units.md rule 5) *)
	minimumBatchSeconds = toSeconds[OptionValue[ExternalBenchmark, {opts}, "MinimumBatchTime"]];
	directory = CreateDirectory[];
	attempt = cCompileAttempt[compiler, flags,
		cBenchmarkSource[compiler, identification, flags, setup, call, input, warmup, repetitions, minimumBatchSeconds], directory];
	If[attempt["ExitCode"] =!= 0 && fallbackFlags =!= flags && StringContainsQ[attempt["StandardError"], "march", IgnoreCase -> True],
		attempt = cCompileAttempt[compiler, fallbackFlags,
			cBenchmarkSource[compiler, identification, fallbackFlags, setup, call, input, warmup, repetitions, minimumBatchSeconds], directory]
	];
	If[attempt["ExitCode"] =!= 0,
		With[{failure = Failure["CompilationFailed", <|
			"MessageTemplate" -> "Compilation of the generated C program failed with exit code `1`.",
			"MessageParameters" -> {attempt["ExitCode"]},
			"Language" -> "C",
			"Compiler" -> compiler,
			"CompilerIdentification" -> identification,
			"CompilerOptions" -> attempt["Flags"],
			"ExitCode" -> attempt["ExitCode"],
			"StandardError" -> attempt["StandardError"],
			"Source" -> attempt["Source"]
		|>]},
			Quiet @ DeleteDirectory[directory, DeleteContents -> True];
			Return[failure]
		]
	];
	run = Quiet @ Check[RunProcess[{attempt["Binary"]}], $Failed];
	json = If[AssociationQ[run] && run["ExitCode"] === 0,
		Quiet @ Check[Developer`ReadRawJSONString[run["StandardOutput"]], $Failed],
		$Failed
	];
	Quiet @ DeleteDirectory[directory, DeleteContents -> True];
	If[AssociationQ[json],
		externalMeasurementRecord[json],
		Failure["ExternalBenchmarkFailed", <|
			"MessageTemplate" -> "The compiled C benchmark did not print a measurement record.",
			"Language" -> "C",
			"Compiler" -> compiler,
			"ExitCode" -> If[AssociationQ[run], run["ExitCode"], Missing["NotAvailable"]],
			"StandardOutput" -> If[AssociationQ[run], run["StandardOutput"], Missing["NotAvailable"]],
			"StandardError" -> If[AssociationQ[run], run["StandardError"], Missing["NotAvailable"]]
		|>]
	]
]
