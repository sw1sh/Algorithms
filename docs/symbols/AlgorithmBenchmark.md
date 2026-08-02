---
Template: Symbol
Name: AlgorithmBenchmark
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/AlgorithmBenchmark
Keywords: [benchmark, timing distribution, measurement record, steady state, correctness]
SeeAlso: [AlgorithmCalibrate, MeasurementStore, MachineProfile, MachineState, AlgorithmBenchmarkRemote, ExternalBenchmark]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[AlgorithmBenchmark]()[*f*, *input*]</code> measures the repeated evaluation of *f*[*input*] and gives a measurement record with the full timing distribution, cold-start time, phase, correctness, machine identity and calibration.

## Details & Options

- The result is an association with the following fields:

| Field | Content |
|---|---|
| <code>"Status"</code> | `"OK"`, `"Timeout"`, `"Crash"`, `"WrongAnswer"` or `"NotConverged"` |
| <code>"ColdSeconds"</code> | time of the first evaluation, including any autoloading and caching |
| <code>"Timings"</code> | per-call timing samples in seconds, one per measurement batch |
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
| <code>"SchemaVersion"</code> | version of the record schema |

- `"Timings"` is the complete timing distribution, never a summary statistic: one sample per batch, each the batch time divided by the batch size, so that means, quantiles and spreads can be computed downstream from the stored samples.
- Calls faster than `"MinimumBatchSeconds"` are batched, so that every timed sample stays above the timing floor of the clock.
- Steady state is detected, never assumed: sampling stops before `MaxIterations` batches when the relative spread of the trailing window of eight samples falls below `"SteadyStateTolerance"`, giving `"Phase" -> "SteadyState"`; otherwise the phase is `"WarmFirst"`.
- With `"Verify" -> verifier`, `verifier[result, input]` is applied to the result of the first evaluation: `True` marks the record verified, `False` gives `"Status" -> "WrongAnswer"`, and `"NotConverged"` gives `"Status" -> "NotConverged"`.
- A single evaluation exceeding `TimeConstraint` gives `"Status" -> "Timeout"`; an evaluation producing `$Failed`, a `Failure` object or messages gives `"Status" -> "Crash"`.
- A record whose status is not `"OK"` has empty `"Timings"` and `"Phase" -> "Cold"`.
- `"QualityLevel"` grades the measurement platform, not the algorithm: the in-kernel harness always reports level 1; higher levels require pinned cores and operating-system isolation and are not produced by this function.
- With `"Store" -> True`, the record is appended to <code>[MeasurementStore]()</code> and gains an `"ID"` field.
- The following options can be given:

| Option | Default | Description |
|---|---|---|
| <code>MaxIterations</code> | <code>40</code> | maximum number of measurement batches after warmup |
| <code>"Warmup"</code> | <code>2</code> | number of untimed evaluations before sampling |
| <code>TimeConstraint</code> | <code>60</code> | seconds allowed for a single evaluation and for the whole sampling budget |
| <code>"Verify"</code> | <code>None</code> | verifier applied as `verifier[result, input]`, returning `True`, `False` or `"NotConverged"` |
| <code>"MinimumBatchSeconds"</code> | <code>0.01</code> | minimum duration of a timed batch; faster calls are batched |
| <code>"SteadyStateTolerance"</code> | <code>0.05</code> | relative spread of the trailing window that counts as steady state |
| <code>"Metadata"</code> | <code><\|\|></code> | caller-supplied metadata stored in the record |
| <code>"Store"</code> | <code>False</code> | whether to append the record to <code>[MeasurementStore]()</code> |

## Basic Examples

Measure summing one hundred machine reals and get the status of the measurement:

```wl
Needs["Wolfram`Algorithms`"]
record = AlgorithmBenchmark[Total, RandomReal[1, 100], MaxIterations -> 5];
record["Status"]
```

<!-- => "OK" -->

---

The record keeps the full timing distribution, one per-call sample for each batch:

```wl
record["Timings"]
```

<!-- => {3.71*10^-7, 3.68*10^-7, 3.71*10^-7, 3.71*10^-7, 3.65*10^-7} (per-call seconds; values vary) -->

---

Five batches are too few for steady-state detection, so the phase is warm-first:

```wl
record["Phase"]
```

<!-- => "WarmFirst" -->

## Scope

The first evaluation is timed separately as the cold-start time:

```wl
record["ColdSeconds"]
```

<!-- => 0.00003 (seconds; varies) -->

---

The methodology field records how the numbers were taken:

```wl
record["Methodology"]
```

<!-- => <|"Warmup" -> 2, "Batches" -> 5, "BatchSize" -> 334, "Timed" -> "Apply", "Clock" -> "AbsoluteTiming", "SteadyStateTolerance" -> 0.05|> -->

---

Without a verifier, the correctness field records that the result was not verified:

```wl
record["Correctness"]
```

<!-- => <|"Verified" -> Missing["NotVerified"], "By" -> None|> -->

---

The record carries the stable machine identity of <code>[MachineProfile]()</code>:

```wl
record["Machine"]
```

<!-- => "WAR-M-d432d060eaab72e5" (machine-specific) -->

---

The environment field records the kernel and system the measurement ran in:

```wl
record["Environment"]
```

<!-- => <|"KernelVersion" -> "15.0.0 for Mac OS X ARM (64-bit) ...", "SystemID" -> "MacOSX-ARM64", "ProcessorCount" -> 16, "ParallelKernels" -> 0|> -->

---

The in-kernel harness always grades its platform as quality level 1:

```wl
record["QualityLevel"]
```

<!-- => 1 -->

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

The cold-start time of a timeout record is the time constraint itself:

```wl
AlgorithmBenchmark[(Pause[#]; #) &, 1, TimeConstraint -> 0.2]["ColdSeconds"]
```

<!-- => 0.2 -->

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

### MinimumBatchSeconds

Microsecond-scale calls are batched so that each timed sample exceeds the floor:

```wl
AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5]["Methodology", "BatchSize"]
```

<!-- => 5000 (chosen so a batch exceeds 0.01 s; varies with call speed) -->

---

With a zero floor, every call is timed individually:

```wl
AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5, "MinimumBatchSeconds" -> 0]["Methodology", "BatchSize"]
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

<!-- => "WAR-MS-58dfce7404d975b1d2d4ddc0a3a8a91d" (content-derived; varies) -->

The stored record is read back from <code>[MeasurementStore]()</code> by its id:

```wl
MeasurementStore[stored["ID"]]["Status"]
```

<!-- => "OK" -->

## Properties and Relations

Every record carries the id of the calibration record of <code>[AlgorithmCalibrate]()</code>:

```wl
record["Calibration"] === AlgorithmCalibrate[]["ID"]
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
