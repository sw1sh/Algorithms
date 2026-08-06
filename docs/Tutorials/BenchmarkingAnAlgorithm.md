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

Throughout, a value with a physical dimension is a <code>[Quantity]()</code> and a value without one is a plain number: times, cold starts and cache sizes carry their unit with them, while counts, batch sizes, exponents and relative tolerances stay bare. A field name therefore never repeats a unit its value already carries, and the complete timing distribution is one <code>[QuantityArray]()</code> in seconds.

## Machine Identity

Every measurement is keyed to the machine that produced it. <code>[MachineProfile]()</code> detects a structured hardware descriptor of the current machine and derives from the stable hardware tuple (model, core counts, cache hierarchy, memory) a `"MachineID"` that stays fixed across sessions and operating-system updates.

The stable identity of the current machine:

```wl
MachineProfile[]["MachineID"]
```

<!-- => "WAR-M-d432d060eaab72e5" (machine-specific; stable across sessions and OS patches) -->

---

The descriptor records cores and caches per core type, because on a hybrid CPU the performance and efficiency cores have different cache hierarchies. Core counts are counts, so they are plain integers; every cache size and the installed memory are quantities in bytes:

```wl
KeyTake[MachineProfile[], {"Model", "Cores", "CacheHierarchy", "Memory", "TopologyTrust"}]
```

<!-- => <|"Model" -> "Apple M3 Max", "Cores" -> <|"Performance" -> <|"PhysicalCores" -> 12, "LogicalCores" -> 12|>, "Efficiency" -> <|"PhysicalCores" -> 4, "LogicalCores" -> 4|>|>, "CacheHierarchy" -> <|"Performance" -> <|"L1Data" -> Quantity[131072, "Bytes"], "L1Instruction" -> Quantity[196608, "Bytes"], "L2" -> Quantity[16777216, "Bytes"], "CoresPerL2" -> 6|>, "Efficiency" -> <|"L1Data" -> Quantity[65536, "Bytes"], "L1Instruction" -> Quantity[131072, "Bytes"], "L2" -> Quantity[4194304, "Bytes"], "CoresPerL2" -> 4|>|>, "Memory" -> Quantity[51539607552, "Bytes"], "TopologyTrust" -> "Trusted"|> -->

---

The identity is two-level: everything that changes with a patch or with the minute (the operating-system build, the memory pressure of the running kernel, the load the machine is under) lives in <code>[MachineState]()</code> and is recorded alongside each individual measurement, never hashed into the machine identity. Folding volatile state into the identity would give the machine a new id at every system update and orphan all of its accumulated measurements.

The volatile state recorded with each measurement; the process memory is a quantity in bytes, while the load average and the load per core are dimensionless and stay plain:

```wl
MachineState[]
```

<!-- => <|"OSBuild" -> "25F84", "LoadAverage" -> 3.79, "LoadPerCore" -> 0.24, "WolframVersion" -> "15.0.1 for Mac OS X ARM (64-bit) (July 2, 2026)", "ProcessMemory" -> Quantity[257274048, "Bytes"], "Timestamp" -> DateObject[...]|> (load and memory vary per session) -->

## Calibration

Timings from two different machines cannot be made directly comparable: cross-machine normalization tops out at roughly a factor of two, a limit established in the DIMACS Implementation Challenges and still operative. Rather than pretending the correction away, every measurement carries a calibration record, a fixed, seeded reference workload timed on the same machine, so that a reader comparing numbers across machines can apply the correction themselves and knows its limits.

The calibration record of this machine, a best-of-five timing of a fixed sorting, dense matrix and hashing workload; each reference timing is a quantity, so the field naming it does not repeat the unit:

```wl
AlgorithmCalibrate[]
```

<!-- => <|"SchemaVersion" -> 2, "Suite" -> "WAR-CAL-v1", "Machine" -> "WAR-M-d432d060eaab72e5", "SortRealsTime" -> Quantity[0.00177, "Seconds"], "DenseDotTime" -> Quantity[0.000117, "Seconds"], "HashTime" -> Quantity[0.000442, "Seconds"], "Timestamp" -> DateObject[...], "ID" -> "WAR-CAL-e9ac5b78c67358d7351db9500d9eb3df"|> (timings vary per run) -->

The record is cached for the session and appended to the local calibration store; its `"ID"` is stamped into every measurement made on this machine.

## Measuring a Computation

<code>[AlgorithmBenchmark]()[*f*, *input*]</code> evaluates `f[input]` once cold, warms up, then measures repeatedly until the timings settle, and gives the full measurement record.

Measure sorting $10^4$ random reals, keeping at most ten measurement batches:

```wl
record = AlgorithmBenchmark[Sort, RandomReal[1, 10^4], MaxIterations -> 10]
```

<!-- => <|"SchemaVersion" -> 2, "Status" -> "OK", "ColdTime" -> Quantity[0.000178, "Seconds"], "Timings" -> QuantityArray[<8 samples>, "Seconds"], "Phase" -> "SteadyState", "Methodology" -> <|...|>, "Correctness" -> <|...|>, "Metadata" -> <||>, "Machine" -> "WAR-M-d432d060eaab72e5", "MachineState" -> <|...|>, "Environment" -> <|...|>, "Calibration" -> "WAR-CAL-...", "QualityLevel" -> 1, "Timestamp" -> DateObject[...], "Measurer" -> ...|> (the timings, the batch count and the detected phase vary per run) -->

The record is written at schema version 2: the dimensional fields are quantities, the counts inside `"Methodology"` are plain, and a record written under the older schema is upgraded to this form when it is read back rather than rewritten on disk.

---

The record keeps the complete per-call timing distribution, never a summary; a stored mean cannot be reanalyzed later, and every benchmarking effort that kept only summaries lost its empirical history irrecoverably:

```wl
record["Timings"]
```

<!-- => a QuantityArray summary box, Dimensions: {8}, Unit: Seconds, MinMax {0.0000827018 s, 0.000084193 s} (8 to 10 samples, one per batch, varying per run) -->

---

The samples themselves, one per batch, each a per-call time:

```wl
Normal[record["Timings"]]
```

<!-- => {Quantity[0.00008419298245614035, "Seconds"], Quantity[0.00008368421052631579, "Seconds"], Quantity[0.00008287719298245613, "Seconds"], Quantity[0.00008338596491228071, "Seconds"], Quantity[0.00008270175438596492, "Seconds"], Quantity[0.00008340350877192983, "Seconds"], Quantity[0.0000836140350877193, "Seconds"], Quantity[0.00008333333333333333, "Seconds"]} (varies per run) -->

---

The cold first call, which includes autoloading and caching effects, is measured separately from the warmed per-call times:

```wl
record["ColdTime"]
```

<!-- => Quantity[0.000178, "Seconds"] (varies per run; roughly 2x the steady per-call time) -->

---

<code>[Median]()</code> over the stored distribution gives back the warmed per-call time in seconds, so the unit survives the statistic:

```wl
Median[record["Timings"]]
```

<!-- => Quantity[0.00008339473684210527, "Seconds"] (varies per run) -->

---

The methodology travels with the numbers: calls faster than the timing floor are batched so that every timed sample is well above the clock's resolution, and each batch contributes one per-call sample. The floor is the `"MinimumBatchTime"` option, which defaults to `Quantity[0.01, "Seconds"]` and accepts either a <code>[Quantity]()</code> or a bare number meaning seconds. Everything the methodology records is a count or a dimensionless tolerance, so nothing here is a quantity:

```wl
record["Methodology"]
```

<!-- => <|"Warmup" -> 2, "Batches" -> 8, "BatchSize" -> 57, "Timed" -> "Apply", "Clock" -> "AbsoluteTiming", "SteadyStateTolerance" -> 0.05|> (the batch count and batch size vary with the machine and the run) -->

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

A computation whose result fails verification gets the status `"WrongAnswer"` and contributes no timings at all; the empty distribution is the empty list, since `QuantityArray[{}, "Seconds"]` evaluates to `{}`:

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

<!-- => "WAR-MS-8071ade10170228d60794ef7e1992ae3" (content-derived, differs per record) -->

---

Any stored record reads back by id in the current schema form, carrying the machine identity and the calibration that make it interpretable later:

```wl
KeyTake[MeasurementStore[stored["ID"]], {"Status", "Phase", "Machine", "Calibration"}]
```

<!-- => <|"Status" -> "OK", "Phase" -> "SteadyState", "Machine" -> "WAR-M-...", "Calibration" -> "WAR-CAL-..."|> -->

---

<code>[MeasurementStore]()[]</code> lists every measurement id in the local store; a few of them:

```wl
Take[MeasurementStore[], UpTo[3]]
```

<!-- => {"WAR-MS-0059d8ed2c541c88610e1efcd3faf910", "WAR-MS-01910597383f923723ad519c74eca618", "WAR-MS-04757c61830e3b7f06b13c9585c6e96b"} (the local store grows with every run) -->

---

A tabular view across stored records:

```wl
Dataset[
    KeyTake[MeasurementStore[#], {"Status", "Phase", "Machine", "Timestamp"}] & /@
        Take[MeasurementStore[], UpTo[3]]
]
```

<!-- => Dataset with one row per record: Status, Phase, Machine, Timestamp -->

Alongside the full records, the store maintains a deliberately lossy JSON index, readable as `MeasurementStore["Dataset"]`. The index is the external interchange format; the WXF records remain canonical. JSON carries no quantities, so the index holds each one as its magnitude beside its unit string, and the reader rebuilds the quantity on the way out.

## Measured Scaling versus Claimed Bounds

A wall-clock timing rots with its hardware, but the growth exponent fitted from timings up a ladder of instance sizes outlives the machine that measured it. <code>[ComplexityConsistency]()[*f*, *generator*, *sizes*, *claim*]</code> benchmarks *f* on `generator[n]` at each size, fits the slope of the log-log timing curve, and compares the measured exponent against the polynomial exponent of a claimed <code>[ComplexityBound]()</code>. It runs on generator ladders only: a frozen collection of heterogeneous instances gives a statistically meaningless exponent.

Check `Sort` against its claimed $O(n \log n)$ bound on a ladder of random-real instances:

```wl
consistency = ComplexityConsistency[Sort, RandomReal[1, #] &,
    {2000, 8000, 32000, 128000}, ComplexityBound[\[FormalN] Log[\[FormalN]]]]
```

<!-- => <|"MeasuredExponent" -> 1.26, "ExponentStandardError" -> 0.06, "ClaimedExponent" -> 1, "Claim" -> O(n log n), "Consistent" -> True, "Sizes" -> {2000, 8000, 32000, 128000}, "MedianTime" -> <|2000 -> Quantity[0.000013967999999999999, "Seconds"], 8000 -> Quantity[0.00006178985507246376, "Seconds"], 32000 -> Quantity[0.0004885333333333334, "Seconds"], 128000 -> Quantity[0.002328125, "Seconds"]|>, "Basis" -> "GeneratorLadder", "Machine" -> "WAR-M-d432d060eaab72e5"|> (timings vary per run) -->

The per-size medians are quantities and the fitted exponent is not: an exponent is dimensionless, and so is its standard error. The measured exponent sits above the claimed polynomial exponent of $1$ because logarithmic factors and cache effects blur measured slopes by a few tenths at practical sizes; the default consistency tolerance of $0.35$ absorbs exactly that blur.

---

The median timings up the ladder on log-log axes, whose slope is the measured exponent; a plot coordinate is a bare number, so each median is divided by the second first:

```wl
ListLogLogPlot[consistency["MedianTime"] / Quantity[1, "Seconds"],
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

<!-- => <|"MeasuredExponent" -> 1.26, "ClaimedExponent" -> 2, "Consistent" -> False|> (the exponent varies slightly per run) -->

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
