---
Template: TechNote
Name: ProfilingAcrossMachines
Title: Profiling Across Machines
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/tutorial/ProfilingAcrossMachines
Keywords: [cross-machine profiling, matrix multiplication, Strassen, cache blocking, BLAS, machine ceilings, growth exponent, calibration, provenance, algorithm study]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BenchmarkingAnAlgorithm, BehavioralFingerprints, TheQuantumAdvantageLedger]
---

Dense matrix multiplication is the standard case of an algorithm whose asymptotics and whose practice are known to disagree. The classical triple loop performs $2n^3$ arithmetic operations. Blocking it for cache changes none of them. Strassen's recursion replaces eight recursive multiplications with seven and lowers the exponent from $3$ to the base-2 logarithm of $7$, about $2.807$, the first proof that the cubic bound was not tight. None of this says which of them should run on the machine in front of you, at the size you actually have.

This note works that question end to end for one problem: three algorithms, seven registered implementations, and four runtimes underneath them, the Wolfram virtual machine, the vendor BLAS the kernel links against, a C compiler's output and NumPy on CPython, measured on every machine available and committed as a single snapshot. Every number below is read back out of that snapshot with <code>[AlgorithmStudy]()</code>; nothing on this page re-times anything. Each row of the snapshot is an ordinary measurement record of the kind described in [Benchmarking an Algorithm](paclet:Wolfram/Algorithms/tutorial/BenchmarkingAnAlgorithm), carrying the machine and the run that produced it, the methodology behind the timings and a correctness verdict on the product it computed; the run carries the machine's calibration.

Dimensional values below are quantities: medians and calibration timings in seconds, memory and cache sizes in bytes, effective rates in billions of floating-point operations per second (GFLOPS), bandwidth in gigabytes per second. Dimensionless values are plain numbers: instance sizes, fitted exponents and their standard errors, fractions of peak, and the ratios between two machines. A field name never repeats a unit its value already carries.

## The Study

A study is a script plus a committed snapshot, never a live query. The script runs on a machine, appends every record to that machine's local measurement store and writes a self-contained file; the snapshots collected from every machine are merged into one asset, and <code>[AlgorithmStudy]()</code> is the read side of that asset.

The studies the paclet carries:

```wl
AlgorithmStudy[]
```

<!-- => {"MatrixProduct"} -->

---

The definition names the problem measured, the script that produces the rows and the asset they are committed to:

```wl
AlgorithmStudy["MatrixProduct", "Definition"]
```

<!-- => <|"Label" -> "Dense matrix multiplication across machines", "Problem" -> "WAR-P-000003", "Asset" -> "MatrixProductStudy", "Script" -> "scripts/studies/matmul.wls", "SchemaVersion" -> 2|> -->

The schema version a study declares is the version its reader gives back, not the version any particular file on disk was written in: the committed asset is left exactly as the machines wrote it, and the reader normalizes on the way out.

---

The snapshot reads back as measurement rows:

```wl
rows = AlgorithmStudy["MatrixProduct"];
Length[rows]
```

<!-- => 112 -->

---

Every attempt is a row, including the ones that record only why a runtime was unavailable or why a size was abandoned:

```wl
Normal @ rows[Counts, "Status"]
```

<!-- => <|"CompilationFailed" -> 20, "RuntimeUnavailable" -> 10, "OK" -> 80, "Timeout" -> 2|> -->

## One Problem, Three Algorithms, Seven Implementations

The problem is the primary key, and it legislates the cost measure, the machine model, the accuracy target and a generator that reproduces every instance from its size and its seed. No instance is stored; a C row and a Wolfram Language row at the same size multiply the same matrices because both languages reproduce the same bits from $(n, \mathrm{seed})$.

The parts of the problem record the study depends on:

```wl
KeyTake[
	AlgorithmData["WAR-P-000003"],
	{"Label", "MachineModel", "CostMeasure", "CostFormula", "AccuracyTarget",
		"InputEncoding", "InstanceGeneratorArguments"}
]
```

<!-- => <|"Label" -> "Dense matrix multiplication", "MachineModel" -> "RealRAM", "CostMeasure" -> "Flops", "CostFormula" -> 2 n^3, "AccuracyTarget" -> 1.*^-10, "InputEncoding" -> "WAR-ENC-DenseMatrixPair-v1", "InstanceGeneratorArguments" -> {"Dimension", "Seed"}|> -->

---

Three algorithms sit under that problem, each carrying a complexity claim whose polynomial exponent <code>[ComplexityExponent]()</code> reads off symbolically:

```wl
Dataset @ AssociationMap[
	Function[algorithm,
		With[{claim = AlgorithmData[algorithm, "Claims"][[1, "Value"]]},
			<|
				"Label" -> AlgorithmData[algorithm, "Label"],
				"Claim" -> claim,
				"Exponent" -> N @ ComplexityExponent[claim]
			|>
		]
	],
	{"WAR-A-000004", "WAR-A-000005", "WAR-A-000006"}
]
```

<!-- => Dataset: WAR-A-000004 Classical triple loop O(n^3) 3.; WAR-A-000005 Cache-blocked classical product O(n^3) 3.; WAR-A-000006 Strassen product O(n^Log[2,7]) 2.80735 -->

The cache-blocked product claims the same bound as the triple loop it is a variant of, and that is the point of keeping them as separate algorithms: blocking changes memory traffic, which the cost measure does not see and the measurement does.

---

Seven implementations realize those three algorithms, plus the two vendor library paths that are attributed to no algorithm at all:

```wl
Dataset @ AssociationMap[
	KeyTake[AlgorithmData[#], {"Algorithm", "Language", "Provenance"}] &,
	Select[
		AlgorithmData[],
		AlgorithmData[#, "Type"] === "Implementation" &&
			AlgorithmData[#, "Problem"] === "WAR-P-000003" &
	]
]
```

<!-- => Dataset with seven rows: wl-naive/WAR-A-000004/WolframLanguage/HandWritten, wl-blocked/WAR-A-000005, wl-strassen/WAR-A-000006, wl-dot/Missing[Unattributed]/Imported, py-numpy/Missing[Unattributed]/Python/Imported, c-naive/WAR-A-000004/C, c-blocked/WAR-A-000005/C -->

The two imported rows are deliberately unattributed. `Dot` reaches Accelerate and the AMX coprocessor on Apple silicon and OpenBLAS elsewhere, and NumPy reaches whichever BLAS its wheel was built against; naming an algorithm for either would be a claim the repository cannot support.

## What the Machines Are

Three machines carried the study: one laptop and two rented pods.

The machine records the snapshot carries; the installed memory is a quantity in bytes and the record count is a count:

```wl
AlgorithmStudy["MatrixProduct", "Machines"][
	All, {"Model", "Provider", "Memory", "RecordCount"}]
```

<!-- => Dataset: WAR-M-0fec215e8fa689d6 unknown/PrimeIntellect/Quantity[17314086912, "Bytes"]/35; WAR-M-1b26189e7ab7ebe9 unknown/PrimeIntellect/Quantity[34493956096, "Bytes"]/35; WAR-M-d432d060eaab72e5 Apple M3 Max/None/Quantity[51539607552, "Bytes"]/42 -->

The two pods report `"unknown"` as their model: their virtualized `/proc/cpuinfo` carries no model name, so <code>[MachineProfile]()</code> records the absence rather than guessing a part number. Their identity still holds, because it is derived from the stable hardware tuple, not from a marketing string.

---

Runtimes are not uniformly available, and the study records the gaps instead of dropping them:

```wl
GroupBy[Normal[rows], {#Machine &, #Language &}, KeySort @ Counts @ Lookup[#, "Status"] &]
```

<!-- => <|{"WAR-M-0fec215e8fa689d6", "C"} -> <|"CompilationFailed" -> 10|>, {"WAR-M-0fec215e8fa689d6", "Python"} -> <|"RuntimeUnavailable" -> 5|>, {"WAR-M-0fec215e8fa689d6", "WolframLanguage"} -> <|"OK" -> 20|>, {"WAR-M-1b26189e7ab7ebe9", …} same, {"WAR-M-d432d060eaab72e5", "C"} -> <|"OK" -> 12|>, {"WAR-M-d432d060eaab72e5", "Python"} -> <|"OK" -> 6|>, {"WAR-M-d432d060eaab72e5", "WolframLanguage"} -> <|"OK" -> 22, "Timeout" -> 2|>|> -->

Only one machine ran all three languages. On the pods no Python session with NumPy was reachable through <code>[ExternalEvaluate]()</code>, and the generated C program compiled but failed to link. Those thirty rows carry the source that would have run and the reason it did not, the linker's message and the compiler's identification for the C rows and the missing-runtime detail for the Python ones, so an unavailable runtime is a recorded fact about a platform rather than a hole in a table.

## Achieved Throughput

The snapshot carries, alongside the rows, the analysis the rows determine: rankings, crossovers, growth exponents and fractions of peak, computed once from the recorded timings and shipped with them so that a reader of the asset and a reader of this page quote the same arithmetic.

The derived analysis is an ordinary association:

```wl
analysis = AlgorithmStudy["MatrixProduct", "Analysis"];
Keys[analysis]
```

<!-- => {"Sizes", "Implementations", "MachineIDs", "ByMachine", "CalibrationRatios", "Notes"} -->

---

Abbreviate the registry identifiers to their distinguishing tail, and name the rate unit the plots below divide by, so that the tables and plots stay readable:

```wl
short[id_String] := StringDelete[id, "WAR-I-matmul-"];
apple = "WAR-M-d432d060eaab72e5";
gflops = Quantity[1, "GigaFLOPs" / "Seconds"];
```

---

The rate reported is effective: the problem's cost measure $2n^3$ over the measured median, so an implementation that performs fewer arithmetic operations shows up as delivering the same product faster, which is the quantity a caller choosing an implementation cares about. The column is named `"Throughput"` for the metric rather than for the unit its values carry, so rounding, ratios and comparisons all stay dimensional.

Effective rate on the one machine that ran all seven implementations:

```wl
Dataset @ KeySort @ KeyMap[short] @ Map[
	KeySort @ KeyMap[ToExpression] @ Map[Round[#, 0.1] &, #Throughput] &,
	analysis["ByMachine", apple, "Implementations"]
]
```

<!-- => Dataset of gigaFLOPs/s, rows c-blocked 18.2/17.7/13.3/11.6/10.2/11.2, c-naive 4.2/3./2.4/1.9/1.8/0.8, py-numpy 167.8/286./370.1/703.4/756.9/724.8, wl-blocked 0.1 at every size, wl-dot 41.7/87.4/213.8/189.7/344.4/410.9, wl-naive 0.1 at every size, wl-strassen 31.2/87.3/47.4/41.5/38.1/48.2 -->

---

The same numbers on log-log axes, one curve per implementation; a plot coordinate is a bare number, so each rate is divided by one GFLOPS first:

```wl
ListLogLogPlot[
	KeySort @ KeyMap[short] @ Map[
		SortBy[Normal @ KeyValueMap[{ToExpression[#1], #2 / gflops} &, #Throughput], First] &,
		analysis["ByMachine", apple, "Implementations"]
	],
	Joined -> True, Mesh -> All, PlotLegends -> Automatic,
	Frame -> True, FrameLabel -> {"n", "effective GFLOPS"},
	GridLines -> Automatic, ImageSize -> 460
]
```

<!-- => a log-log plot with seven curves spanning four decades: py-numpy on top rising to ~757, wl-dot below it to ~411, wl-strassen flat near 30-50, c-blocked near 10-18, c-naive falling from 4.2 to 0.8, wl-naive and wl-blocked flat at ~0.1 -->

Four decades separate the top curve from the bottom two, and all seven implementations compute the same product on the same instances to the same accuracy target.

---

One implementation, the unchanged Wolfram Language call `a . b`, measured on all three machines:

```wl
ListLogLogPlot[
	Map[
		SortBy[Normal @ KeyValueMap[{ToExpression[#1], #2 / gflops} &,
			#["Implementations", "WAR-I-matmul-wl-dot", "Throughput"]], First] &,
		analysis["ByMachine"]
	],
	Joined -> True, Mesh -> All, PlotLegends -> Automatic,
	Frame -> True, FrameLabel -> {"n", "effective GFLOPS"},
	GridLines -> Automatic, ImageSize -> 460
]
```

<!-- => three rising curves; the two pods reach ~557 and ~361 GFLOPS at n = 1024, the Apple machine ~344 at 1024 and ~411 at 2048 -->

At $n = 64$ that one unchanged call spans a factor of $2.9$ across the three machines, which is wider than the gap between the Strassen implementation and the plain product on any one of them. That is why a timing is never stored without the machine that produced it.

## The Winner on Each Machine

The winner is derived, not asserted: it is whichever implementation had the smallest median at that size on that machine.

The fastest implementation at each measured size:

```wl
Dataset @ Map[
	Map[short] @ DeleteMissing @ KeySort @ KeyMap[ToExpression, #Winner] &,
	analysis["ByMachine"]
]
```

<!-- => Dataset: both pods wl-dot at 64, 128, 256, 512, 1024; the Apple machine py-numpy at 64, 128, 256, 512, 1024, 2048 -->

The vendor library wins at every size on every machine, and which library that is differs by machine: NumPy's BLAS on the Apple laptop, the kernel's own `Dot` on the two pods, where no NumPy was reachable at all.

---

A winner crossover would be a size interval across which the fastest implementation changes. The study found none:

```wl
Map[#WinnerCrossovers &, analysis["ByMachine"]]
```

<!-- => <|"WAR-M-0fec215e8fa689d6" -> {}, "WAR-M-1b26189e7ab7ebe9" -> {}, "WAR-M-d432d060eaab72e5" -> {}|> -->

---

Ranking every implementation at the smallest measured size:

```wl
short /@ analysis["ByMachine", apple, "Ranking", "64"]
```

<!-- => {"py-numpy", "wl-dot", "wl-strassen", "c-blocked", "c-naive", "wl-naive", "wl-blocked"} -->

---

The order at the largest size where all seven ran is the same, position for position:

```wl
short /@ analysis["ByMachine", apple, "Ranking", "1024"]
```

<!-- => {"py-numpy", "wl-dot", "wl-strassen", "c-blocked", "c-naive", "wl-naive", "wl-blocked"} -->

The textbook story has the naive loop losing to the blocked loop at some size, and the blocked loop losing to a tuned library at some larger size. Both losses are already complete at $n = 64$, the smallest size on the ladder: in C, blocking is ahead by a factor of $4.3$ there, and NumPy is ahead of the blocked loop by a factor of $9.2$. The crossovers are real, and they are below the smallest size this study measured. Reporting that is the honest form; interpolating a crossing point from data that never brackets it is not.

---

Between pairs of implementations rather than for the winner, three crossovers fall inside the measured range:

```wl
Dataset @ Flatten @ KeyValueMap[
	Function[{machine, machineAnalysis},
		Map[
			<|
				"Machine" -> machine, "FasterBelow" -> short[#FasterBelow],
				"FasterAbove" -> short[#FasterAbove],
				"Between" -> {#LastSizeBelow, #FirstSizeAbove}
			|> &,
			machineAnalysis["Crossovers"]
		]
	],
	analysis["ByMachine"]
]
```

<!-- => Dataset, three rows: pod1 wl-blocked/wl-naive between {64, 128}; pod1 wl-naive/wl-blocked between {256, 512}; pod2 wl-naive/wl-blocked between {256, 512} -->

Every one of them is between the two loops compiled to the Wolfram virtual machine, and none involves a library. On both pods the blocked loop takes the lead from $n = 512$ on, which is the direction the cache argument predicts, and by $n = 1024$ it is faster than the unblocked loop by factors of $1.22$ and $1.37$. On the Apple laptop the same pair never crosses: the unblocked loop stays marginally ahead at every size, because in the virtual machine the per-element interpretive cost, not the memory traffic, is what the loop spends its time on. The same blocking written in C pays on that machine at every size measured, by factors running from $4.3$ at $n = 64$ to $14$ at $n = 2048$. Same algorithm, same claimed bound, three different verdicts, and what differs is the runtime rather than the algorithm.

These swaps are also worth their own caveat: both loops sit at or below $0.03$ percent of the recorded peak on the pods, so a crossover between them is a crossover three orders of magnitude below the winner, and the first pod's swap at $n = 64$ has a margin under one percent. A crossover is a recorded fact about two medians, not a recommendation on its own.

## Reading the Rates Against the Machine's Ceilings

<code>[MachineCeilings]()</code> records what a machine was measured to achieve: a floating-point peak, a memory-bandwidth ladder over footprints spanning the cache hierarchy, a pointer-chase latency and a branch-predictability delta. The peak is what turns a rate into a fraction.

The fp64 peak each machine recorded, with the moment it was measured:

```wl
Dataset @ Map[
	<|
		"PeakFP64" -> #Ceilings["PeakThroughput", "fp64"],
		"Kernel" -> #Ceilings["PeakThroughput", "Kernel"],
		"QualityLevel" -> #Ceilings["QualityLevel"],
		"Measured" -> #Ceilings["Timestamp"]
	|> &,
	Normal @ AlgorithmStudy["MatrixProduct", "Machines"]
]
```

<!-- => Dataset: pod1 318.287 GFLOPs/s DenseDot1024 QL 1 measured 2026-08-06T10:49:11; pod2 486.076 QL 1 2026-08-06T10:51:57; Apple 55.0073 QL 1 measured 2026-08-02T13:01:12 -->

---

Each implementation's best measured rate as a percentage of the peak recorded for its machine; a rate over a rate is dimensionless, so the fraction is a plain number:

```wl
Dataset @ Map[
	KeySort @ KeyMap[short] @ Map[Round[100 #, 0.01] &] @ DeleteMissing[#FractionOfPeak] &,
	analysis["ByMachine"]
]
```

<!-- => Dataset: pod1 wl-blocked 0.03, wl-dot 175.13, wl-naive 0.03, wl-strassen 37.43; pod2 wl-blocked 0.02, wl-dot 79.98, wl-naive 0.02, wl-strassen 12.77; Apple c-blocked 33.12, c-naive 7.7, py-numpy 1376., wl-blocked 0.18, wl-dot 746.93, wl-naive 0.21, wl-strassen 158.75 -->

Four of these exceed one hundred percent, and that is a statement about the ceiling record rather than about the implementation. The ceilings suite is a quality-level-1 measurement taken from inside one Wolfram kernel: kernel-relative by construction, single-shot, and as exposed to whatever else the machine was doing as any other timing. On the Apple machine the ceiling record predates the study run by four days; the study's own `Dot` rows came in seven times above it and its NumPy rows fourteen times above it. On the first pod the ceilings suite finished seconds before the study began, and its fp64 number comes from the same $1024 \times 1024$ dense product the study also times, yet the study's rows for that product ran $1.75$ times faster. Because the record carries its own timestamp, its own machine state and its own quality level, both facts are checkable rather than silent, and the reading is that the fp64 ceiling wants re-measuring on both machines, not that anything achieved more than the hardware allows. It is also the factor-of-two caveat below arriving early, on a single machine, between two runs of identical code.

That reading was then acted on, and it closes into a finding about the instrument rather than about matrix multiplication. Re-measuring the Apple machine's ceiling on an idle machine gave $393$ GFLOP/s against the $55$ GFLOP/s the study had used, a factor of $7.15$: the cached record had been taken while a dozen documentation jobs were saturating the same cores, and nothing in it said so. Two defects followed from that single reading. A ceilings record carried no measure of the contention it was taken under, so a poisoned reading was indistinguishable from a clean one; `MachineState` now records the load average and the load per core, which places every measurement and every ceiling in the context that produced it. And `MachineCeilings` selected an arbitrary matching record rather than the newest, so a re-measurement could never supersede a bad one; the newest record now wins, which is what an append-only store is for. The study's own rows are unchanged, and the fractions above are reported as they were computed, because the honest form of this correction is a superseding record and a note, not a quiet edit of the numbers.

---

What the ceilings do explain, without any calibration between machines, is the shape of the decline. The bandwidth ladder is measured at footprints that span the cache hierarchy:

```wl
AlgorithmStudy["MatrixProduct", "Machines"][apple, "Ceilings", "AchievableBandwidth"]
```

<!-- => <|32000 -> 60.2864 GB/s, 256000 -> 74.0241 GB/s, 4000000 -> 86.2069 GB/s, 64000000 -> 76.555 GB/s, 512000000 -> 77.3064 GB/s|> -->

---

The naive C loop reads a column of the second matrix with a stride of $n$ doubles, so its working set grows as the instance does; its measured rate falls monotonically down the ladder:

```wl
KeySort @ KeyMap[ToExpression] @ Map[Round[#, 0.1] &,
	analysis["ByMachine", apple, "Implementations", "WAR-I-matmul-c-naive", "Throughput"]]
```

<!-- => <|64 -> Quantity[4.2, "GigaFLOPs"/"Seconds"], 128 -> Quantity[3., …], 256 -> Quantity[2.4, …], 512 -> Quantity[1.9, …], 1024 -> Quantity[1.8, …], 2048 -> Quantity[0.8, …]|> -->

---

The blocked C loop performs the identical $2n^3$ operations against a working set fixed by its block size, and its rate does not decay in the same way:

```wl
KeySort @ KeyMap[ToExpression] @ Map[Round[#, 0.1] &,
	analysis["ByMachine", apple, "Implementations", "WAR-I-matmul-c-blocked", "Throughput"]]
```

<!-- => <|64 -> Quantity[18.2, "GigaFLOPs"/"Seconds"], 128 -> Quantity[17.7, …], 256 -> Quantity[13.3, …], 512 -> Quantity[11.6, …], 1024 -> Quantity[10.2, …], 2048 -> Quantity[11.2, …]|> -->

At $n = 64$ each matrix is $32$ KiB and both fit in the $128$ KiB L1 data cache of a performance core; at $n = 2048$ each is $32$ MiB, twice the $16$ MiB L2 that six of those cores share. Across that range the naive loop loses a factor of $5.2$ and the blocked loop a factor of $1.6$. The claimed bound is $O(n^3)$ for both, and it cannot express the difference: it counts operations, and what separates these two is where the operands came from.

## Measured Exponents Against Claimed Bounds

<code>[ComplexityConsistency]()</code> fits the slope of a log-log timing curve over a generator ladder and compares it with the polynomial exponent of a claimed bound. The study carries the same statistic, computed by the same ordinary least squares over the recorded medians instead of over a fresh run, together with a Student t interval on the fit's own degrees of freedom.

Every implementation on the Apple machine against its claim:

```wl
Dataset @ KeySort @ KeyMap[short] @ Map[
	KeyTake[#, {"MeasuredExponent", "ExponentStandardError", "ConfidenceInterval",
		"ClaimedExponent", "ConsistentWithClaim"}] &,
	analysis["ByMachine", apple, "GrowthExponents"]
]
```

<!-- => Dataset: c-blocked 3.17/0.04/{3.07,3.27}/3./True; c-naive 3.41/0.07/{3.22,3.59}/3./True; py-numpy 2.55/0.08/{2.33,2.77}/Missing[NotRegistered]/Indeterminate; wl-blocked 3./0./{3.,3.01}/3./True; wl-dot 2.36/0.1/{2.08,2.65}/Missing[NotRegistered]/Indeterminate; wl-naive 3.02/0.01/{2.98,3.06}/3./True; wl-strassen 3.02/0.13/{2.65,3.39}/2.80735/True -->

The two hand-written loops land where the classical bound says they should: $3.02 \pm 0.01$ for the naive loop and $3.00 \pm 0.00$ for the blocked one in the virtual machine. The two library rows fit exponents well under $3$, which is not a claim about BLAS: at these sizes their timings are still climbing out of fixed per-call overheads and into wider parallelism, and the slope measures the implementation on the machine, not the algorithm. That is exactly why a fitted exponent is recorded as evidence with its interval and never as a property of an algorithm.

---

The Strassen row is the one the study exists to settle. Its claimed bound carries the exponent $2.807$, and the question is whether five to six ladder points can tell that apart from $3$:

```wl
KeyTake[
	analysis["ByMachine", apple, "GrowthExponents", "WAR-I-matmul-wl-strassen"],
	{"MeasuredExponent", "ExponentStandardError", "ConfidenceInterval",
		"ClaimedExponent", "ConsistentWithClaim", "SeparatesFromCubic"}
]
```

<!-- => <|"MeasuredExponent" -> 3.02, "ExponentStandardError" -> 0.13, "ConfidenceInterval" -> {2.65, 3.39}, "ClaimedExponent" -> 2.80735, "ConsistentWithClaim" -> True, "SeparatesFromCubic" -> False|> -->

---

Neither can the other two machines, and their intervals are wider still:

```wl
Dataset @ Map[
	KeyTake[#GrowthExponents["WAR-I-matmul-wl-strassen"],
		{"MeasuredExponent", "ConfidenceInterval", "SeparatesFromCubic"}] &,
	analysis["ByMachine"]
]
```

<!-- => Dataset: pod1 3.2/{2.16, 4.24}/False; pod2 3.16/{1.91, 4.41}/False; Apple 3.02/{2.65, 3.39}/False -->

The measured exponent is consistent with the Strassen claim of $2.807$. It is also consistent with $3$, with $2.7$ and with $3.3$. A ninety-five percent interval of width $0.74$ on the best of the three machines cannot separate hypotheses that lie $0.19$ apart, and saying so is the result: over a ladder of five doublings, with recursion depth changing by one at each step and cache behavior changing underneath it, the measurement does not resolve the exponent Strassen proved. It would take a much longer ladder, and at the far end of that ladder the constant factors below would still decide the outcome. Reporting `"SeparatesFromCubic" -> False` next to `"ConsistentWithClaim" -> True` keeps those two very different statements from being read as one.

## The Exponent Does Not Choose the Algorithm

The Strassen implementation is not a strawman. It performs exactly seven recursive multiplications per level rather than eight, and its base case below the threshold is the same vendor-backed `Dot` it is competing against, so above the threshold it is running the asymptotically superior algorithm on top of the fastest thing available.

Its verified accuracy is unaffected: reassociating the sums rounds differently, and the study checks the relative Frobenius residual against the accuracy target rather than assuming it:

```wl
DeleteDuplicates @ Lookup[
	Select[Normal[rows], #Implementation === "WAR-I-matmul-wl-strassen" &], "Correctness"]
```

<!-- => {<|"Verified" -> True, "By" -> "SuppliedVerifier"|>} -->

---

Its rate as a fraction of the rate of the plain `Dot` it recurses into, at every size on every machine:

```wl
Dataset @ Map[
	Function[machineAnalysis,
		KeySort @ KeyMap[ToExpression] @ Merge[
			{
				machineAnalysis["Implementations", "WAR-I-matmul-wl-strassen", "Throughput"],
				machineAnalysis["Implementations", "WAR-I-matmul-wl-dot", "Throughput"]
			},
			Round[Divide @@ #, 0.01] &
		]
	],
	analysis["ByMachine"]
]
```

<!-- => Dataset of the Strassen-to-Dot rate ratio: pod1 0.47/0.61/0.14/0.06/0.04; pod2 0.47/0.83/0.06/0.04/0.03; Apple 0.75/1./0.22/0.22/0.11/0.12 -->

The base-case threshold is $128$, so the two rows at $n = 64$ and $n = 128$ are the same code timed twice, and their ratios of $0.47$, $0.61$, $0.47$, $0.83$, $0.75$ and $1.00$ are a free measurement of run-to-run variation: on the first pod, at the smallest size, the identical computation came out $2.1$ times apart in two runs minutes from each other. Above the threshold the recursion is genuinely running, trading one multiplication in eight for eighteen matrix additions and the copies that build and reassemble the quadrants, and on these machines that trade costs an order of magnitude by $n = 1024$. The asymptotically superior algorithm is beaten at every practical size measured, by the very routine it calls at the bottom of its own recursion.

This is the same discipline the quantum-advantage ledger applies, described in [The Quantum Advantage Ledger](paclet:Wolfram/Algorithms/tutorial/TheQuantumAdvantageLedger), and it is worth stating in one sentence because the two cases are usually kept apart. That ledger refuses to store an advantage verdict: `"advantage"` is derived at query time against a registry of executable baselines, at a stated cost basis, over a stated instance coverage, as of a date, because an asymptotic separation is not by itself a statement about any machine anyone owns. Babbush et al. name the two under-resourced stages of the field as identifying concrete advantage-exhibiting problem instances and connecting them to real use; both are statements about instances and constants, not about exponents. A repository that refuses to store `"quantum advantage"` as a fact cannot then turn around and prefer a classical algorithm because its exponent is smaller. Strassen's exponent is a theorem and it is not in question; what the measurement shows is that at every size on the ladder the theorem does not decide.

## What Cross-Machine Comparison Can Support

Timings from two machines cannot be made directly comparable. Cross-machine normalization tops out at roughly a factor of two, the number Johnson reported from the DIMACS TSP Challenge and still the operative one twenty-five years later, and the three mechanisms that exist, machine-independent work metrics, calibration against a portable reference workload, and normalization to a fixed reference configuration, all stop at about the same place. What the repository does instead of pretending the correction away is publish the calibration: a fixed, seeded reference workload timed on every machine, so a reader can apply the correction and can see its width.

The calibration each machine recorded, three reference timings apiece:

```wl
AlgorithmStudy["MatrixProduct", "Machines"][
	All, "Calibration", {"SortRealsTime", "DenseDotTime", "HashTime"}]
```

<!-- => Dataset of seconds: pod1 0.001119/0.000157/0.000494; pod2 0.000774/0.000135/0.00059; Apple 0.001845/0.000118/0.000442 -->

---

The ratios against the Apple machine, one per reference kernel, each of them that machine's time over the other machine's; a time over a time is dimensionless, which is why the ratios are plain numbers under keys that still name the calibration field they were taken of:

```wl
Dataset @ Map[Round[#, 0.01] &, analysis["CalibrationRatios"][apple], {2}]
```

<!-- => Dataset: WAR-M-0fec215e8fa689d6 -> <|DenseDotTime -> 0.75, HashTime -> 0.89, SortRealsTime -> 1.65|>; WAR-M-1b26189e7ab7ebe9 -> <|DenseDotTime -> 0.87, HashTime -> 0.75, SortRealsTime -> 2.38|> -->

Against the second pod the Apple machine takes $2.38$ times as long on the sorting kernel, $0.75$ times as long on the hashing kernel and $0.87$ times as long on the dense product. Neither machine is uniformly faster, the three kernels disagree among themselves by a factor of $3.2$, and there is therefore no single number that converts one machine's seconds into the other's. Any cross-machine statement in this note that is not carrying that spread with it would be overstating what was measured.

---

Every measured row carries the same evidence grade:

```wl
Normal @ rows[Counts, "QualityLevel"]
```

<!-- => <|Missing["KeyAbsent", "QualityLevel"] -> 30, 1 -> 82|> -->

Quality level $1$ is the in-kernel harness: timing distributions, detected steady state, recorded machine state, and no isolation. Levels $2$ and $3$ require pinned cores and operating-system-level isolation, and they are platform-bound rather than a matter of effort. Linux control groups can supply level $3$; macOS offers quality-of-service steering rather than core pinning and caps at level $2$; and the pods here, virtualized and shared, carry no isolation guarantee this harness can verify. So all eighty-two measured rows are level $1$, including the ones from the machine that could in principle do better, and the thirty rows without the field are the ones that never reached a timing at all. A cross-machine comparison at level $1$ is a comparison of three unisolated machines, which is what the factor-of-two caveat above is for.

## The Rows Are Ordinary Measurements

Nothing in the study is a special kind of record. Each row is the measurement schema with the study's context joined onto it, and it keeps the identifier it has in the store of the machine that produced it.

One row, with the fields that make it a measurement:

```wl
strassenRow = First @ Select[Normal[rows],
	#Implementation === "WAR-I-matmul-wl-strassen" && #Size === 2048 &];
KeyTake[strassenRow, {"Implementation", "Algorithm", "Size", "Machine", "Status",
	"Phase", "MedianTime", "Throughput", "QualityLevel", "Run", "Seed", "ID"}]
```

<!-- => <|"Implementation" -> "WAR-I-matmul-wl-strassen", "Algorithm" -> "WAR-A-000006", "Size" -> 2048, "Machine" -> "WAR-M-d432d060eaab72e5", "Status" -> "OK", "Phase" -> "WarmFirst", "MedianTime" -> Quantity[0.356369, "Seconds"], "Throughput" -> Quantity[48.20809100679352, "GigaFLOPs"/"Seconds"], "QualityLevel" -> 1, "Run" -> "WAR-RUN-ae22d3d7dd43da5b", "Seed" -> 0, "ID" -> "WAR-MS-ee7318dc8cab79940e4f338c6ec0b677"|> -->

---

The methodology travels with the numbers, so a median can be read back as a median of something specific; everything it records is a count or a dimensionless tolerance:

```wl
strassenRow["Methodology"]
```

<!-- => <|"Warmup" -> 2, "Batches" -> 10, "BatchSize" -> 1, "Timed" -> "Apply", "Clock" -> "AbsoluteTiming", "SteadyStateTolerance" -> 0.05|> -->

---

The full per-call distribution is kept, never a summary, and every sample carries its second:

```wl
Normal @ strassenRow["Timings"]
```

<!-- => {Quantity[0.388195, "Seconds"], Quantity[0.38188, "Seconds"], Quantity[0.331927, "Seconds"], Quantity[0.345042, "Seconds"], Quantity[0.346657, "Seconds"], Quantity[0.336538, "Seconds"], Quantity[0.366081, "Seconds"], Quantity[0.384821, "Seconds"], Quantity[0.341508, "Seconds"], Quantity[0.381569, "Seconds"]} -->

---

The run a row belongs to holds the calibration of the machine at that time. On that machine, <code>[MeasurementStore]()</code> gives the original record for the row's `"ID"`:

```wl
AlgorithmStudy["MatrixProduct", "Runs"][SelectFirst[#Run === strassenRow["Run"] &], "Calibration"]
```

<!-- => Dataset of the calibration record "WAR-CAL-9eb28a8fb8547ed91ca6ea5eebe96da1": SortRealsTime 0.001845 s, DenseDotTime 0.000118 s, HashTime 0.000442 s -->

---

Each run of the study script is itself a record, naming the script, the paclet version, the ladder and the seed that reproduce it:

```wl
AlgorithmStudy["MatrixProduct", "Runs"][
	All, {"Run", "Machine", "Script", "PacletVersion", "Ladder", "Seed"}]
```

<!-- => Dataset: three runs, all script scripts/studies/matmul.wls, PacletVersion 0.1.0, seed 0, ladders {64,…,1024} on the pods and {64,…,2048} on the Apple machine -->

The chain closes there. A rate in the plot above comes from a median, which comes from a stored distribution, which belongs to a row, which names an implementation in the registry, an algorithm with a symbolic complexity claim, a machine with a profile and measured ceilings, a quality level, and a run that holds the calibration and says which script produced it with which seed. Every step of that chain is queryable. The verdicts in between, the winner, the crossovers and the consistency of a measured exponent with a claimed bound, are computed from the rows by `scripts/build_study.wls` in the source repository, so they can be computed again whenever the rows change.
