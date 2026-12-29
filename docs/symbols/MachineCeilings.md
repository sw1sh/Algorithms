---
Template: Symbol
Name: MachineCeilings
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/MachineCeilings
Keywords: [performance ceilings, roofline, peak flops, memory bandwidth, latency, benchmarking]
SeeAlso: [MachineProfile, MachineState, AlgorithmBenchmark, AlgorithmCalibrate]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [ProfilingAcrossMachines]
---

## Usage

<code>[MachineCeilings]()[]</code> gives the measured performance ceilings of the current machine, reading the stored record for the machine when one exists.

<code>[MachineCeilings]()["Refresh"]</code> re-measures the ceilings and appends a fresh record to the store.

## Details & Options

- <code>[MachineCeilings]()[]</code> returns an association with the following fields:

| field | contents |
|---|---|
| <code>"SchemaVersion"</code> | version of the record schema, currently `2` |
| <code>"Suite"</code> | the measurement-suite version, currently `"WL-CEIL-v1"` |
| <code>"Machine"</code> | the `"MachineID"` of <code>[MachineProfile]()</code> the record belongs to |
| <code>"MachineState"</code> | a <code>[MachineState]()</code> snapshot taken at measurement time |
| <code>"PeakThroughput"</code> | measured fp64 floating-point peak |
| <code>"AchievableBandwidth"</code> | streaming-read bandwidth at a ladder of memory footprints |
| <code>"PointerChase"</code> | dependent-load latency at a ladder of memory footprints |
| <code>"BranchDelta"</code> | timing delta between predictable and unpredictable branches |
| <code>"QualityLevel"</code> | evidence grade of the suite, currently `1` |
| <code>"Timestamp"</code> | the moment of measurement, as a UTC `DateObject` |

- The `"WL-CEIL-v1"` suite measures ceilings as achievable from within the Wolfram kernel, so the values are kernel-relative by construction and graded `"QualityLevel"` `1`, not absolute hardware limits.
- Every ceiling carries its unit as a <code>[Quantity]()</code>: throughput in billions of floating-point operations per second, bandwidth in gigabytes per second, pointer-chase latency in nanoseconds, and the two branch timings in seconds. The quality level and the branch `"Ratio"` are dimensionless and stay plain numbers.
- `"PeakThroughput"` reports the fp64 rate of a 1024×1024 dense matrix product through BLAS, counting $2 n^3$ floating-point operations.
- `"AchievableBandwidth"` reports streaming-read bandwidth at footprints of 32 kB, 256 kB, 4 MB, 64 MB and 512 MB, spanning the cache hierarchy; the keys are the footprint sizes in bytes, written as strings.
- `"PointerChase"` reports per-load latency of a dependent-load walk over a random permutation at footprints of 4 MB, 64 MB and 512 MB, together with a `"Caveat"` field: the measurement includes the virtual-machine loop overhead, so only DRAM-scale footprints are meaningful.
- `"BranchDelta"` reports `"PredictableTime"` and `"UnpredictableTime"`, the timings of identical work over sorted and shuffled data, and their `"Ratio"`, exposing the cost of branch misprediction.
- Records are append-only and keyed by the pair of machine identity and suite version; a stored record is never modified, only superseded by a newer one. A record written before the ceilings carried units is normalized on the way out, so every record read back is in the current schema form whatever form it was written in.
- Records are stored under `$AlgorithmsDataDirectory`; a stored record additionally carries a content-derived `"ID"` beginning with `"WAR-CEIL-"`.
- When no stored record matches the current machine and suite, <code>[MachineCeilings]()[]</code> measures one first, which is equivalent to <code>[MachineCeilings]()["Refresh"]</code>.
- Re-measuring runs the full suite and can take a minute or more.

## Basic Examples

The ceilings record of the current machine, read from the per-machine store; it is measured first if no record exists yet:

```wl
Keys[MachineCeilings[]]
```

<!-- => {"SchemaVersion", "Suite", "Machine", "MachineState", "PeakThroughput", "AchievableBandwidth", "PointerChase", "BranchDelta", "QualityLevel", "Timestamp", "ID"} -->

---

The measured fp64 floating-point peak; the values are machine-dependent:

```wl
MachineCeilings[]["PeakThroughput"]
```

<!-- => <|"fp64" -> Quantity[393.312, "GigaFLOPs"/"Seconds"], "Kernel" -> "DenseDot1024"|> (on this M3 Max) -->

## Scope

Streaming-read bandwidth across the cache hierarchy, keyed by footprint in bytes:

```wl
MachineCeilings[]["AchievableBandwidth"]
```

<!-- => <|"32000" -> Quantity[71.94, "Gigabytes"/"Seconds"], "256000" -> Quantity[85.52, "Gigabytes"/"Seconds"], "4000000" -> Quantity[384.62, "Gigabytes"/"Seconds"], "64000000" -> Quantity[135.02, "Gigabytes"/"Seconds"], "512000000" -> Quantity[119.21, "Gigabytes"/"Seconds"]|> (this machine) -->

---

Dependent-load latency per footprint, with its measurement caveat attached:

```wl
MachineCeilings[]["PointerChase"]
```

<!-- => <|"4000000" -> Quantity[9.6415, "Nanoseconds"], "64000000" -> Quantity[82.361, "Nanoseconds"], "512000000" -> Quantity[113.795, "Nanoseconds"], "Caveat" -> "includes WVM loop overhead; meaningful at DRAM-scale footprints only"|> (this machine) -->

---

The branch-predictability delta, identical work over sorted and shuffled data; the two timings are quantities and their ratio is a plain number:

```wl
MachineCeilings[]["BranchDelta"]
```

<!-- => <|"PredictableTime" -> Quantity[0.0116, "Seconds"], "UnpredictableTime" -> Quantity[0.01419, "Seconds"], "Ratio" -> 1.2233, "Kernel" -> "WVMConditionalSum"|> (this machine) -->

---

The cost of a mispredicted branch is the difference of the two timings:

```wl
MachineCeilings[]["BranchDelta", "UnpredictableTime"] - MachineCeilings[]["BranchDelta", "PredictableTime"]
```

<!-- => Quantity[0.00259, "Seconds"] (this machine) -->

---

Re-measuring appends a fresh record for this machine; the full suite can take a minute or more to run:

```wl
#| eval: false
Keys[MachineCeilings["Refresh"]]
```

<!-- => {"SchemaVersion", "Suite", "Machine", "MachineState", "PeakThroughput", "AchievableBandwidth", "PointerChase", "BranchDelta", "QualityLevel", "Timestamp"} -->

## Properties and Relations

The record is keyed by the machine identity of <code>[MachineProfile]()</code>:

```wl
MachineCeilings[]["Machine"] === MachineProfile[]["MachineID"]
```

<!-- => True -->

---

The record embeds the <code>[MachineState]()</code> snapshot taken when the measurement ran:

```wl
Keys[MachineCeilings[]["MachineState"]]
```

<!-- => {"OSBuild", "WolframVersion", "ProcessMemory", "Timestamp"} (the keys of the snapshot the stored record was taken with) -->

## Possible Issues

The values are ceilings achievable from the Wolfram kernel, not absolute hardware limits; the pointer-chase entry says so explicitly:

```wl
MachineCeilings[]["PointerChase"]["Caveat"]
```

<!-- => "includes WVM loop overhead; meaningful at DRAM-scale footprints only" -->

---

Anything other than the documented argument forms is returned unevaluated:

```wl
MachineCeilings["Reset"]
```

<!-- => MachineCeilings["Reset"], unevaluated -->
