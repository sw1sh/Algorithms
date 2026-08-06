# Units rulebook

Binding for every record, option and projection in this repository. The rules
below are checkable: each states the requirement imperatively and, where it
helps, gives a one-line good/bad pair. When a rule and a file disagree, the file
is wrong.

The shape of the problem: a stored number with no unit is a number whose meaning
lives in a field name, a comment, or a reader's memory. Field names drift,
comments go stale, and memory is not machine readable. Quantities carry the unit
with the value, so a consumer that never read this file still gets it right.

## A. What carries a unit

### 1. Dimensional values are `Quantity`; dimensionless values stay plain

A value with a physical dimension is stored as a `Quantity` (or, for a
distribution of them, a `QuantityArray`). A value without one is stored as a
plain number.

Dimensional, so `Quantity`:

| Kind | Unit |
| --- | --- |
| Times, durations, cold starts, wall clocks | `"Seconds"` |
| Latencies quoted at hardware scale | `"Nanoseconds"` |
| Memory, cache and line sizes | `"Bytes"` |
| Throughput | `"Gigaflops"` |
| Bandwidth | `"Gigabytes"/"Seconds"` |
| Energy, when it arrives | `"Joules"` |

### 2. Never wrap a count, a ratio, or an exponent

These stay plain numbers. A unit on a dimensionless number is noise, and it
breaks arithmetic that has no business carrying units.

- Counts: `Repetitions`, `Batches`, `BatchSize`, cores, qubits, shots, records,
  `Warmup`, `ProcessorCount`.
- Ratios and fractions: `LoadPerCore`, `FractionOfPeak`, `Ratio`, speedups.
- Exponents and their standard errors.
- Relative tolerances and accuracy targets. A relative Frobenius residual is
  dimensionless; so is `SteadyStateTolerance`.
- Probabilities, confidence levels, schema versions, quality levels.

- Bad: `"Batches" -> Quantity[40, "Batches"]`
- Good: `"Batches" -> 40`

### 3. A field name never repeats the unit its value carries

Once the value is a `Quantity`, the `…Seconds` / `…Bytes` suffix is a second,
weaker copy of the unit that can fall out of step with the first. Drop it, and
rename on conversion only: a key whose value is still a plain number keeps its
unit-bearing name, because there the name is the only clue.

| v1 name | v2 name |
| --- | --- |
| `ColdSeconds` | `ColdTime` |
| `MedianSeconds` | `MedianTime` |
| `SortRealsSeconds` | `SortRealsTime` |
| `DenseDotSeconds` | `DenseDotTime` |
| `HashSeconds` | `HashTime` |
| `PredictableSeconds` | `PredictableTime` |
| `UnpredictableSeconds` | `UnpredictableTime` |
| `DurationSeconds` | `Duration` |
| `QuantumSeconds` | `QuantumTime` |
| `MemoryBytes` | `Memory` |
| `ProcessMemoryBytes` | `ProcessMemory` |
| `CacheLineBytes` | `CacheLine` |
| `LineBytes` | `Line` |
| `L1DataBytes` | `L1Data` |
| `L1InstructionBytes` | `L1Instruction` |
| `L2Bytes` | `L2` |
| `MinimumBatchSeconds` (option) | `MinimumBatchTime` (option) |

Do not rename anything you are not also converting.

The rule admits no exception for a unit that reads like a metric. Rate columns
were first written as `GFLOPS`, `PeakGFLOPS`, `PeakFP64GFLOPS` and
`MachinePeakFP64GFLOPS` on the argument that the name identified the column
rather than the unit; it did both, and the value already said
`"GigaFLOPs"/"Seconds"`. They are `Throughput`, `PeakThroughput`,
`PeakFP64Throughput` and `MachinePeakFP64Throughput` (with `PeakThroughputSize`
following its column), because the unit is gigaflops and the metric is
throughput. A convention with a carve-out for the field that most plainly
violates it is not a convention.

| superseded name | current name |
| --- | --- |
| `GFLOPS` | `Throughput` |
| `PeakGFLOPS` | `PeakThroughput` |
| `PeakGFLOPSSize` | `PeakThroughputSize` |
| `PeakFP64GFLOPS` | `PeakFP64Throughput` |
| `MachinePeakFP64GFLOPS` | `MachinePeakFP64Throughput` |

These are renames within schema 2, not part of the v1 conversion above, and
they upgrade on read through the same mechanism.

### 4. A full distribution of timings is one `QuantityArray`

Store `"Timings"` as `QuantityArray[values, "Seconds"]`, not a list of
`Quantity` objects: it is compact, it packs, and it is what the schema comment
in `docs/DESIGN.md` always claimed. `Median`, `Max`, `Min`, `Length`, `Take`,
`Sort` and arithmetic against another `Quantity` all work on it, and `Median`
gives back a `Quantity` in seconds.

`QuantityArray[{}, "Seconds"]` evaluates to `{}` in the kernel, so a record with
no samples (any status that is not `"OK"`) carries `"Timings" -> {}`. That is
the empty distribution, not a missing unit.

- Bad: `"Timings" -> {0.1, 0.2}` or `{Quantity[0.1, "Seconds"], Quantity[0.2, "Seconds"]}`
- Good: `"Timings" -> QuantityArray[{0.1, 0.2}, "Seconds"]`

## B. Options

### 5. An option accepts a `Quantity` or a bare number meaning seconds; the record stores the `Quantity`

Callers may write either form. Normalize on the way in with
`` Wolfram`Algorithms`PackageScope`toSeconds `` for arithmetic and
`` Wolfram`Algorithms`PackageScope`toTimeQuantity `` for anything that reaches
a record. A default value is written in the `Quantity` form.

System options follow their own convention: leave `TimeConstraint` alone, it
takes a bare number of seconds.

- Good: `"MinimumBatchTime" -> Quantity[5, "Milliseconds"]`
- Good: `"MinimumBatchTime" -> 0.005`
- Bad: an option named `"MinimumBatchSeconds"` that stores a bare number in a
  record

## C. The migration

### 6. Schema version 2, upgraded at read time, never rewritten on disk

Stores are append-only (`AGENTS.md` house rules): a v1 record already on disk,
inside the shipped study assets, or inside the prior-art assets is never
rewritten. A record's own `"SchemaVersion"` states the form it was written in.

Readers normalize on the way out.
`` Wolfram`Algorithms`PackageScope`upgradeRecord `` takes any stored record and
returns the v2 form: it renames v1 keys, converts bare numbers to quantities,
reconstitutes the JSON projections of rule 8, and is idempotent on a v2 record.
Every read path routes through it, so every consumer sees v2 regardless of what
is on disk. It recurses into the `"Methodology"`, `"Calibration"` and
`"CalibrationRecord"` sub-records, and leaves `"Metadata"` alone: caller-supplied
keys are not ours to rename.

- Bad: a migration script that loads the store and re-exports it in v2
- Good: `MeasurementStore[id]` returning the v2 form for a v1 file

### 7. New records are written in v2, and only in v2

Write `"SchemaVersion" -> 2` and the v2 names. Never emit a v1 name to make an
old consumer happy; fix the consumer.

## D. Projections

### 8. `jsonSanitize` projects quantities, and never lets one fall through

The JSONL index is the lossy external interchange, so it holds magnitudes plus a
unit string, in one shape per head:

| Head | Projection |
| --- | --- |
| `Quantity` | `<\|"Value" -> magnitude, "Unit" -> unitString\|>` |
| `QuantityArray` | `<\|"Values" -> magnitudes, "Unit" -> unitString\|>` |

`unitString` is `ToString[unit, InputForm]`, so a string unit arrives quoted
(`"\"Seconds\""`) and `upgradeRecord` strips the quotes on the way back. A
quantity that falls through to the `InputForm` catch-all silently corrupts the
index (a `QuantityArray` lands as an
`` QuantityArray[StructuredArray`StructuredData[…]] `` string), so every new
quantity-shaped head needs its own `jsonSanitize` rule.

## E. Worked example

A v1 measurement record, and the v2 record the same run produces now:

```wl
(* v1: units live in the field names, and the samples are bare reals *)
<|"SchemaVersion" -> 1, "Status" -> "OK",
  "ColdSeconds" -> 0.00194, "Timings" -> {0.0011, 0.0012, 0.0011},
  "Methodology" -> <|"Warmup" -> 2, "Batches" -> 3, "BatchSize" -> 8|>|>

(* v2: units live in the values, counts stay plain *)
<|"SchemaVersion" -> 2, "Status" -> "OK",
  "ColdTime" -> Quantity[0.00194, "Seconds"],
  "Timings" -> QuantityArray[{0.0011, 0.0012, 0.0011}, "Seconds"],
  "Methodology" -> <|"Warmup" -> 2, "Batches" -> 3, "BatchSize" -> 8|>|>
```

Reading the v1 record back gives the v2 form, and reading the v2 form again
changes nothing:

```wl
upgradeRecord[v1] === v2
upgradeRecord[upgradeRecord[v1]] === v2
```

Downstream, the unit survives the statistics:

```wl
Median[record["Timings"]]              (* Quantity[0.0011, "Seconds"] *)
Median[record["Timings"]] / record["ColdTime"]   (* 0.567, dimensionless *)
```

- Bad: `"MedianSeconds" -> Median[record["Timings"]]`, a name that repeats a
  unit the value already carries.
- Good: `"MedianTime" -> Median[record["Timings"]]`.

## F. Consuming a converted field

### 9. A consumer that needs a bare number asks for one; it never assumes one

Statistics over a `QuantityArray` stay dimensional, and a `Quantity` does not
enter a `Log`, a `LeastSquares` design matrix, or a plot coordinate. Divide by
the unit (or take `QuantityMagnitude`) at the point of use, and say which unit
you divided by.

- Bad: `Log[Median[record["Timings"]]]`, which stays unevaluated and quietly
  poisons every number derived from it.
- Good: `Log[Median[record["Timings"]] / Quantity[1, "Seconds"]]`.
