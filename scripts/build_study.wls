#!/usr/bin/env wolframscript
(* Build Algorithms/Data/MatrixProductStudy.wxf, the committed snapshot of the
   dense matrix multiplication study (WAR-P-000003).

       wolframscript -f scripts/build_study.wls [--in dir] [--out file.wxf]

   Merges every per-machine snapshot studies/out/matmul-*.wxf written by
   scripts/studies/matmul.wls into one self-contained asset and derives the
   analysis the tech note reads. This script is the asset's only writer.

     --in    directory of per-machine snapshots, default studies/out
     --out   asset path, default Algorithms/Data/MatrixProductStudy.wxf

   It merges whatever legs actually ran. One snapshot is a legal study, and so
   is a machine on which a runtime was missing: a RuntimeUnavailable or
   CompilationFailed row is carried through as a row, counted, and left out of
   the timing analysis rather than quietly dropped or imputed.

   The output is deterministic for fixed inputs. Snapshots are ingested in
   sorted filename order, rows are sorted by the keys that identify them,
   associations keyed by machine or implementation are key-sorted, associations
   keyed by size run in ascending numeric size, and Generated is the latest
   measurement timestamp in the merged records, never the build machine's
   clock. Rebuilding from the same snapshots reproduces the same bytes.

   Nothing here re-times anything: the numbers are the ones the study machines
   measured, and every derived quantity is a function of the recorded Timings.
   The growth exponents use the same log-log fit ComplexityConsistency uses, so
   a study exponent and a consistency exponent are the same statistic.

   The asset is written in schema v2, the units form of docs/dev/units.md: times
   are quantities in seconds, timings one QuantityArray, effective rates
   quantities in gigaflops, and the dimensionless quantities (fractions of peak,
   fitted exponents, speedups) plain numbers. Per-machine snapshots are read
   through the same upgrade AlgorithmStudy reads the asset with, so a v1
   snapshot and a v2 snapshot merge into the same rows and no file under
   studies/out is ever rewritten. *)

$ProgressReporting = False;

repoRoot = DirectoryName[$InputFileName, 2];

PacletDirectoryLoad[FileNameJoin[{repoRoot, "Algorithms"}]];
Needs["Wolfram`Algorithms`"];
(* upgradeStudySnapshot, the reader AlgorithmStudy normalizes a snapshot with *)
Needs["Wolfram`Algorithms`PackageScope`"];

fail[msg__] := (Print["BUILD FAIL: ", msg]; Exit[1]);

loaded = PacletObject["Wolfram/Algorithms"]["Location"];
If[! StringStartsQ[ExpandFileName[loaded], ExpandFileName[repoRoot]],
	fail["an installed paclet shadows the repo copy: ", loaded]
];

(* ---- arguments ---------------------------------------------------------------- *)

parseArguments[args_List] := Module[{rest = args, parsed = <||>, item},
	While[rest =!= {},
		item = First[rest];
		rest = Rest[rest];
		Which[
			StringStartsQ[item, "--in="], parsed["In"] = StringDrop[item, StringLength["--in="]],
			item === "--in" && rest =!= {}, parsed["In"] = First[rest]; rest = Rest[rest],
			StringStartsQ[item, "--out="], parsed["Out"] = StringDrop[item, StringLength["--out="]],
			item === "--out" && rest =!= {}, parsed["Out"] = First[rest]; rest = Rest[rest],
			True, Print["ignoring unknown argument ", item]
		]
	];
	parsed
];

parsedArguments = parseArguments[Rest[$ScriptCommandLine]];

study = "MatrixProduct";
problem = "WAR-P-000003";
schemaVersion = AlgorithmStudy[study, "Definition"]["SchemaVersion"];

inDir = ExpandFileName @ Lookup[parsedArguments, "In", FileNameJoin[{repoRoot, "studies", "out"}]];
outFile = ExpandFileName @ Lookup[parsedArguments, "Out",
	FileNameJoin[{repoRoot, "Algorithms", "Data", "MatrixProductStudy.wxf"}]];

If[! DirectoryQ[DirectoryName[outFile]],
	CreateDirectory[DirectoryName[outFile], CreateIntermediateDirectories -> True]
];

(* ---- ingest ------------------------------------------------------------------- *)

snapshotFiles = Sort @ FileNames["matmul-*.wxf", inDir];
If[snapshotFiles === {}, fail["no matmul-*.wxf snapshots under ", inDir]];

Print["snapshots: ", Length[snapshotFiles]];

(* A snapshot is read in whatever version its machine wrote and is normalized by
   the same reader AlgorithmStudy uses; the file itself is never touched, and the
   upgrade is idempotent, so a v2 snapshot passes through it unchanged. *)
$snapshotSchemaVersions = {1, schemaVersion};

readSnapshot[file_String] := Module[{data = Quiet @ Import[file, "WXF"]},
	If[! AssociationQ[data] || ! ListQ[Lookup[data, "Records"]],
		fail[file, " did not deserialize to a study snapshot"]
	];
	If[Lookup[data, "Study"] =!= study, fail[file, " is a snapshot of study ", Lookup[data, "Study"]]];
	If[Lookup[data, "Problem"] =!= problem, fail[file, " is a snapshot of problem ", Lookup[data, "Problem"]]];
	If[! MemberQ[$snapshotSchemaVersions, Lookup[data, "SchemaVersion"]],
		fail[file, " carries schema version ", Lookup[data, "SchemaVersion"],
			", expected one of ", $snapshotSchemaVersions]
	];
	upgradeStudySnapshot[data]
];

snapshots = AssociationMap[readSnapshot, snapshotFiles];

Scan[
	Function[file,
		Print["SNAPSHOT\t", FileNameTake[file], "\t",
			Length[snapshots[file]["Records"]], " rows\t",
			StringRiffle[Lookup[snapshots[file]["Machines"], "MachineID", "?"], ","]]
	],
	snapshotFiles
];

(* ---- records ------------------------------------------------------------------- *)

(* The per-row copies of the machine state, the ceilings, the calibration and
   the row context are dropped here and only here: each is carried once, in
   full, by the machine record this row's Machine names. Nothing measured is
   dropped: Timings, Status, Correctness and the external source text all
   survive. The schema version is not dropped, because a record states the form
   it was written in (docs/dev/units.md rule 6) and a row is a record. *)
$rowDrop = {"Metadata", "MachineState", "Environment", "Calibration", "Study"};

algorithmOf[implementation_String] := algorithmOf[implementation] =
	Lookup[Replace[AlgorithmData[implementation], Except[_Association] -> <||>], "Algorithm", Missing["NotRegistered"]];

(* The row's Timings are one QuantityArray in seconds after the upgrade, so the
   median of the distribution is a time and not a bare number. *)
medianTimeOf[row_Association] := With[{timings = Lookup[row, "Timings", {}]},
	If[MatchQ[timings, _QuantityArray] && Length[timings] > 0,
		Median[timings],
		Missing["NotMeasured"]
	]
];

(* Seconds as a bare number, at the points where the arithmetic must not carry a
   unit: the log-log fit, the ranking comparisons and the crossover sign changes
   (docs/dev/units.md rule 9). Every use divides by one second. *)
secondsOf[time_Quantity] := QuantityMagnitude @ UnitConvert[time, "Seconds"];

(* the study's rate unit, read once rather than interpreted per row *)
$gigaflops = QuantityUnit @ Quantity[1, "Gigaflops"];

(* Effective GFLOPs: the problem's cost measure, 2 n^3, over the measured
   median. Strassen performs fewer arithmetic operations than that, so its
   effective rate is the rate at which it delivers the same product, not its
   hardware arithmetic rate, which is exactly the quantity a user choosing an
   implementation cares about, and the one that is comparable across the
   ladder. *)
gflopsOf[row_Association] := Module[{
	median = medianTimeOf[row], flops = Lookup[row, "Flops", Missing[]], seconds
},
	If[MissingQ[median] || ! NumericQ[flops], Return @ Missing["NotMeasured"]];
	seconds = secondsOf[median];
	If[! TrueQ[seconds > 0],
		Missing["NotMeasured"],
		Quantity[N[flops / seconds / 10.^9], $gigaflops]
	]
];

(* the leading keys are written in the order the read-time upgrade gives them
   back, so reading the asset is the identity on it rather than a reshuffle *)
normalizeRow[row_Association] := Module[{rest = KeyDrop[row, Join[$rowDrop, {
	"SchemaVersion", "Implementation", "Algorithm", "Problem", "Dimension", "Size", "Machine",
	"Status", "Timings"
}]]},
	Join[
		<|
			"SchemaVersion" -> schemaVersion,
			"Implementation" -> Lookup[row, "Implementation"],
			"Algorithm" -> algorithmOf[Lookup[row, "Implementation"]],
			"Problem" -> Lookup[row, "Problem", problem],
			"Size" -> Lookup[row, "Dimension"],
			"Machine" -> Lookup[row, "Machine"],
			"Status" -> Lookup[row, "Status", "Unknown"],
			"Timings" -> Lookup[row, "Timings", {}],
			"MedianTime" -> medianTimeOf[row],
			"Throughput" -> gflopsOf[row]
		|>,
		KeySort[rest]
	]
];

records = Join @@ Map[Function[file, normalizeRow /@ snapshots[file]["Records"]], snapshotFiles];

If[records === {}, fail["the merged snapshots carry no records"]];

Scan[
	Function[row,
		If[! StringQ[row["Machine"]], fail["a record carries no Machine: ", Short[row]]];
		If[! StringQ[row["Status"]], fail["a record carries no Status: ", Short[row]]];
		If[! IntegerQ[row["Size"]], fail["a record carries no Size: ", Short[row]]];
		If[row["Status"] === "OK" && ! QuantityQ[row["Throughput"]],
			fail["an OK record has no measured rate: ", row["Machine"], " ", row["Implementation"], " ", row["Size"]]
		]
	],
	records
];

(* deterministic: the merged rows are ordered by the keys that identify them,
   never by ingestion accident *)
records = SortBy[records, {#Machine &, #Size &, #Implementation &}];

sizes = Sort @ DeleteDuplicates @ Lookup[records, "Size"];
implementations = DeleteDuplicates @ Lookup[records, "Implementation"];
machineIDs = Sort @ DeleteDuplicates @ Lookup[records, "Machine"];

Print["MACHINES\t", Length[machineIDs]];
Print["RECORDS\t", Length[records]];
Print["SIZES\t", sizes];
Print["STATUS COUNTS\t", KeySort @ Counts @ Lookup[records, "Status"]];

(* ---- runs and machines ---------------------------------------------------------- *)

runs = SortBy[
	Join @@ Map[Function[file, Lookup[snapshots[file], "Runs", {}]], snapshotFiles],
	{Lookup["Machine"], Lookup["Run"]}
];

profiles = Join @@ Map[Function[file, Lookup[snapshots[file], "Machines", {}]], snapshotFiles];

(* Machine record: the hardware profile, plus the ceilings and the calibration
   the study's own runs measured on it. A machine that ran more than once keeps
   the latest of each, and every run id it contributed. *)
machineRecord[machineID_String] := Module[{profile, myRuns, latest},
	profile = SelectFirst[profiles, Lookup[#, "MachineID"] === machineID &, <|"MachineID" -> machineID|>];
	myRuns = SortBy[Select[runs, Lookup[#, "Machine"] === machineID &], Lookup["Timestamp"]];
	latest = If[myRuns === {}, <||>, Last[myRuns]];
	Join[
		profile,
		<|
			"MachineID" -> machineID,
			"Provider" -> Lookup[latest, "Provider", None],
			"MachineState" -> Lookup[latest, "MachineState", Missing["NotRecorded"]],
			"Ceilings" -> Lookup[latest, "Ceilings", Missing["NotRecorded"]],
			"Calibration" -> Lookup[latest, "Calibration", Missing["NotRecorded"]],
			"Ladder" -> Lookup[latest, "Ladder", Missing["NotRecorded"]],
			"Seed" -> Lookup[latest, "Seed", Missing["NotRecorded"]],
			"PacletVersion" -> Lookup[latest, "PacletVersion", Missing["NotRecorded"]],
			"Environment" -> Lookup[latest, "Environment", Missing["NotRecorded"]],
			"Runs" -> Lookup[myRuns, "Run", {}],
			"RecordCount" -> Count[records, KeyValuePattern["Machine" -> machineID]]
		|>
	]
];

machines = KeySort @ AssociationMap[machineRecord, machineIDs];

Scan[
	Function[machineID,
		Print["MACHINE\t", machineID, "\t",
			Lookup[machines[machineID], "Model", "?"], "\t",
			Lookup[machines[machineID], "Provider", None], "\t",
			machines[machineID]["RecordCount"], " rows"]
	],
	machineIDs
];

(* ---- the fit ComplexityConsistency uses ------------------------------------------ *)

(* Kernel/Complexity/ComplexityConsistency.wl fits Log[time] against Log[n] by
   ordinary least squares and reports the slope with the textbook standard
   error of a slope, rounded to 0.01. The same statistic, computed here off
   recorded timings instead of a live ladder, so a study exponent and a
   consistency exponent are comparable numbers rather than two conventions. *)
logLogFit[fitSizes_List, fitTimes_List] := Module[{
	logSizes, logTimes, design, fit, slope, residuals, slopeError, quantile, halfWidth
},
	If[Length[fitSizes] < 2, Return @ <|"MeasuredExponent" -> Missing["TooFewSizes"], "Sizes" -> fitSizes|>];
	logSizes = N @ Log[fitSizes];
	logTimes = N @ Log[fitTimes];
	design = Transpose[{ConstantArray[1., Length[logSizes]], logSizes}];
	fit = LeastSquares[design, logTimes];
	slope = Last[fit];
	residuals = logTimes - design . fit;
	slopeError = If[Length[fitSizes] > 2,
		Sqrt[Total[residuals^2] / (Length[fitSizes] - 2) / Total[(logSizes - Mean[logSizes])^2]],
		Missing["TooFewSizes"]
	];
	(* Student t at 95%, on the fit's own degrees of freedom: with four to six
	   ladder points a normal quantile would understate the interval. *)
	quantile = If[NumericQ[slopeError], Quantile[StudentTDistribution[Length[fitSizes] - 2], 0.975], Missing["TooFewSizes"]];
	halfWidth = If[NumericQ[quantile], quantile * slopeError, Missing["TooFewSizes"]];
	<|
		"MeasuredExponent" -> Round[slope, 0.01],
		"ExponentStandardError" -> If[NumericQ[slopeError], Round[slopeError, 0.01], slopeError],
		"ConfidenceLevel" -> If[NumericQ[halfWidth], 0.95, Missing["TooFewSizes"]],
		"ConfidenceInterval" -> If[NumericQ[halfWidth],
			Round[{slope - halfWidth, slope + halfWidth}, 0.01],
			Missing["TooFewSizes"]
		],
		"Sizes" -> fitSizes,
		"Basis" -> "StudySnapshotLadder",
		"Fit" -> "OrdinaryLeastSquaresOnLogLog"
	|>
];

(* ---- per machine, per implementation --------------------------------------------- *)

(* A size-keyed association is keyed by the size written out, because WXF keys
   are strings and a reader indexes it by name. KeySort would then order it
   "1024", "128", "2048", lexicographic nonsense on a numeric ladder, so
   these are built in ascending numeric size order instead, which WXF and
   Association both preserve. *)
bySize[pairs : {(_Integer -> _) ...}] := Association @ Map[
	ToString[First[#]] -> Last[#] &,
	SortBy[pairs, First]
];

okRows[machineID_String, implementation_String] := SortBy[
	Select[records,
		#Machine === machineID && #Implementation === implementation &&
			#Status === "OK" && ! MissingQ[#MedianTime] &
	],
	#Size &
];

claimedExponentOf[implementation_String] := claimedExponentOf[implementation] = Module[{algorithm, claims},
	algorithm = algorithmOf[implementation];
	If[! StringQ[algorithm], Return @ Missing["NotRegistered"]];
	claims = Lookup[Replace[AlgorithmData[algorithm], Except[_Association] -> <||>], "Claims", {}];
	claims = Select[claims, Lookup[#, "Predicate"] === "TimeComplexity" &];
	If[claims === {}, Missing["NoClaim"], N @ ComplexityExponent[First[claims]["Value"]]]
];

ceilingsOf[machineID_String] := Replace[Lookup[machines[machineID], "Ceilings", <||>], Except[_Association] -> <||>];

peakFP64[machineID_String] := Module[{peak},
	peak = Lookup[ceilingsOf[machineID], "PeakThroughput", <||>];
	peak = Lookup[Replace[peak, Except[_Association] -> <||>], "fp64", Missing["NotMeasured"]];
	(* MachineCeilings reports a rate quantity; a ceiling quoted in any other
	   rate unit is converted into the study's, never read as a bare number, so
	   that a rate over a ceiling is a plain fraction of peak *)
	If[QuantityQ[peak],
		Replace[Quiet @ UnitConvert[peak, $gigaflops], Except[_Quantity] :> peak],
		peak
	]
];

(* An exponent is only an exponent of the algorithm it names. A recursive
   implementation with a base-case threshold runs its base case, not its
   recursion, at every size at or below that threshold: WAR-I-matmul-wl-strassen
   with BaseCaseThreshold -> 128 is exactly Dot at n = 64 and n = 128. A fit
   over the whole ladder therefore fits two regimes at once and the slope it
   reports is an artifact of where the ladder crosses the threshold. The
   above-base-case fit, over the sizes at which the recursion actually runs, is
   the one an asymptotic claim may be read against; the full-ladder fit is kept
   beside it because it is what a naive reading of the same rows would give. *)
baseCaseThresholdOf[implementation_String] := baseCaseThresholdOf[implementation] =
	Lookup[
		Lookup[Replace[AlgorithmData[implementation], Except[_Association] -> <||>], "Parameters", <||>],
		"BaseCaseThreshold",
		Missing["NoBaseCase"]
	];

(* the claimed exponent's own verdict, on whichever fit it is read against *)
exponentVerdicts[fit_Association, claimed_] := <|
	"ClaimedExponent" -> claimed,
	(* does the interval clear the classical cubic exponent on its own? *)
	"SeparatesFromCubic" -> Replace[Lookup[fit, "ConfidenceInterval", Missing[]], {
		{lo_ ? NumericQ, hi_ ? NumericQ} :> hi < 3.0 || lo > 3.0,
		_ -> Missing["TooFewSizes"]
	}],
	"ConsistentWithClaim" -> If[
		NumericQ[claimed] && NumericQ[Lookup[fit, "MeasuredExponent", Missing[]]],
		Abs[fit["MeasuredExponent"] - claimed] <= 0.35 +
			If[NumericQ[Lookup[fit, "ExponentStandardError", Missing[]]], 2 fit["ExponentStandardError"], 0],
		Indeterminate
	]
|>;

$emptyFit = <|
	"MeasuredExponent" -> Missing["NotMeasured"],
	"ExponentStandardError" -> Missing["NotMeasured"],
	"ConfidenceLevel" -> Missing["NotMeasured"],
	"ConfidenceInterval" -> Missing["NotMeasured"],
	"Sizes" -> {},
	"Basis" -> "StudySnapshotLadder",
	"Fit" -> "OrdinaryLeastSquaresOnLogLog",
	"ClaimedExponent" -> Missing["NotMeasured"],
	"SeparatesFromCubic" -> Missing["NotMeasured"],
	"ConsistentWithClaim" -> Missing["NotMeasured"]
|>;

implementationAnalysis[machineID_String, implementation_String] := implementationAnalysis[machineID, implementation] = Module[{
	rows = okRows[machineID, implementation], statuses, fitSizes, fit, threshold, aboveRows, aboveFit,
	peak, peakSize, ceiling, ceilingTimestamp, claimed, fraction
},
	statuses = bySize @ Map[
		#Size -> #Status &,
		Select[records, #Machine === machineID && #Implementation === implementation &]
	];
	ceiling = peakFP64[machineID];
	ceilingTimestamp = Lookup[ceilingsOf[machineID], "Timestamp", Missing["NotRecorded"]];
	claimed = claimedExponentOf[implementation];
	threshold = baseCaseThresholdOf[implementation];
	If[rows === {},
		Return @ <|
			"Algorithm" -> algorithmOf[implementation],
			"Language" -> Missing["NotMeasured"],
			"MedianTime" -> <||>,
			"Throughput" -> <||>,
			"Statuses" -> statuses,
			"MeasuredSizes" -> {},
			"PeakThroughput" -> Missing["NotMeasured"],
			"PeakThroughputSize" -> Missing["NotMeasured"],
			"MachinePeakFP64Throughput" -> ceiling,
			"MachineCeilingTimestamp" -> ceilingTimestamp,
			"FractionOfPeak" -> Missing["NotMeasured"],
			"ExceedsMachineCeiling" -> Missing["NotMeasured"],
			"BaseCaseThreshold" -> threshold,
			"GrowthExponent" -> $emptyFit,
			"GrowthExponentAboveBaseCase" -> $emptyFit
		|>
	];
	fitSizes = Lookup[rows, "Size"];
	(* the fit is over seconds and sizes, both bare: a quantity in a Log or in a
	   LeastSquares design matrix would not evaluate (docs/dev/units.md rule 9) *)
	fit = logLogFit[fitSizes, secondsOf /@ Lookup[rows, "MedianTime"]];
	fit = Join[fit, exponentVerdicts[fit, claimed]];
	aboveRows = If[IntegerQ[threshold], Select[rows, #Size > threshold &], {}];
	aboveFit = If[Length[aboveRows] >= 2,
		With[{f = logLogFit[Lookup[aboveRows, "Size"], secondsOf /@ Lookup[aboveRows, "MedianTime"]]},
			Join[f, exponentVerdicts[f, claimed], <|"Basis" -> "StudySnapshotLadderAboveBaseCase"|>]
		],
		Join[$emptyFit, <|
			"MeasuredExponent" -> If[IntegerQ[threshold], Missing["TooFewSizes"], Missing["NoBaseCase"]],
			"Basis" -> "StudySnapshotLadderAboveBaseCase"
		|>]
	];
	peak = Max @ Lookup[rows, "Throughput"];
	peakSize = First @ Lookup[Select[rows, #Throughput === peak &], "Size"];
	(* a rate over a rate: the fraction of peak is dimensionless and stays a
	   plain number *)
	fraction = If[QuantityQ[ceiling] && TrueQ[QuantityMagnitude[ceiling] > 0],
		peak / ceiling,
		Missing["NotMeasured"]
	];
	<|
		"Algorithm" -> algorithmOf[implementation],
		"Language" -> First @ Lookup[rows, "Language", {Missing["NotRecorded"]}],
		"MedianTime" -> bySize @ Map[#Size -> #MedianTime &, rows],
		"Throughput" -> bySize @ Map[#Size -> #Throughput &, rows],
		"Statuses" -> statuses,
		"MeasuredSizes" -> fitSizes,
		"PeakThroughput" -> peak,
		"PeakThroughputSize" -> peakSize,
		"MachinePeakFP64Throughput" -> ceiling,
		"MachineCeilingTimestamp" -> ceilingTimestamp,
		"FractionOfPeak" -> fraction,
		(* a fraction above one is a fact about the ceiling record, not about
		   this row: it is flagged here and explained on the machine *)
		"ExceedsMachineCeiling" -> If[NumericQ[fraction], fraction > 1, Missing["NotMeasured"]],
		"BaseCaseThreshold" -> threshold,
		"GrowthExponent" -> fit,
		"GrowthExponentAboveBaseCase" -> aboveFit
	|>
];

(* ---- ranking and crossovers -------------------------------------------------------- *)

(* A size this machine never measured ranks nothing, and says so with an empty
   list. Lookup over an empty list of rows gives Missing["KeyAbsent"], not {},
   which would otherwise travel into Ranking, Winner and the stability flags as
   a phantom entry. *)
rankingAt[machineID_String, size_Integer] := rankingAt[machineID, size] = With[{
	rows = Select[records,
		#Machine === machineID && #Size === size && #Status === "OK" && ! MissingQ[#MedianTime] &]
},
	If[rows === {},
		{},
		Lookup[SortBy[rows, {secondsOf[#MedianTime] &, #Implementation &}], "Implementation"]
	]
];

(* A crossover is a size interval across which an ordered pair swaps: A is
   faster at the lower size, B is faster at the upper one, both measured at
   both. Reporting the bracketing sizes rather than an interpolated n keeps the
   claim inside what was measured: the ladder is a factor of two apart, and a
   single interpolated crossing point would pretend to a resolution the
   measurement does not have. *)
pairCrossovers[machineID_String] := Module[{medians, present, out = {}},
	(* seconds, bare: the crossover is a sign change and a ratio, and both are
	   comparisons that have no business carrying a unit *)
	medians = Association @ Map[
		{#Implementation, #Size} -> secondsOf[#MedianTime] &,
		Select[records, #Machine === machineID && #Status === "OK" && ! MissingQ[#MedianTime] &]
	];
	present = DeleteDuplicates @ Lookup[
		Select[records, #Machine === machineID && #Status === "OK" &], "Implementation"];
	Scan[
		Function[pair,
			Module[{a = First[pair], b = Last[pair], shared, k},
				shared = Select[sizes, KeyExistsQ[medians, {a, #}] && KeyExistsQ[medians, {b, #}] &];
				(* both directions of the flip: the pair is unordered, and a
				   detector that only saw a beating b below would silently miss
				   every crossover that runs the other way *)
				Do[
					Module[{lower = shared[[k]], upper = shared[[k + 1]], below, above, winnerBelow, winnerAbove},
						below = medians[{a, lower}] - medians[{b, lower}];
						above = medians[{a, upper}] - medians[{b, upper}];
						If[below =!= 0 && above =!= 0 && Sign[below] =!= Sign[above],
							winnerBelow = If[below < 0, a, b];
							winnerAbove = If[above < 0, a, b];
							AppendTo[out, <|
								"FasterBelow" -> winnerBelow,
								"FasterAbove" -> winnerAbove,
								"LastSizeBelow" -> lower,
								"FirstSizeAbove" -> upper,
								"SpeedupAtLastSize" -> medians[{winnerAbove, lower}] / medians[{winnerBelow, lower}],
								"SpeedupAtFirstSize" -> medians[{winnerBelow, upper}] / medians[{winnerAbove, upper}]
							|>]
						]
					],
					{k, Length[shared] - 1}
				]
			]
		],
		Subsets[Sort[present], {2}]
	];
	SortBy[out, {#FirstSizeAbove &, #FasterBelow &, #FasterAbove &}]
];

winnerCrossovers[machineID_String] := Module[{winners, out = {}, k},
	winners = Map[# -> Replace[rankingAt[machineID, #], {{} -> Missing["NotMeasured"], list_List :> First[list]}] &, sizes];
	winners = Select[winners, ! MissingQ[Last[#]] &];
	Do[
		If[Last[winners[[k]]] =!= Last[winners[[k + 1]]],
			AppendTo[out, <|
				"WinnerBelow" -> Last[winners[[k]]],
				"WinnerAbove" -> Last[winners[[k + 1]]],
				"LastSizeBelow" -> First[winners[[k]]],
				"FirstSizeAbove" -> First[winners[[k + 1]]]
			|>]
		],
		{k, Length[winners] - 1}
	];
	out
];

machineAnalysis[machineID_String] := Module[{present, rankings, measured, exceeding, ceilingTimestamp, runTimestamp},
	present = DeleteDuplicates @ Lookup[Select[records, #Machine === machineID &], "Implementation"];
	rankings = bySize @ Map[# -> rankingAt[machineID, #] &, sizes];
	measured = Select[sizes, rankingAt[machineID, #] =!= {} &];
	exceeding = Select[Sort[present], TrueQ @ implementationAnalysis[machineID, #]["ExceedsMachineCeiling"] &];
	ceilingTimestamp = Lookup[ceilingsOf[machineID], "Timestamp", Missing["NotRecorded"]];
	runTimestamp = Max @ DeleteMissing @ Lookup[
		Select[records, #Machine === machineID &], "Timestamp", Missing["NotRecorded"]];
	<|
		"Model" -> Lookup[machines[machineID], "Model", Missing["NotRecorded"]],
		"Provider" -> Lookup[machines[machineID], "Provider", None],
		"PeakFP64Throughput" -> peakFP64[machineID],
		"PeakFP64Kernel" -> Lookup[
			Replace[Lookup[ceilingsOf[machineID], "PeakThroughput", <||>], Except[_Association] -> <||>],
			"Kernel", Missing["NotRecorded"]],
		"CeilingTimestamp" -> ceilingTimestamp,
		(* The ceiling is a measurement in its own right, taken by
		   MachineCeilings at its own moment, not a vendor spec: how old it was
		   when these rows were taken decides how much a fraction-of-peak
		   figure is worth. *)
		"CeilingAgeDaysAtRun" -> If[MatchQ[ceilingTimestamp, _DateObject] && MatchQ[runTimestamp, _DateObject],
			Round[QuantityMagnitude @ UnitConvert[DateDifference[ceilingTimestamp, runTimestamp], "Days"], 0.01],
			Missing["NotRecorded"]
		],
		"ImplementationsExceedingCeiling" -> exceeding,
		"CeilingCaveat" -> If[exceeding === {},
			Missing["NotApplicable"],
			"the study measured a higher rate than this machine's recorded fp64 ceiling, so the ceiling record, not the study row, is the number to distrust: fraction-of-peak above one is a stale or contended MachineCeilings run, and the same DenseDot1024 kernel the ceiling times is one of the study's own implementations at n = 1024"
		],
		"Calibration" -> Lookup[machines[machineID], "Calibration", Missing["NotRecorded"]],
		"Sizes" -> Sort @ DeleteDuplicates @ Lookup[Select[records, #Machine === machineID &], "Size"],
		"Implementations" -> KeySort @ AssociationMap[implementationAnalysis[machineID, #] &, Sort[present]],
		"Ranking" -> rankings,
		"Winner" -> bySize @ Map[
			# -> Replace[rankingAt[machineID, #], {{} -> Missing["NotMeasured"], list_List :> First[list]}] &,
			sizes
		],
		"WinnerCrossovers" -> winnerCrossovers[machineID],
		"Crossovers" -> pairCrossovers[machineID],
		(* An empty crossover list is a result, not a gap: it says the ranking
		   this ladder resolves never changes, so any crossover the textbooks
		   promise lies below the smallest size measured. *)
		"RankingStable" -> Length[DeleteDuplicates @ Map[rankingAt[machineID, #] &, measured]] === 1,
		"RankingIsStableOverCommonImplementations" -> Length[DeleteDuplicates @ Map[
			Function[size, Select[rankingAt[machineID, size], MemberQ[rankingAt[machineID, Last[measured]], #] &]],
			measured
		]] === 1,
		"FractionOfPeak" -> KeySort @ Association @ Map[
			# -> Lookup[implementationAnalysis[machineID, #], "FractionOfPeak", Missing["NotMeasured"]] &,
			Sort[present]
		],
		"GrowthExponents" -> KeySort @ Association @ Map[
			# -> Lookup[implementationAnalysis[machineID, #], "GrowthExponent", <||>] &,
			Sort[present]
		],
		"GrowthExponentsAboveBaseCase" -> KeySort @ Association @ Map[
			# -> Lookup[implementationAnalysis[machineID, #], "GrowthExponentAboveBaseCase", <||>] &,
			Select[Sort[present], IntegerQ @ baseCaseThresholdOf[#] &]
		],
		"StatusCounts" -> KeySort @ Counts @ Lookup[Select[records, #Machine === machineID &], "Status"]
	|>
];

(* ---- calibration ratios ------------------------------------------------------------ *)

(* AlgorithmCalibrate's fixed micro-kernels are the only quantity every machine
   in the study measured under identical conditions, so they are how a timing
   taken on one machine is read against a timing taken on another. The ratio is
   reference / other for each kernel: above one, the other machine ran that
   kernel faster. *)
calibrationKeys = {"SortRealsTime", "DenseDotTime", "HashTime"};

calibrationRatios = KeySort @ AssociationMap[
	Function[reference,
		KeySort @ AssociationMap[
			Function[other,
				KeySort @ Association @ Map[
					Function[key,
						With[{
							a = Lookup[Lookup[machines[reference], "Calibration", <||>], key, Missing["NotMeasured"]],
							b = Lookup[Lookup[machines[other], "Calibration", <||>], key, Missing["NotMeasured"]]
						},
							(* a time over a time: the ratio is dimensionless *)
							key -> If[QuantityQ[a] && QuantityQ[b] && TrueQ[secondsOf[b] > 0],
								N[a / b],
								Missing["NotMeasured"]
							]
						]
					],
					calibrationKeys
				]
			],
			DeleteCases[machineIDs, reference]
		]
	],
	machineIDs
];

(* ---- the analysis ------------------------------------------------------------------- *)

analysis = <|
	"Sizes" -> sizes,
	"Implementations" -> Sort[implementations],
	"MachineIDs" -> machineIDs,
	"ByMachine" -> KeySort @ AssociationMap[machineAnalysis, machineIDs],
	"CalibrationRatios" -> calibrationRatios,
	"Notes" -> {
		"Throughput is the problem's cost measure 2 n^3 over the measured median: an effective rate, not a hardware arithmetic rate, so Strassen's fewer multiplications show up as a higher effective rate rather than being hidden.",
		"Growth exponents are ordinary least squares on Log[median] against Log[n], the fit ComplexityConsistency uses, with a 95% Student t interval on the fit's own degrees of freedom.",
		"Crossovers name the bracketing measured sizes, never an interpolated n: the ladder doubles, and an interpolated crossing point would claim a resolution the measurement does not have. An empty crossover list with RankingStable True says the ranking never changed over the measured ladder.",
		"A recursive implementation with a BaseCaseThreshold runs its base case, not its recursion, at and below that threshold, so GrowthExponent over the full ladder fits two regimes at once. GrowthExponentAboveBaseCase is the fit over the sizes at which the recursion actually runs and is the one an asymptotic claim may be read against.",
		"FractionOfPeak divides a measured rate by MachineCeilings' own measured fp64 ceiling. The ceiling is a measurement with its own timestamp, not a hardware spec, so a fraction above one means the ceiling record is stale or was taken on a contended machine; ExceedsMachineCeiling and CeilingAgeDaysAtRun say when that happened.",
		"Only OK rows enter the timing analysis. RuntimeUnavailable, CompilationFailed and Timeout rows are carried in Records and counted in StatusCounts, never imputed.",
		"Units follow docs/dev/units.md: Timings is one QuantityArray in seconds, MedianTime a time quantity and Throughput a rate quantity, while the dimensionless quantities derived from them, the fractions of peak, the fitted exponents and their standard errors, the speedups and the calibration ratios, are plain numbers. No key repeats the unit its value carries, which is why the rate column is named for the metric rather than for its unit."
	}
|>;

(* ---- payload -------------------------------------------------------------------------- *)

(* deterministic: the study's own latest measurement, not the build clock *)
generated = Max @ DeleteMissing @ Lookup[records, "Timestamp", Missing["NotRecorded"]];
If[! MatchQ[generated, _DateObject], fail["the merged records carry no usable timestamp"]];

payload = <|
	"SchemaVersion" -> schemaVersion,
	"Study" -> study,
	"Problem" -> problem,
	"Generated" -> generated,
	"Machines" -> machines,
	"Records" -> records,
	"Runs" -> runs,
	"Sources" -> Map[
		Function[file, <|
			"File" -> FileNameTake[file],
			"Machines" -> Lookup[snapshots[file]["Machines"], "MachineID", {}],
			"RecordCount" -> Length[snapshots[file]["Records"]],
			"Timestamp" -> Lookup[snapshots[file], "Timestamp", Missing["NotRecorded"]]
		|>],
		snapshotFiles
	],
	"Analysis" -> analysis
|>;

Export[outFile, payload, "WXF"];
Print["WXFBYTES\t", FileByteCount[outFile]];

(* ---- read-back validation ---------------------------------------------------------------- *)

(* every key the asset carries, at any depth, so a superseded name cannot hide
   in a nested record *)
keysIn[assoc_Association] := Join[Keys[assoc], Flatten[keysIn /@ Values[assoc]]];
keysIn[list_List] := Flatten[keysIn /@ list];
keysIn[other_] := {};

(* the v1 unit-suffixed names, and the study's own rate names from before rule 3
   was applied to them; a reader still upgrades either, and neither may be
   written *)
$supersededKeys = {
	"ColdSeconds", "MedianSeconds", "SortRealsSeconds", "DenseDotSeconds", "HashSeconds",
	"MinimumBatchSeconds", "PredictableSeconds", "UnpredictableSeconds", "DurationSeconds",
	"QuantumSeconds", "MemoryBytes", "ProcessMemoryBytes", "CacheLineBytes", "LineBytes",
	"L1DataBytes", "L1InstructionBytes", "L2Bytes",
	"GFLOPS", "PeakGFLOPS", "PeakGFLOPSSize", "PeakFP64GFLOPS", "MachinePeakFP64GFLOPS"
};

back = Import[outFile, "WXF"];
If[! AssociationQ[back], fail["read-back is not an association"]];
surviving = Sort @ Intersection[DeleteDuplicates @ keysIn[back], $supersededKeys];
If[back["SchemaVersion"] =!= schemaVersion, fail["read-back lost the schema version"]];
If[! ListQ[back["Records"]] || Length[back["Records"]] =!= Length[records],
	fail["read-back lost records"]
];
If[! AssociationQ[back["Machines"]] || Length[back["Machines"]] =!= Length[machineIDs],
	fail["read-back lost machines"]
];
If[back["Generated"] =!= generated, fail["read-back lost the generated timestamp"]];
If[! AssociationQ[back["Analysis"]] || ! AssociationQ[back["Analysis", "ByMachine"]],
	fail["read-back lost the analysis"]
];
If[AnyTrue[back["Records"], ! StringQ[Lookup[#, "Machine"]] || ! StringQ[Lookup[#, "Status"]] &],
	fail["read-back has a record without a Machine or a Status"]
];
If[AnyTrue[Select[back["Records"], #Status === "OK" &],
		! QuantityQ[Lookup[#, "Throughput"]] || ! TrueQ[QuantityMagnitude[Lookup[#, "Throughput"]] > 0] &],
	fail["read-back has an OK record without a positive rate"]
];
(* the units survive the round trip: an OK row's rate and median are quantities
   and its timings are one QuantityArray, not bare numbers with the unit in the
   field name (docs/dev/units.md) *)
If[AnyTrue[Select[back["Records"], #Status === "OK" &],
		! QuantityQ[Lookup[#, "MedianTime"]] || ! MatchQ[Lookup[#, "Timings"], _QuantityArray] &],
	fail["read-back has an OK record whose median or timings lost their units"]
];
(* Written in the current form, not merely readable as it: no superseded field
   name survives anywhere in the file, at any depth, in any record it carries. A
   reader still upgrades an older asset, but this one needs nothing done to it. *)
If[surviving =!= {},
	fail["read-back carries superseded field names: ", StringRiffle[surviving, ", "]]
];
If[back["Records"][[1, "SchemaVersion"]] =!= schemaVersion,
	fail["read-back has a record that does not state its schema version"]
];

Print["GENERATED\t", DateString[generated, "ISODateTime"]];
Scan[
	Function[machineID,
		Print["WINNERS\t", machineID, "\t",
			StringRiffle[
				Map[ToString[#] <> ":" <> ToString[analysis["ByMachine", machineID, "Winner", ToString[#]]] &,
					analysis["ByMachine", machineID, "Sizes"]],
				" "]]
	],
	machineIDs
];
Print["BUILD OK"];
Exit[0]
