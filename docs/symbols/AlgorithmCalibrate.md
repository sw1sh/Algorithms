---
Template: Symbol
Name: AlgorithmCalibrate
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/AlgorithmCalibrate
Keywords: [calibration, reference workload, cross-machine comparison, benchmarking]
SeeAlso: [AlgorithmBenchmark, MeasurementStore, MachineProfile, MachineCeilings]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BenchmarkingAnAlgorithm]
---

## Usage

<code>[AlgorithmCalibrate]()[]</code> runs the fixed reference workload on this machine and gives its timing record.

## Details & Options

- The workload is the fixed, seeded suite `"WAR-CAL-v1"`: sorting $10^5$ random reals, a $256 \times 256$ dense real matrix product, and the SHA-256 hash of a fixed string; each part is timed as the best of five runs.
- The record has the fields `"SchemaVersion"`, `"Suite"`, `"Machine"`, `"SortRealsTime"`, `"DenseDotTime"`, `"HashTime"`, `"Timestamp"` and `"ID"`.
- The three reference timings are <code>[Quantity]()</code> objects in seconds, so a ratio taken between two machines' records is dimensionless. `"Suite"` names the workload, not the schema; the schema form is `"SchemaVersion"`, currently `2`.
- The record is computed once per kernel session and cached; repeated calls give the identical record.
- The record is appended to the local calibrations store, and its `"ID"` is recorded as the `"Calibration"` field of every measurement record produced by <code>[AlgorithmBenchmark]()</code>.
- Normalizing timings between machines from calibration numbers is reliable only to within roughly a factor of two; measurement records therefore carry the calibration id rather than corrected timings, so the correction can be applied and judged explicitly.

## Basic Examples

Run the reference workload and identify the suite:

```wl
cal = AlgorithmCalibrate[];
cal["Suite"]
```

<!-- => "WAR-CAL-v1" -->

The calibration record has a fixed set of fields:

```wl
Keys[cal]
```

<!-- => {"SchemaVersion", "Suite", "Machine", "SortRealsTime", "DenseDotTime", "HashTime", "Timestamp", "ID"} -->

The three reference timings, each carrying its unit:

```wl
KeyTake[cal, {"SortRealsTime", "DenseDotTime", "HashTime"}]
```

<!-- => <|"SortRealsTime" -> Quantity[0.001839, "Seconds"], "DenseDotTime" -> Quantity[0.000218, "Seconds"], "HashTime" -> Quantity[0.000441, "Seconds"]|> (machine-specific) -->

## Scope

The record names the machine it was measured on, by the stable id of <code>[MachineProfile]()</code>:

```wl
AlgorithmCalibrate[]["Machine"]
```

<!-- => "WAR-M-d432d060eaab72e5" (machine-specific) -->

---

The record's own id in the calibrations store:

```wl
AlgorithmCalibrate[]["ID"]
```

<!-- => "WAR-CAL-ce5a564731837adadc216a441c64b08e" (content-derived; varies) -->

## Properties and Relations

A ratio of two reference timings is dimensionless, because the units cancel:

```wl
cal = AlgorithmCalibrate[];
cal["SortRealsTime"] / cal["DenseDotTime"]
```

<!-- => 8.0407 (machine-specific) -->

---

The calibration is cached for the session, so a repeated call gives the identical record:

```wl
AlgorithmCalibrate[] === AlgorithmCalibrate[]
```

<!-- => True -->

---

Every measurement record of <code>[AlgorithmBenchmark]()</code> carries this calibration id:

```wl
AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5]["Calibration"] === AlgorithmCalibrate[]["ID"]
```

<!-- => True -->

## Possible Issues

<code>[AlgorithmCalibrate]()</code> takes no arguments; any argument form is returned unevaluated:

```wl
AlgorithmCalibrate[1]
```

<!-- => AlgorithmCalibrate[1] -->
