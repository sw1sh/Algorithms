#!/usr/bin/env wolframscript
(* The dense matrix multiplication study (WAR-P-000003).

       wolframscript -f scripts/studies/matmul.wls [ladder] [--large] [--seed s] [--out file.wxf]

   Runs every registered implementation of dense matrix multiplication over the
   seeded size ladder, verifies each product against Dot at the problem's
   accuracy target, appends every record to this machine's local measurement
   store, and writes one self-contained WXF snapshot.

     ladder    comma-separated dimensions, default 64,128,256,512,1024
     --large   append 2048 to the default ladder
     --seed    instance seed, default 0
     --out     snapshot path, default studies/out/matmul-<MachineID>.wxf

   The script ships the generator, never the data: instances are reproduced
   from (n, seed) by the counter-based generator recorded in the problem entry,
   in each of the three languages, so the rows compare the same matrices.

   It must run on a bare pod carrying nothing but the published paclet, so it
   reads no repository file at run time and skips gracefully, recording a
   Status, when a runtime is missing: no Python, no NumPy, no C compiler, and
   no C template in ExternalBenchmark each produce a row rather than an abort.

   Nothing is ever timed across a language bridge: the external code self-times
   in process through ExternalBenchmark, and correctness checks, which cross
   the bridge, run outside the timed path.

   Rows are written in schema v2, the units form of docs/dev/units.md: times are
   quantities, a timing distribution is one QuantityArray in seconds, and counts
   stay plain. Every row goes through the shared upgradeRecord on its way into
   the snapshot, which is idempotent on a record a harness already wrote in v2
   and gives units to one that did not, so the snapshot is v2 whichever harness
   produced the row. *)

$ProgressReporting = False;

(* ---- arguments -------------------------------------------------------------- *)

parseArguments[args_List] := Module[{rest = args, parsed = <||>, item},
	While[rest =!= {},
		item = First[rest];
		rest = Rest[rest];
		Which[
			item === "--large", parsed["Large"] = True,
			StringStartsQ[item, "--out="], parsed["Out"] = StringDrop[item, StringLength["--out="]],
			item === "--out" && rest =!= {}, parsed["Out"] = First[rest]; rest = Rest[rest],
			StringStartsQ[item, "--seed="], parsed["Seed"] = StringDrop[item, StringLength["--seed="]],
			item === "--seed" && rest =!= {}, parsed["Seed"] = First[rest]; rest = Rest[rest],
			StringStartsQ[item, "--"], Print["ignoring unknown flag ", item],
			True, parsed["Ladder"] = item
		]
	];
	parsed
];

parsedArguments = parseArguments[Rest[$ScriptCommandLine]];

dimensions = Replace[Lookup[parsedArguments, "Ladder", None], {
	ladder_String :> Select[
		Quiet @ Check[ToExpression /@ StringSplit[ladder, ","], {}],
		IntegerQ[#] && Positive[#] &
	],
	_ :> Join[{64, 128, 256, 512, 1024}, If[TrueQ @ Lookup[parsedArguments, "Large", False], {2048}, {}]]
}];

If[dimensions === {},
	Print["no usable dimensions in the ladder argument"];
	Exit[1]
];

seed = Replace[Quiet @ Check[ToExpression @ Lookup[parsedArguments, "Seed", "0"], 0], Except[_Integer] -> 0];

(* ---- the paclet ------------------------------------------------------------- *)

(* A repository checkout, when the script is run from one, wins over the
   installed paclet. On a pod there is no checkout and this does nothing: the
   run depends on the published paclet alone. *)
repositoryPaclet = If[StringQ[$InputFileName] && $InputFileName =!= "",
	FileNameJoin[{DirectoryName[$InputFileName, 3], "Algorithms"}],
	None
];
If[StringQ[repositoryPaclet] && FileExistsQ[FileNameJoin[{repositoryPaclet, "PacletInfo.wl"}]],
	PacletDirectoryLoad[repositoryPaclet]
];

Needs["Wolfram`Algorithms`"];
(* the implementation bodies are keyed by identifier in a scoped association,
   and upgradeRecord is the one reader that normalizes a record to v2 *)
Needs["Wolfram`Algorithms`PackageScope`"];

problem = "WAR-P-000003";

If[! AssociationQ @ AlgorithmData[problem],
	Print["the installed paclet has no ", problem, " entry; update Wolfram/Algorithms"];
	Exit[1]
];

generator = AlgorithmData[problem, "InstanceGenerator"];
verifier = AlgorithmData[problem, "VerificationPredicate"];
accuracyTarget = AlgorithmData[problem, "AccuracyTarget"];
notConvergedTolerance = Lookup[AlgorithmData[problem, "VerificationTolerances"], "NotConverged", 10.^-6];

(* ---- machine records, once per run ------------------------------------------ *)

Print["profiling the machine"];
profile = MachineProfile[];
machineID = Lookup[profile, "MachineID"];
state = MachineState[];
ceilings = MachineCeilings[];
calibration = AlgorithmCalibrate[];

runID = "WAR-RUN-" <> IntegerString[
	Hash[{machineID, DateString[DateObject[TimeZone -> "UTC"], "ISODateTime"], dimensions, seed}, "SHA256"],
	16, 16
];

outPath = Replace[Lookup[parsedArguments, "Out", None], {
	path_String :> path,
	_ :> FileNameJoin[{Directory[], "studies", "out", "matmul-" <> machineID <> ".wxf"}]
}];

Print["run ", runID, " on ", machineID];
Print["ladder ", dimensions, " seed ", seed];

(* ---- implementations, read off the registry rather than hardcoded ------------ *)

implementationIDs = Select[
	AlgorithmData[],
	With[{record = AlgorithmData[#]},
		AssociationQ[record] && record["Type"] === "Implementation" && record["Problem"] === problem
	] &
];

languageIDs[language_String] := Select[implementationIDs, AlgorithmData[#, "Language"] === language &];

wolframIDs = Select[languageIDs["WolframLanguage"], KeyExistsQ[registryImplementation, #] &];
pythonIDs = languageIDs["Python"];
cIDs = languageIDs["C"];

(* ---- rows -------------------------------------------------------------------- *)

$rows = {};

rowContext[id_String, n_Integer, language_String] := <|
	"Study" -> "MatrixProduct",
	"SchemaVersion" -> 2,
	"Run" -> runID,
	"Machine" -> machineID,
	"Problem" -> problem,
	"Implementation" -> id,
	"Language" -> language,
	"ImplementationParameters" -> Lookup[AlgorithmData[id], "Parameters", <||>],
	"Encoding" -> "WAR-ENC-DenseMatrixPair-v1",
	"Dimension" -> n,
	"Seed" -> seed,
	"Flops" -> 2 n^3,
	"AccuracyTarget" -> accuracyTarget
|>;

(* The record's own fields win: a measurement never has its Status or its
   Machine rewritten by the study wrapper. Every row reaches the local store,
   including the rows that only record why a runtime was missing; the rows
   AlgorithmBenchmark already stored carry an ID and are not stored twice. *)
emitRow[id_String, n_Integer, language_String, record_Association] := Module[{row},
	row = upgradeRecord @ Join[rowContext[id, n, language], record];
	If[! KeyExistsQ[row, "ID"], row["ID"] = MeasurementStore[row]];
	AppendTo[$rows, row];
	Print["ROW\t", id, "\t", n, "\t", Lookup[row, "Status", "Unknown"], "\t",
		Replace[Lookup[row, "Timings", {}], {{} -> "-", timings_ :> Median[timings]}]];
	row
];

(* ---- Wolfram Language rows --------------------------------------------------- *)

(* AlgorithmBenchmark calls the verifier as verifier[result, input]; the
   registry predicate is verifier[input, result]. Hence the flip.

   TimeConstraint bounds a single evaluation, so the ladder is self-limiting:
   an implementation whose cold call blows the budget records a Timeout row and
   is never warmed up or batched at that size. *)
benchmarkWolfram[id_String, n_Integer] := Module[{instance = generator[n, seed]},
	emitRow[id, n, "WolframLanguage",
		AlgorithmBenchmark[registryImplementation[id], instance,
			"Verify" -> Function[{result, input}, verifier[input, result]],
			MaxIterations -> 10,
			TimeConstraint -> 120,
			"Metadata" -> rowContext[id, n, "WolframLanguage"],
			"Store" -> True
		]
	]
];

(* ---- the shared instance generator, in the other two languages --------------- *)

(* WAR-ENC-DenseMatrixPair-v1, vectorized: masked uint64 reproduces the uint32
   arithmetic of the generator recorded in the problem entry exactly, so these
   are the same matrices the Wolfram Language rows multiply, not statistically
   similar ones. *)
pythonSetup[n_Integer] := StringTemplate["
import numpy as np

def war_instance(n, seed):
    mask = np.uint64(0xFFFFFFFF)
    k = np.arange(2 * n * n, dtype=np.uint64)
    h = (k + np.uint64(seed) * np.uint64(2654435761)) & mask
    h = h ^ (h >> np.uint64(15))
    h = (h * np.uint64(747796405)) & mask
    h = h ^ (h >> np.uint64(13))
    h = (h * np.uint64(1103515245)) & mask
    h = h ^ (h >> np.uint64(16))
    v = h.astype(np.float64) * (2.0 / 4294967296.0) - 1.0
    return v[:n * n].reshape(n, n), v[n * n:].reshape(n, n)

war_a, war_b = war_instance(`n`, `seed`)
"][<|"n" -> n, "seed" -> seed|>];

pythonCall = "war_a @ war_b";

(* The C harness contract (Kernel/Remote/Remote.wl): the setup text lands at
   file scope after the volatile algorithm_input and algorithm_sink
   declarations, and the call text becomes the body of algorithm_call. There is
   no initialization hook, so the buffers are filled on the first call and the
   dimension is read from volatile algorithm_input, which keeps a size-dependent
   loop from being folded away at -O3.

   The Frobenius norm of the last product is written from an atexit handler,
   after every timed region has finished: correctness crosses the bridge,
   timings never do. *)
cSetup[n_Integer, blockSize_Integer, checkPath_String] := StringTemplate["
#include <stdint.h>
#include <math.h>

#define WAR_SEED `seed`
#define WAR_BLOCK `block`
#define WAR_CHECK_PATH \"`check`\"

static int war_n = 0;
static double *war_a = 0, *war_b = 0, *war_c = 0;

static void war_generate(void) {
	size_t total, k;
	war_n = (int) algorithm_input;
	total = (size_t) war_n * (size_t) war_n;
	war_a = (double *) malloc(total * sizeof(double));
	war_b = (double *) malloc(total * sizeof(double));
	war_c = (double *) malloc(total * sizeof(double));
	if (war_a == 0 || war_b == 0 || war_c == 0) { exit(1); }
	for (k = 0; k < 2 * total; k++) {
		uint32_t h = (uint32_t) k + (uint32_t) WAR_SEED * 2654435761u;
		double v;
		h ^= h >> 15;
		h *= 747796405u;
		h ^= h >> 13;
		h *= 1103515245u;
		h ^= h >> 16;
		v = (double) h * (2.0 / 4294967296.0) - 1.0;
		if (k < total) { war_a[k] = v; } else { war_b[k - total] = v; }
	}
	memset(war_c, 0, total * sizeof(double));
}

static void war_report(void) {
	FILE *file;
	size_t k, total;
	double s = 0.0;
	file = fopen(WAR_CHECK_PATH, \"w\");
	if (file == 0) { return; }
	total = (size_t) war_n * (size_t) war_n;
	for (k = 0; k < total; k++) { s += war_c[k] * war_c[k]; }
	fprintf(file, \"%.17g\\n\", sqrt(s));
	fclose(file);
}

static void war_ready(void) {
	if (war_c == 0) { war_generate(); atexit(war_report); }
}

static void war_matmul_naive(void) {
	int i, j, p, n;
	war_ready();
	n = war_n;
	for (i = 0; i < n; i++) {
		for (j = 0; j < n; j++) {
			double s = 0.0;
			for (p = 0; p < n; p++) { s += war_a[(size_t) i * n + p] * war_b[(size_t) p * n + j]; }
			war_c[(size_t) i * n + j] = s;
		}
	}
	algorithm_sink += (long) war_c[0];
}

static void war_matmul_blocked(void) {
	int i0, j0, p0, i, j, p, n, iLast, jLast, pLast;
	war_ready();
	n = war_n;
	memset(war_c, 0, (size_t) n * (size_t) n * sizeof(double));
	for (i0 = 0; i0 < n; i0 += WAR_BLOCK) {
		iLast = i0 + WAR_BLOCK < n ? i0 + WAR_BLOCK : n;
		for (p0 = 0; p0 < n; p0 += WAR_BLOCK) {
			pLast = p0 + WAR_BLOCK < n ? p0 + WAR_BLOCK : n;
			for (j0 = 0; j0 < n; j0 += WAR_BLOCK) {
				jLast = j0 + WAR_BLOCK < n ? j0 + WAR_BLOCK : n;
				for (i = i0; i < iLast; i++) {
					for (p = p0; p < pLast; p++) {
						double aip = war_a[(size_t) i * n + p];
						for (j = j0; j < jLast; j++) {
							war_c[(size_t) i * n + j] += aip * war_b[(size_t) p * n + j];
						}
					}
				}
			}
		}
	}
	algorithm_sink += (long) war_c[0];
}
"][<|"seed" -> seed, "block" -> blockSize, "check" -> checkPath|>];

cCall = <|
	"WAR-I-matmul-c-naive" -> "war_matmul_naive()",
	"WAR-I-matmul-c-blocked" -> "war_matmul_blocked()"
|>;

cCheckPath[id_String, n_Integer] :=
	FileNameJoin[{$TemporaryDirectory, "war-matmul-check-" <> id <> "-" <> ToString[n] <> "-" <> ToString[seed] <> ".txt"}];

(* ---- correctness, off the timed path ------------------------------------------ *)

referenceNorm[n_Integer] := With[{instance = generator[n, seed]},
	Norm[instance[[1]] . instance[[2]], "Frobenius"]
];

(* The weaker of the two statements, used where pulling the whole product back
   would cost more than the measurement: the Frobenius norm of the external
   product against the norm of the Dot reference. *)
checksumVerification[value_, n_Integer] := Module[{norm, residual},
	If[! NumericQ[value],
		Return @ <|
			"Verified" -> Missing["NotVerified"],
			"By" -> "FrobeniusChecksumVersusDot",
			"Detail" -> "the external checksum could not be read back"
		|>
	];
	norm = referenceNorm[n];
	residual = Abs[value - norm] / Max[norm, $MachineEpsilon];
	<|
		"Verified" -> Which[
			residual <= accuracyTarget, True,
			residual <= notConvergedTolerance, "NotConverged",
			True, False
		],
		"By" -> "FrobeniusChecksumVersusDot",
		"Residual" -> residual,
		"Note" -> "a norm checksum is a weaker statement than an entrywise residual: it certifies the product's Frobenius norm, not every entry"
	|>
];

(* Entrywise against Dot while the transfer is cheap, the checksum above that. *)
pythonVerification[n_Integer] := Module[{result},
	If[n <= 128,
		result = TimeConstrained[
			Quiet @ Check[ExternalEvaluate["Python", pythonSetup[n] <> "\n(war_a @ war_b).tolist()"], $Failed],
			600, $Failed
		];
		If[! MatrixQ[result, NumericQ],
			<|
				"Verified" -> Missing["NotVerified"],
				"By" -> "EntrywiseVersusDot",
				"Detail" -> "the external product could not be read back"
			|>,
			<|"Verified" -> verifier[generator[n, seed], result], "By" -> "EntrywiseVersusDot"|>
		],
		checksumVerification[
			TimeConstrained[
				Quiet @ Check[ExternalEvaluate["Python", pythonSetup[n] <> "\nfloat(np.linalg.norm(war_a @ war_b))"], $Failed],
				600, $Failed
			],
			n
		]
	]
];

cVerification[checkPath_String, n_Integer] := checksumVerification[
	If[FileExistsQ[checkPath],
		Quiet @ Check[ToExpression[StringTrim[ReadString[checkPath]], InputForm], $Failed],
		$Failed
	],
	n
];

(* a status a correctness answer forces, whatever the runtime reported *)
verifiedStatus[correctness_Association, status_] := Replace[Lookup[correctness, "Verified", Missing["NotVerified"]], {
	False -> "WrongAnswer",
	"NotConverged" -> "NotConverged",
	_ :> status
}];

(* the typed Failures the external harnesses give, as row statuses *)
externalFailureStatus[result_] := Replace[result, {
	Failure["CompilerNotFound", _] -> "RuntimeUnavailable",
	Failure["UnsupportedLanguage", _] -> "TemplateUnavailable",
	Failure["CompilationFailed", _] -> "CompilationFailed",
	_ -> "Crash"
}];

(* ---- Python rows -------------------------------------------------------------- *)

pythonAvailability := pythonAvailability = Module[{probe},
	probe = TimeConstrained[
		Quiet @ Check[ExternalEvaluate["Python", "import numpy; numpy.__version__"], $Failed],
		600, $Failed
	];
	If[StringQ[probe],
		<|"Available" -> True, "NumPyVersion" -> probe|>,
		<|"Available" -> False, "Detail" -> "no Python session with NumPy available through ExternalEvaluate"|>
	]
];

benchmarkPython[id_String, n_Integer] := Module[{
	availability = pythonAvailability, setup = pythonSetup[n], record, correctness
},
	If[! TrueQ[availability["Available"]],
		Return @ emitRow[id, n, "Python", <|
			"Status" -> "RuntimeUnavailable",
			"Timings" -> {},
			"Detail" -> availability["Detail"],
			"Correctness" -> <|"Verified" -> Missing["NotVerified"], "By" -> None|>,
			"Source" -> <|"Setup" -> setup, "Call" -> pythonCall|>
		|>]
	];
	record = TimeConstrained[
		Quiet @ Check[
			ExternalBenchmark["Python", setup, pythonCall, "Repetitions" -> 10, "Warmup" -> 2, "Input" -> n],
			$Failed
		],
		3600, $Failed
	];
	If[! AssociationQ[record],
		Return @ emitRow[id, n, "Python", <|
			"Status" -> externalFailureStatus[record],
			"Timings" -> {},
			"Detail" -> ToString[record, InputForm],
			"Correctness" -> <|"Verified" -> Missing["NotVerified"], "By" -> None|>,
			"Source" -> <|"Setup" -> setup, "Call" -> pythonCall|>
		|>]
	];
	correctness = pythonVerification[n];
	emitRow[id, n, "Python", Join[record, <|
		"Status" -> verifiedStatus[correctness, Lookup[record, "Status", "OK"]],
		"Correctness" -> correctness,
		"Runtime" -> <|"NumPyVersion" -> availability["NumPyVersion"]|>,
		"Source" -> <|"Setup" -> setup, "Call" -> pythonCall|>
	|>]]
];

(* ---- C rows -------------------------------------------------------------------- *)

(* ExternalBenchmark compiles with $CC, falling back to cc; the row records
   which compiler answered, and a machine with no toolchain at all gets a
   RuntimeUnavailable row rather than an aborted study. *)
compilerAvailability := compilerAvailability = Module[{candidates, found},
	candidates = DeleteDuplicates @ Select[
		{Environment["CC"], "cc", "gcc", "clang"},
		StringQ[#] && # =!= "" &
	];
	found = SelectFirst[
		candidates,
		Quiet @ Check[RunProcess[{#, "--version"}, "ExitCode"], 1] === 0 &,
		None
	];
	If[StringQ[found],
		<|"Available" -> True, "Compiler" -> found|>,
		<|"Available" -> False, "Detail" -> "no C compiler on PATH (" <> StringRiffle[candidates, ", "] <> ")"|>
	]
];

benchmarkC[id_String, n_Integer] := Module[{
	availability = compilerAvailability, blockSize, checkPath, setup, call, record, correctness
},
	blockSize = Lookup[Lookup[AlgorithmData[id], "Parameters", <||>], "BlockSize", 64];
	checkPath = cCheckPath[id, n];
	setup = cSetup[n, blockSize, checkPath];
	call = Lookup[cCall, id, "war_matmul_naive()"];
	If[! TrueQ[availability["Available"]],
		Return @ emitRow[id, n, "C", <|
			"Status" -> "RuntimeUnavailable",
			"Timings" -> {},
			"Detail" -> availability["Detail"],
			"Correctness" -> <|"Verified" -> Missing["NotVerified"], "By" -> None|>,
			"Source" -> <|"Setup" -> setup, "Call" -> call|>
		|>]
	];
	(* a stale checksum from an earlier run must never be read as this one's *)
	Quiet @ Check[DeleteFile[checkPath], Null];
	record = TimeConstrained[
		Quiet @ Check[
			ExternalBenchmark["C", setup, call,
				"Repetitions" -> 10, "Warmup" -> 2, "Input" -> n,
				"Compiler" -> availability["Compiler"]
			],
			$Failed
		],
		3600, $Failed
	];
	If[! AssociationQ[record],
		Return @ emitRow[id, n, "C", <|
			"Status" -> externalFailureStatus[record],
			"Timings" -> {},
			"Detail" -> ToString[record, InputForm],
			"Correctness" -> <|"Verified" -> Missing["NotVerified"], "By" -> None|>,
			"Source" -> <|"Setup" -> setup, "Call" -> call|>,
			"Compiler" -> availability["Compiler"]
		|>]
	];
	correctness = cVerification[checkPath, n];
	Quiet @ Check[DeleteFile[checkPath], Null];
	emitRow[id, n, "C", Join[record, <|
		"Status" -> verifiedStatus[correctness, Lookup[record, "Status", "OK"]],
		"Correctness" -> correctness,
		"Source" -> <|"Setup" -> setup, "Call" -> call|>,
		"Compiler" -> availability["Compiler"]
	|>]]
];

(* ---- the ladder ----------------------------------------------------------------- *)

Scan[
	Function[n,
		Print["dimension ", n];
		Scan[benchmarkWolfram[#, n] &, wolframIDs];
		Scan[benchmarkPython[#, n] &, pythonIDs];
		Scan[benchmarkC[#, n] &, cIDs]
	],
	dimensions
];

(* ---- snapshot ------------------------------------------------------------------- *)

snapshot = <|
	"Study" -> "MatrixProduct",
	"SchemaVersion" -> 2,
	"Problem" -> problem,
	"Records" -> $rows,
	"Machines" -> {profile},
	"Runs" -> {<|
		"Run" -> runID,
		"Machine" -> machineID,
		"MachineState" -> state,
		"Ceilings" -> ceilings,
		"Calibration" -> calibration,
		"Ladder" -> dimensions,
		"Seed" -> seed,
		"Encoding" -> "WAR-ENC-DenseMatrixPair-v1",
		"Script" -> "scripts/studies/matmul.wls",
		"PacletVersion" -> PacletObject["Wolfram/Algorithms"]["Version"],
		"Environment" -> <|
			"KernelVersion" -> $Version,
			"SystemID" -> $SystemID,
			"ProcessorCount" -> $ProcessorCount
		|>,
		"Timestamp" -> DateObject[TimeZone -> "UTC"]
	|>},
	"Timestamp" -> DateObject[TimeZone -> "UTC"]
|>;

(* a bare --out name resolves against the working directory *)
outPath = ExpandFileName[outPath];

If[! DirectoryQ[DirectoryName[outPath]],
	CreateDirectory[DirectoryName[outPath], CreateIntermediateDirectories -> True]
];

written = Quiet @ Check[Export[outPath, snapshot, "WXF"], $Failed];

Print["ROWS\t", Length[$rows]];
Print["STORE\t", Length @ MeasurementStore[]];
Print["SNAPSHOT\t", If[StringQ[written], written, "not written: " <> outPath]];
(* a wrong answer anywhere, or a snapshot that did not reach disk, is a red
   run: a skipped runtime is not, it is a recorded row *)
Print["STATUS\t", If[
	! StringQ[written] || AnyTrue[$rows, Lookup[#, "Status", "Unknown"] === "WrongAnswer" &],
	"RED", "GREEN"
]];
