---
Template: Symbol
Name: AlgorithmBenchmark
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/AlgorithmBenchmark
Keywords: [benchmark, timing distribution, measurement record, steady state, correctness]
SeeAlso: [AlgorithmCalibrate, MeasurementStore, MachineProfile, MachineState, AlgorithmBenchmarkRemote, ExternalBenchmark]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BenchmarkingAnAlgorithm]
---

## Usage

<code>[AlgorithmBenchmark]()[*f*, *input*]</code> measures the repeated evaluation of *f*[*input*] and gives a measurement record with the full timing distribution, cold-start time, phase, correctness, machine identity and calibration.

## Details & Options

- The result is an association with the following fields:

| Field | Content |
|---|---|
| <code>"Status"</code> | `"OK"`, `"Timeout"`, `"Crash"`, `"WrongAnswer"` or `"NotConverged"` |
| <code>"ColdTime"</code> | time of the first evaluation, including any autoloading and caching |
| <code>"Timings"</code> | per-call timing samples, one per measurement batch |
| <code>"Phase"</code> | `"SteadyState"`, `"WarmFirst"` or `"Cold"` |
| <code>"Methodology"</code> | warmup count, batch count, batch size, timing mode and clock used |
| <code>"Correctness"</code> | verification outcome and the identity of the verifier |
| <code>"Metadata"</code> | caller-supplied metadata, stored unchanged |
| <code>"Machine"</code> | stable machine id from <code>[MachineProfile]()</code> |
| <code>"MachineState"</code> | volatile machine state from <code>[MachineState]()</code> |
| <code>"Environment"</code> | kernel version, system id, processor count and parallel kernel count |
| <code>"Calibration"</code> | id of the <code>[AlgorithmCalibrate]()</code> record for this machine |
| <code>"QualityLevel"</code> | grade of the measurement platform |
| <code>"Timestamp"</code> | measurement time in UTC |
| <code>"Measurer"</code> | user name of the measurer |
| <code>"SchemaVersion"</code> | version of the record schema, currently `2` |

- `"Timings"` is the complete timing distribution, never a summary statistic: one sample per batch, each the batch time divided by the batch size, so that means, quantiles and spreads can be computed downstream from the stored samples.
- Dimensional fields carry their units: `"ColdTime"` is a <code>[Quantity]()</code> in seconds and `"Timings"` is a <code>[QuantityArray]()</code> in seconds, so <code>[Median]()</code>, <code>[Max]()</code> and the rest give back times rather than bare reals. Counts and tolerances such as `"Batches"`, `"BatchSize"` and `"SteadyStateTolerance"` are dimensionless and stay plain numbers.
- Calls faster than `"MinimumBatchTime"` are batched, so that every timed sample stays above the timing floor of the clock.
- Steady state is detected, never assumed: sampling stops before `MaxIterations` batches when the relative spread of the trailing window of eight samples falls below `"SteadyStateTolerance"`, giving `"Phase" -> "SteadyState"`; otherwise the phase is `"WarmFirst"`.
- With `"Verify" -> verifier`, `verifier[result, input]` is applied to the result of the first evaluation: `True` marks the record verified, `False` gives `"Status" -> "WrongAnswer"`, and `"NotConverged"` gives `"Status" -> "NotConverged"`.
- A single evaluation exceeding `TimeConstraint` gives `"Status" -> "Timeout"`; an evaluation producing `$Failed`, a `Failure` object or messages gives `"Status" -> "Crash"`.
- A record whose status is not `"OK"` has `"Phase" -> "Cold"` and the empty timing distribution, which is `{}`: an empty <code>[QuantityArray]()</code> carries no samples to attach a unit to.
- `"QualityLevel"` grades the measurement platform, not the algorithm: the in-kernel harness always reports level 1; higher levels require pinned cores and operating-system isolation and are not produced by this function.
- With `"Store" -> True`, the record is appended to <code>[MeasurementStore]()</code> and gains an `"ID"` field.
- The following options can be given:

| Option | Default | Description |
|---|---|---|
| <code>MaxIterations</code> | <code>40</code> | maximum number of measurement batches after warmup |
| <code>"Warmup"</code> | <code>2</code> | number of untimed evaluations before sampling |
| <code>TimeConstraint</code> | <code>60</code> | seconds allowed for a single evaluation and for the whole sampling budget |
| <code>"Verify"</code> | <code>None</code> | verifier applied as `verifier[result, input]`, returning `True`, `False` or `"NotConverged"` |
| <code>"MinimumBatchTime"</code> | <code>Quantity[0.01, "Seconds"]</code> | minimum duration of a timed batch, as a <code>[Quantity]()</code> or a bare number of seconds; faster calls are batched |
| <code>"SteadyStateTolerance"</code> | <code>0.05</code> | relative spread of the trailing window that counts as steady state |
| <code>"Metadata"</code> | <code><\|\|></code> | caller-supplied metadata stored in the record |
| <code>"Store"</code> | <code>False</code> | whether to append the record to <code>[MeasurementStore]()</code> |

## Basic Examples

Measure summing one hundred machine reals and get the status of the measurement:

```wl
record = AlgorithmBenchmark[Total, RandomReal[1, 100], MaxIterations -> 5];
record["Status"]
```

<!-- => "OK" -->

The record keeps the full timing distribution, one per-call sample for each batch:

```wl
record["Timings"]
```

<!-- => QuantityArray[{2.818*^-7, 2.844*^-7, 2.740*^-7, 2.753*^-7, 2.753*^-7}, "Seconds"] (per-call times; values vary) -->

Five batches are too few for steady-state detection, so the phase is warm-first:

```wl
record["Phase"]
```

<!-- => "WarmFirst" -->

## Scope

The first evaluation is timed separately as the cold-start time:

```wl
AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5]["ColdTime"]
```

<!-- => Quantity[0.000013, "Seconds"] (varies) -->

---

The counts in the methodology field are dimensionless, so they stay plain numbers:

```wl
AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5]["Methodology"]
```

<!-- => <|"Warmup" -> 2, "Batches" -> 5, "BatchSize" -> 770, "Timed" -> "Apply", "Clock" -> "AbsoluteTiming", "SteadyStateTolerance" -> 0.05|> (the batch size varies with call speed) -->

---

Without a verifier, the correctness field records that the result was not verified:

```wl
AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5]["Correctness"]
```

<!-- => <|"Verified" -> Missing["NotVerified"], "By" -> None|> -->

---

The record carries the stable machine identity of <code>[MachineProfile]()</code>:

```wl
AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5]["Machine"]
```

<!-- => "WAR-M-d432d060eaab72e5" (machine-specific) -->

---

The environment field records the kernel and system the measurement ran in:

```wl
AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5]["Environment"]
```

<!-- => <|"KernelVersion" -> "15.0.1 for Mac OS X ARM (64-bit) (July 2, 2026)", "SystemID" -> "MacOSX-ARM64", "ProcessorCount" -> 16, "ParallelKernels" -> 0|> -->

---

The in-kernel harness always grades its platform as quality level 1:

```wl
AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5]["QualityLevel"]
```

<!-- => 1 -->

---

A statistic taken over the timing distribution comes back as a time, not as a bare real:

```wl
record = AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5];
Median[record["Timings"]]
```

<!-- => Quantity[2.753*^-7, "Seconds"] (varies) -->

Dividing a time by a time gives a dimensionless ratio; here the cold start against the steady-state median:

```wl
record["ColdTime"] / Median[record["Timings"]]
```

<!-- => 58.14 (varies) -->

## Options

### MaxIterations

Limit the measurement to five batches:

```wl
Length[AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5]["Timings"]]
```

<!-- => 5 -->

### Warmup

Skip the untimed warmup evaluations; the count is recorded in the methodology:

```wl
AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5, "Warmup" -> 0]["Methodology", "Warmup"]
```

<!-- => 0 -->

### TimeConstraint

An evaluation that exceeds the time constraint gives a timeout record:

```wl
AlgorithmBenchmark[(Pause[#]; #) &, 1, TimeConstraint -> 0.2]["Status"]
```

<!-- => "Timeout" -->

---

The cold-start time of a timeout record is the time constraint itself; `TimeConstraint` is a built-in option and keeps its bare-seconds convention:

```wl
AlgorithmBenchmark[(Pause[#]; #) &, 1, TimeConstraint -> 0.2]["ColdTime"]
```

<!-- => Quantity[0.2, "Seconds"] -->

### Verify

A verifier returning `True` marks the record verified:

```wl
AlgorithmBenchmark[Sort, {3, 1, 2}, "Verify" -> (OrderedQ[#1] &), MaxIterations -> 5]["Correctness"]
```

<!-- => <|"Verified" -> True, "By" -> "SuppliedVerifier"|> -->

---

A verifier returning `False` gives a wrong-answer record:

```wl
AlgorithmBenchmark[Sort, {3, 1, 2}, "Verify" -> (#1 === {1, 2} &), MaxIterations -> 5]["Status"]
```

<!-- => "WrongAnswer" -->

---

A verifier returning `"NotConverged"` gives a not-converged record:

```wl
AlgorithmBenchmark[Sort, {3, 1, 2}, "Verify" -> ("NotConverged" &), MaxIterations -> 5]["Status"]
```

<!-- => "NotConverged" -->

### MinimumBatchTime

Microsecond-scale calls are batched so that each timed sample exceeds the floor:

```wl
AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5]["Methodology", "BatchSize"]
```

<!-- => 1429 (chosen so a batch exceeds the default 0.01 second floor; varies with call speed) -->

---

A floor given as a quantity in any unit of time lowers the batch size:

```wl
AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5,
  "MinimumBatchTime" -> Quantity[5, "Milliseconds"]]["Methodology", "BatchSize"]
```

<!-- => 1250 (varies with call speed) -->

---

A bare number is read as seconds, and with a zero floor every call is timed individually:

```wl
AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5, "MinimumBatchTime" -> 0]["Methodology", "BatchSize"]
```

<!-- => 1 -->

### SteadyStateTolerance

With a loose tolerance, eight batches suffice for steady-state detection:

```wl
AlgorithmBenchmark[Total, Range[1000], MaxIterations -> 8, "SteadyStateTolerance" -> 1.0]["Phase"]
```

<!-- => "SteadyState" -->

### Metadata

Caller-supplied metadata is stored in the record unchanged:

```wl
AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5,
  "Metadata" -> <|"Implementation" -> "Total", "Instance" -> "Range[100]"|>]["Metadata"]
```

<!-- => <|"Implementation" -> "Total", "Instance" -> "Range[100]"|> -->

### Store

A stored record gains a content-derived id in the measurement store:

```wl
stored = AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5, "Store" -> True];
stored["ID"]
```

<!-- => "WAR-MS-04757c61830e3b7f06b13c9585c6e96b" (content-derived; varies) -->

The stored record is read back from <code>[MeasurementStore]()</code> by its id:

```wl
MeasurementStore[stored["ID"]]["Status"]
```

<!-- => "OK" -->

## Properties and Relations

Every record carries the id of the calibration record of <code>[AlgorithmCalibrate]()</code>:

```wl
AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5]["Calibration"] === AlgorithmCalibrate[]["ID"]
```

<!-- => True -->

---

A record stored with `"Store" -> True` is listed by <code>[MeasurementStore]()</code>:

```wl
restored = AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5, "Store" -> True];
MemberQ[MeasurementStore[], restored["ID"]]
```

<!-- => True -->

## Possible Issues

An evaluation that generates messages counts as a crash:

```wl
AlgorithmBenchmark[1/0 &, 0]["Status"]
```

<!-- => "Crash" -->

---

A record with a failed verification carries no warm timings:

```wl
AlgorithmBenchmark[Sort, {3, 1, 2}, "Verify" -> (#1 === {1, 2} &), MaxIterations -> 5]["Timings"]
```

<!-- => {} -->
