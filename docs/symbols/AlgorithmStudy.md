---
Template: Symbol
Name: AlgorithmStudy
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/AlgorithmStudy
Keywords: [study, snapshot, cross-machine comparison, matrix multiplication, crossover, growth exponent]
SeeAlso: [AlgorithmData, AlgorithmBenchmark, MeasurementStore, MachineProfile, MachineCeilings, ComplexityConsistency]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [ProfilingAcrossMachines]
---

## Usage

<code>[AlgorithmStudy]()[]</code> gives the names of the available studies.

<code>[AlgorithmStudy]()[*name*]</code> gives the measurement rows of the study *name* as a <code>[Dataset]()</code>.

<code>[AlgorithmStudy]()[*name*, *property*]</code> gives the machines, runs, analysis or definition of the study.

## Details & Options

- A study is a script together with a committed snapshot of the measurements it made. <code>[AlgorithmStudy]()</code> reads the snapshot shipped with the paclet and measures nothing itself.
- The study `"MatrixProduct"` measures seven implementations of dense matrix multiplication on three machines, for sizes from 64 to 2048.
- Each row is a measurement record of the form given by <code>[AlgorithmBenchmark]()</code>, together with the implementation, problem size, median time, effective rate and run it belongs to.
- Attempts that gave no timing are rows too; `"Status"` tells them apart, as in `"RuntimeUnavailable"`, `"CompilationFailed"` or `"Timeout"`.
- The following properties can be given:

| Property | Content |
|---|---|
| <code>"Definition"</code> | the problem measured, the script that made the snapshot and the asset holding it |
| <code>"Machines"</code> | the machine records, keyed by machine identifier |
| <code>"Runs"</code> | one record per run of the script, with the state, ceilings and calibration of its machine |
| <code>"Analysis"</code> | rankings, crossovers, growth exponents and fractions of peak computed from the rows |

- `"Analysis"` was computed when the snapshot was assembled and is stored with it, so that every reader quotes the same numbers.
- Times and rates are <code>[Quantity]()</code> objects; sizes, exponents, fractions and ratios are plain numbers.
- Without the snapshot in the installed paclet the result is a <code>[Failure]()</code>. A name or property that is not listed leaves the expression unevaluated.

## Basic Examples

The available studies:

```wl
AlgorithmStudy[]
```

<!-- => {"MatrixProduct"} -->

---

The measurement rows of a study:

```wl
AlgorithmStudy["MatrixProduct"]
```

<!-- => Dataset of 112 rows -->

---

The median time and effective rate of the built-in matrix product at size 1024, on each of the three machines:

```wl
AlgorithmStudy["MatrixProduct"][
  Select[#Implementation === "WAR-I-matmul-wl-dot" && #Size === 1024 &],
  {"Machine", "MedianTime", "Throughput"}]
```

<!-- => Dataset of three rows: 0.00385267 s and 557.402 GigaFLOPs/s, 0.00595275 s and 360.755, 0.00623625 s and 344.355 -->

## Scope

The problem a study measures, the script that made it and the schema version its rows are given in:

```wl
AlgorithmStudy["MatrixProduct", "Definition"]
```

<!-- => <|"Label" -> "Dense matrix multiplication across machines", "Problem" -> "WAR-P-000003", "Asset" -> "MatrixProductStudy", "Script" -> "scripts/studies/matmul.wls", "SchemaVersion" -> 2|> -->

---

Count the rows by status, including the attempts that gave no timing:

```wl
AlgorithmStudy["MatrixProduct"][Counts, "Status"]
```

<!-- => Dataset of <|"CompilationFailed" -> 20, "RuntimeUnavailable" -> 10, "OK" -> 80, "Timeout" -> 2|> -->

---

The machines the study ran on:

```wl
AlgorithmStudy["MatrixProduct", "Machines"][All, {"Model", "Provider", "Memory", "RecordCount"}]
```

<!-- => Dataset keyed by machine id: an Apple M3 Max with 42 records and two PrimeIntellect pods with 35 records each -->

---

Each run of the script, with the sizes and the seed that reproduce its matrices:

```wl
AlgorithmStudy["MatrixProduct", "Runs"][All, {"Run", "Machine", "Ladder", "Seed"}]
```

<!-- => Dataset of three rows, seed 0, ladders {64, …, 1024} on the pods and {64, …, 2048} on the Apple machine -->

---

The parts of the analysis:

```wl
Keys[AlgorithmStudy["MatrixProduct", "Analysis"]]
```

<!-- => {"Sizes", "Implementations", "MachineIDs", "ByMachine", "CalibrationRatios", "Notes"} -->

---

The fastest implementation at each size on one machine:

```wl
AlgorithmStudy["MatrixProduct", "Analysis"]["ByMachine", "WAR-M-d432d060eaab72e5", "Winner"]
```

<!-- => <|"64" -> "WAR-I-matmul-py-numpy", …, "2048" -> "WAR-I-matmul-py-numpy"|> -->

---

The growth exponent fitted to the Strassen implementation on that machine, with its confidence interval and the claimed exponent:

```wl
KeyTake[
  AlgorithmStudy["MatrixProduct", "Analysis"][
    "ByMachine", "WAR-M-d432d060eaab72e5", "GrowthExponents", "WAR-I-matmul-wl-strassen"],
  {"MeasuredExponent", "ConfidenceInterval", "ClaimedExponent", "SeparatesFromCubic"}]
```

<!-- => <|"MeasuredExponent" -> 3.02, "ConfidenceInterval" -> {2.65, 3.39}, "ClaimedExponent" -> 2.80735, "SeparatesFromCubic" -> False|> -->

## Applications

Plot the median time of the built-in matrix product against the matrix size on each machine:

```wl
ListLogLogPlot[
  GroupBy[
    Select[Normal[AlgorithmStudy["MatrixProduct"]],
      #Implementation === "WAR-I-matmul-wl-dot" && #Status === "OK" &],
    Key["Machine"] -> ({#Size, QuantityMagnitude[#MedianTime, "Seconds"]} &)],
  Joined -> True, Mesh -> All, PlotLegends -> Automatic,
  Frame -> True, FrameLabel -> {"matrix size", "seconds"}, ImageSize -> 420]
```

<!-- => log-log plot with one curve per machine -->

## Properties and Relations

The problem a study measures is an entry of <code>[AlgorithmData]()</code>:

```wl
AlgorithmData[AlgorithmStudy["MatrixProduct", "Definition"]["Problem"], "Label"]
```

<!-- => "Dense matrix multiplication" -->

---

The implementations measured are entries too:

```wl
AlgorithmData["WAR-I-matmul-wl-strassen"]
```

<!-- => the implementation record of the Strassen product, attributed to algorithm WAR-A-000006 -->

## Possible Issues

A name that is not a study leaves the expression unevaluated:

```wl
AlgorithmStudy["Unknown"]
```

<!-- => AlgorithmStudy["Unknown"] -->

---

So does a property that a study does not have:

```wl
AlgorithmStudy["MatrixProduct", "Timings"]
```

<!-- => AlgorithmStudy["MatrixProduct", "Timings"] -->
