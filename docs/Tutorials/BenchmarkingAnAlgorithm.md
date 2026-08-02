---
Template: TechNote
Name: BenchmarkingAnAlgorithm
Title: Benchmarking an Algorithm
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/tutorial/BenchmarkingAnAlgorithm
Keywords: [benchmarking, timing distribution, calibration, machine profile, measurement record, scaling, growth exponent]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BehavioralFingerprints, TheQuantumAdvantageLedger]
---

A timing is not a benchmark. The same computation can run twice as fast on one machine as on another that `$SystemID` cannot tell apart; a mean over an unstated number of repetitions hides the cold start, the warmup drift and the outliers; and a timing of a computation that silently returned a wrong answer is worse than no timing at all. The Wolfram Algorithm Repository therefore treats every benchmark as a typed measurement record: the complete timing distribution, the correctness verdict, the identity and state of the machine, the calibration that relates the machine to others, and the methodology that produced the numbers, all in one association.

This note walks through the whole workflow: identify the machine with <code>[MachineProfile]()</code>, calibrate it with <code>[AlgorithmCalibrate]()</code>, measure a computation with <code>[AlgorithmBenchmark]()</code> under verification, store the record with <code>[MeasurementStore]()</code>, and check the measured scaling against a claimed bound with <code>[ComplexityConsistency]()</code>.

## Machine Identity

Every measurement is keyed to the machine that produced it. <code>[MachineProfile]()</code> detects a structured hardware descriptor of the current machine and derives from the stable hardware tuple (model, core counts, cache hierarchy, memory) a `"MachineID"` that stays fixed across sessions and operating-system updates.

The stable identity of the current machine:

```wl
Needs["Wolfram`Algorithms`"]
MachineProfile[]["MachineID"]
```

<!-- => "WAR-M-d432d060eaab72e5" (machine-specific; stable across sessions and OS patches) -->

---

The descriptor records cores and caches per core type, because on a hybrid CPU the performance and efficiency cores have different cache hierarchies:

```wl
KeyTake[MachineProfile[], {"Model", "Cores", "CacheHierarchy", "MemoryBytes", "TopologyTrust"}]
```

<!-- => <|"Model" -> "Apple M3 Max", "Cores" -> <|"Performance" -> <|"PhysicalCores" -> 12, ...|>, "Efficiency" -> ...|>, "CacheHierarchy" -> <|"Performance" -> <|"L1DataBytes" -> 131072, "L2Bytes" -> 16777216, ...|>, ...|>, "MemoryBytes" -> 51539607552, "TopologyTrust" -> "Trusted"|> -->

---

The identity is two-level: everything that changes with a patch (the operating-system build, the memory pressure of the running kernel) lives in <code>[MachineState]()</code> and is recorded alongside each individual measurement, never hashed into the machine identity. Folding volatile state into the identity would give the machine a new id at every system update and orphan all of its accumulated measurements.

The volatile state recorded with each measurement:

```wl
MachineState[]
```

<!-- => <|"OSBuild" -> "25F84", "WolframVersion" -> "15.0.0 for Mac OS X ARM (64-bit) ...", "ProcessMemoryBytes" -> 148487216, "Timestamp" -> DateObject[...]|> -->

## Calibration

Timings from two different machines cannot be made directly comparable: cross-machine normalization tops out at roughly a factor of two, a limit established in the DIMACS Implementation Challenges and still operative. Rather than pretending the correction away, every measurement carries a calibration record, a fixed, seeded reference workload timed on the same machine, so that a reader comparing numbers across machines can apply the correction themselves and knows its limits.

The calibration record of this machine, a best-of-five timing of a fixed sorting, dense matrix and hashing workload:

```wl
AlgorithmCalibrate[]
```

<!-- => <|"Suite" -> "WAR-CAL-v1", "Machine" -> "WAR-M-...", "SortRealsSeconds" -> 0.0017, "DenseDotSeconds" -> 0.00066, "HashSeconds" -> 0.00044, "Timestamp" -> DateObject[...], "ID" -> "WAR-CAL-..."|> -->

The record is cached for the session and appended to the local calibration store; its `"ID"` is stamped into every measurement made on this machine.

## Measuring a Computation

<code>[AlgorithmBenchmark]()[*f*, *input*]</code> evaluates `f[input]` once cold, warms up, then measures repeatedly until the timings settle, and gives the full measurement record.

Measure sorting $10^4$ random reals, keeping at most ten measurement batches:

```wl
record = AlgorithmBenchmark[Sort, RandomReal[1, 10^4], MaxIterations -> 10]
```

<!-- => <|"SchemaVersion" -> 1, "Status" -> "OK", "ColdSeconds" -> 0.00017, "Timings" -> {...}, "Phase" -> "SteadyState", "Methodology" -> <|...|>, "Correctness" -> <|...|>, "Metadata" -> <||>, "Machine" -> "WAR-M-...", "MachineState" -> <|...|>, "Environment" -> <|...|>, "Calibration" -> "WAR-CAL-...", "QualityLevel" -> 1, "Timestamp" -> DateObject[...], "Measurer" -> ...|> -->

---

The record keeps the complete per-call timing distribution, never a summary; a stored mean cannot be reanalyzed later, and every benchmarking effort that kept only summaries lost its empirical history irrecoverably:

```wl
record["Timings"]
```

<!-- => {0.0000864, 0.0000861, 0.0000858, ...} (~8-10 per-call seconds, one sample per batch) -->

---

The cold first call, which includes autoloading and caching effects, is measured separately from the warmed per-call times:

```wl
record["ColdSeconds"]
```

<!-- => 0.00026 (varies per run; roughly 2-3x the steady per-call time) -->

---

The median of the stored timing distribution is the warmed per-call time:

```wl
Median[record["Timings"]]
```

<!-- => 0.000103 (varies per run) -->

---

The methodology travels with the numbers: calls faster than the timing floor are batched so that every timed sample is well above the clock's resolution, and each batch contributes one per-call sample:

```wl
record["Methodology"]
```

<!-- => <|"Warmup" -> 2, "Batches" -> 8, "BatchSize" -> 59, "Timed" -> "Apply", "Clock" -> "AbsoluteTiming", "SteadyStateTolerance" -> 0.05|> -->

---

Steady state is detected, never assumed; the phase is `"SteadyState"` only when the relative spread of a trailing window of samples fell below the tolerance, and `"WarmFirst"` when the timings never settled within the iteration budget:

```wl
record["Phase"]
```

<!-- => "SteadyState" or "WarmFirst", depending on whether the trailing window settled on this run (both occur in practice) -->

## Verification

A timing of a wrong answer is not a benchmark of the algorithm. The `"Verify"` option supplies a verifier that is applied as `verifier[result, input]` after the cold call, and its verdict is recorded in the `"Correctness"` field of the measurement.

A verified measurement, where the verifier checks that the result is actually sorted:

```wl
KeyTake[
    AlgorithmBenchmark[Sort, RandomReal[1, 5000], "Verify" -> (OrderedQ[#1] &), MaxIterations -> 8],
    {"Status", "Correctness"}
]
```

<!-- => <|"Status" -> "OK", "Correctness" -> <|"Verified" -> True, "By" -> "SuppliedVerifier"|>|> -->

---

A computation whose result fails verification gets the status `"WrongAnswer"` and contributes no timings at all:

```wl
KeyTake[
    AlgorithmBenchmark[Reverse, Range[100], "Verify" -> (OrderedQ[#1] &)],
    {"Status", "Timings", "Correctness"}
]
```

<!-- => <|"Status" -> "WrongAnswer", "Timings" -> {}, "Correctness" -> <|"Verified" -> False, "By" -> "SuppliedVerifier"|>|> -->

## Storing Measurements

With `"Store" -> True`, the finished record is appended to the local measurement store under <code>[$AlgorithmsDataDirectory]()</code>. The store is append-only: records are immutable, keyed by a content-derived id, and are superseded rather than deleted. The `"Metadata"` option attaches caller-supplied context (which implementation, which instance) that queries can later filter on.

Store a verified measurement and read off its content-derived id:

```wl
stored = AlgorithmBenchmark[Sort, RandomReal[1, 10^4],
    MaxIterations -> 10, "Verify" -> (OrderedQ[#1] &), "Store" -> True,
    "Metadata" -> <|"Implementation" -> "Sort", "InstanceSize" -> 10^4|>];
stored["ID"]
```

<!-- => "WAR-MS-853b1079f8f24c24f418b03a874c5a91" (content-derived, differs per record) -->

---

Any stored record reads back by id, carrying the machine identity and the calibration that make it interpretable later:

```wl
KeyTake[MeasurementStore[stored["ID"]], {"Status", "Phase", "Machine", "Calibration"}]
```

<!-- => <|"Status" -> "OK", "Phase" -> "SteadyState", "Machine" -> "WAR-M-...", "Calibration" -> "WAR-CAL-..."|> -->

---

<code>[MeasurementStore]()[]</code> lists every measurement id in the local store; a few of them:

```wl
Take[MeasurementStore[], UpTo[3]]
```

<!-- => {"WAR-MS-0059d8ed2c541c88610e1efcd3faf910", "WAR-MS-04d10c9d1d7a65415d4d7a1bfb131071", "WAR-MS-04d291b9acd9a5c802bcca677ad0106d"} -->

---

A tabular view across stored records:

```wl
Dataset[
    KeyTake[MeasurementStore[#], {"Status", "Phase", "Machine", "Timestamp"}] & /@
        Take[MeasurementStore[], UpTo[3]]
]
```

<!-- => Dataset with one row per record: Status, Phase, Machine, Timestamp -->

Alongside the full records, the store maintains a deliberately lossy JSON index, readable as `MeasurementStore["Dataset"]`. The index is the external interchange format; the WXF records remain canonical.

## Measured Scaling versus Claimed Bounds

A wall-clock timing rots with its hardware, but the growth exponent fitted from timings up a ladder of instance sizes outlives the machine that measured it. <code>[ComplexityConsistency]()[*f*, *generator*, *sizes*, *claim*]</code> benchmarks *f* on `generator[n]` at each size, fits the slope of the log-log timing curve, and compares the measured exponent against the polynomial exponent of a claimed <code>[ComplexityBound]()</code>. It runs on generator ladders only: a frozen collection of heterogeneous instances gives a statistically meaningless exponent.

Check `Sort` against its claimed $O(n \log n)$ bound on a ladder of random-real instances:

```wl
consistency = ComplexityConsistency[Sort, RandomReal[1, #] &,
    {2000, 8000, 32000, 128000}, ComplexityBound[\[FormalN] Log[\[FormalN]]]]
```

<!-- => <|"MeasuredExponent" -> 1.23, "ExponentStandardError" -> 0.03, "ClaimedExponent" -> 1, "Claim" -> O(n log n), "Consistent" -> True, "Sizes" -> {2000, 8000, 32000, 128000}, "MedianSeconds" -> <|2000 -> 0.000014, ..., 128000 -> 0.0023|>, "Basis" -> "GeneratorLadder", "Machine" -> "WAR-M-..."|> -->

The measured exponent sits above the claimed polynomial exponent of $1$ because logarithmic factors and cache effects blur measured slopes by a few tenths at practical sizes; the default consistency tolerance of $0.35$ absorbs exactly that blur.

---

The median timings up the ladder on log-log axes, whose slope is the measured exponent:

```wl
ListLogLogPlot[consistency["MedianSeconds"],
    Joined -> True, Mesh -> All, AxesLabel -> {"n", "seconds"}, ImageSize -> Medium]
```

<!-- => a nearly straight line on log-log axes through the four measured medians -->

---

A quadratic claim for the same computation is rejected by the same measurements:

```wl
KeyTake[
    ComplexityConsistency[Sort, RandomReal[1, #] &,
        {2000, 8000, 32000, 128000}, ComplexityBound[\[FormalN]^2]],
    {"MeasuredExponent", "ClaimedExponent", "Consistent"}
]
```

<!-- => <|"MeasuredExponent" -> 1.25, "ClaimedExponent" -> 2, "Consistent" -> False|> -->

## Durable and Volatile Facts

The repository splits everything it stores by how it ages:

| Durable, written once and staying true | Volatile, rotting in one hardware generation |
| --- | --- |
| formal problem statements and input encodings | wall-clock timings |
| complexity claims under stated machine models | hardware-counter profiles |
| abstract operation counts | scalability curves |
| fitted growth exponents | energy figures |

Everything in the volatile column is machine-generated by the harness on this page, stamped with machine identity, machine state, environment, calibration and date, and ages out honestly. None of it is ever hand-authored, because hand-authored performance data becomes archaeology within a hardware generation while still looking authoritative.

The two design choices demonstrated above are what keep volatile records usable after their hardware is gone. The full timing distribution can be reanalyzed under questions nobody asked at measurement time, where a stored mean cannot. And since normalizing timings across machines is at best accurate to a factor of about two, the stored calibration record does not promise a precise conversion; it publishes the reference timings that let a reader make the correction honestly, with the error bar in plain sight. The durable residue of a benchmarking session is the fitted growth exponent and its consistency verdict against the claimed bound; the timings that produced it remain attached as evidence.
