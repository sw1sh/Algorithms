---
Template: Symbol
Name: MeasurementStore
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/MeasurementStore
Keywords: [measurement store, append-only, provenance, benchmarking records]
SeeAlso: [AlgorithmBenchmark, AlgorithmCalibrate, $AlgorithmsDataDirectory]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BenchmarkingAnAlgorithm, ProfilingAcrossMachines]
---

## Usage

<code>[MeasurementStore]()[]</code> gives the ids of all measurement records in the local store.

<code>[MeasurementStore]()[*record*]</code> appends the measurement record *record* to the store and gives its id.

<code>[MeasurementStore]()[*id*]</code> gives the stored record with id *id*.

<code>[MeasurementStore]()["Dataset"]</code> gives the store's lossy JSON index as a <code>[Dataset]()</code>.

## Details & Options

- The store is append-only, in the `"measurements"` subdirectory of <code>[$AlgorithmsDataDirectory]()</code>: each record is one WXF file, alongside a JSON-lines index for external interchange; records are never modified or deleted, and corrections are made by appending superseding records.
- Ids are content-derived: `"WAR-MS-"` followed by 32 hexadecimal digits of the record's SHA-256 hash, so appending an identical record again stores nothing new and gives the same id.
- <code>[MeasurementStore]()[*record*]</code> accepts any association; <code>[AlgorithmBenchmark]()</code> with `"Store" -> True` appends its measurement record automatically.
- The record read back by id carries its `"ID"` as a field.
- Reading an id absent from the store gives `Missing["NotFound", id]`.
- A record is read back in the current schema form, `"SchemaVersion" -> 2`, whatever form it was written in: records written before the timing fields carried units are normalized on the way out, with `"ColdSeconds"` becoming `"ColdTime"` holding a <code>[Quantity]()</code> in seconds and `"Timings"` becoming a <code>[QuantityArray]()</code> in seconds. Nothing on disk is rewritten, so a record's own `"SchemaVersion"` states the form it was written in.
- The JSON index is lossy: dates become ISO strings, a <code>[Quantity]()</code> becomes its magnitude and unit string, and values without a JSON form are stored as their `InputForm` strings; the WXF file is the authoritative form of a record.
- <code>[MeasurementStore]()["Dataset"]</code> rows go through the same normalization, so the index rows carry quantities too.
- Only strings starting `"WAR-MS-"` are read as ids; any other argument is returned unevaluated.

## Basic Examples

Append a measurement record and get its content-derived id:

```wl
id = MeasurementStore[<|"Status" -> "OK", "Note" -> "manual"|>]
```

<!-- => "WAR-MS-c25e718dc14e6474f9bf0b0585a2ee58" -->

Read the record back by its id:

```wl
MeasurementStore[id]
```

<!-- => <|"SchemaVersion" -> 2, "Status" -> "OK", "Note" -> "manual", "ID" -> "WAR-MS-c25e718dc14e6474f9bf0b0585a2ee58"|> -->

The store lists the new id among all stored measurement ids:

```wl
MemberQ[MeasurementStore[], id]
```

<!-- => True -->

## Scope

<code>[AlgorithmBenchmark]()</code> with `"Store" -> True` appends its record automatically:

```wl
stored = AlgorithmBenchmark[Total, Range[100], MaxIterations -> 5, "Store" -> True];
stored["ID"]
```

<!-- => "WAR-MS-8dcefa4ee4573fbd3a33251d1fd0b105" (content-derived; varies) -->

The full measurement record round-trips through the store:

```wl
MeasurementStore[stored["ID"]]["Status"]
```

<!-- => "OK" -->

A timing distribution survives the round trip with its unit attached:

```wl
Median[MeasurementStore[stored["ID"]]["Timings"]]
```

<!-- => Quantity[2.408*^-7, "Seconds"] (varies) -->

---

The lossy JSON index of the store as a <code>[Dataset]()</code>:

```wl
MeasurementStore["Dataset"]
```

<!-- => Dataset of index rows, one per stored record -->

## Properties and Relations

Ids are content-derived, so appending an identical record gives the same id and stores nothing new:

```wl
MeasurementStore[<|"Status" -> "OK", "Note" -> "manual"|>] ===
  MeasurementStore[<|"Status" -> "OK", "Note" -> "manual"|>]
```

<!-- => True -->

## Possible Issues

Reading an id absent from the store gives a missing value:

```wl
MeasurementStore["WAR-MS-0000000000000000"]
```

<!-- => Missing["NotFound", "WAR-MS-0000000000000000"] -->

---

A string that does not start with `"WAR-MS-"` is not an id, and the call is returned unevaluated:

```wl
MeasurementStore["nope"]
```

<!-- => MeasurementStore["nope"] -->
