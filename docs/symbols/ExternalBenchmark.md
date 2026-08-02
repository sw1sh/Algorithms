---
Template: Symbol
Name: ExternalBenchmark
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/ExternalBenchmark
Keywords: [external evaluation, Python benchmarking, cross-language timing, bridge overhead]
SeeAlso: [AlgorithmBenchmark, AlgorithmBenchmarkRemote, AlgorithmCalibrate, MachineProfile, MachineState]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[ExternalBenchmark]()["Python", *setup*, *call*]</code> benchmarks the Python expression *call* after running the *setup* code, with all timing done in-process by the external runtime, and gives a measurement record with the external environment recorded.

## Details & Options

- <code>[ExternalBenchmark]()</code> never times across the language bridge: the external code times itself in-process and returns only finished numbers, so the `ExternalEvaluate` round trip (an overhead on the order of a millisecond, larger than many benchmark subjects) never enters a timing. The record's `"Methodology"` carries `"Bridge" -> "NotTimed"`.
- `"Python"` is currently the only supported language; its in-process clock is `time.perf_counter_ns`. Any other language gives `Failure["UnsupportedLanguage", …]` with an `ExternalBenchmark::lang` message.
- The measurement protocol matches <code>[AlgorithmBenchmark]()</code>: one cold timing, then untimed warmup calls, then individually timed repetitions, recorded as `"Phase" -> "WarmFirst"`.
- The record combines the external-side fields (`"ColdSeconds"`, `"Timings"` in seconds, and an `"Environment"` with the language, version, implementation and processor count) with the local `"Machine"`, `"MachineState"`, `"Calibration"` and `"Timestamp"` identity fields from <code>[MachineProfile]()</code>, <code>[MachineState]()</code> and <code>[AlgorithmCalibrate]()</code>.
- The `"Input"` option is an external expression evaluated once during setup and bound to the external variable `_input`, so the timed *call* can reference prepared input without rebuilding it.
- If the external evaluation itself fails (for example, a Python exception), the result is `Failure["ExternalBenchmarkFailed", …]` wrapping the external failure.
- The following options can be given:

| Option | Default | Description |
|---|---|---|
| <code>"Repetitions"</code> | <code>20</code> | number of individually timed calls |
| <code>"Warmup"</code> | <code>2</code> | untimed warmup calls before timing begins |
| <code>"Input"</code> | <code>"None"</code> | external expression evaluated once and bound to `_input` |

## Basic Examples

Benchmark sorting a reversed list in Python, with all timing done inside the Python process:

```wl
Needs["Wolfram`Algorithms`"]
record = ExternalBenchmark["Python",
  "data = list(range(1000, 0, -1))", "sorted(data)", "Repetitions" -> 5]
```

<!-- => <|"SchemaVersion" -> 1, "Status" -> "OK", "ColdSeconds" -> 3.958*^-6, "Timings" -> {3.084*^-6, 3.125*^-6, 2.958*^-6, 2.834*^-6, 2.875*^-6}, "Phase" -> "WarmFirst", "Methodology" -> <|"Warmup" -> 2, "Batches" -> 5, "BatchSize" -> 1, "Timed" -> "Apply", "Clock" -> "perf_counter_ns", "Bridge" -> "NotTimed"|>, "Environment" -> <|"Language" -> "Python", "Version" -> "3.12.1", "Implementation" -> "CPython", "ProcessorCount" -> 16|>, "Machine" -> "WAR-M-d432d060eaab72e5", "MachineState" -> <|…|>, "Calibration" -> "WAR-CAL-…", "QualityLevel" -> 1, "Timestamp" -> DateObject[…]|> -->

---

The timings are seconds per call, measured by the external runtime's own clock:

```wl
Mean[record["Timings"]]
```

<!-- => 2.9752*^-6 (machine-dependent) -->

---

The external environment is recorded with the measurement:

```wl
record["Environment"]
```

<!-- => <|"Language" -> "Python", "Version" -> "3.12.1", "Implementation" -> "CPython", "ProcessorCount" -> 16|> -->

## Scope

The setup code runs once before any timing and can import modules:

```wl
ExternalBenchmark["Python", "import math", "math.sqrt(2.0)",
  "Repetitions" -> 5]["Timings"]
```

<!-- => {2.92*^-7, 3.34*^-7, 2.08*^-7, 2.08*^-7, 1.66*^-7} (machine-dependent) -->

## Options

### "Repetitions"

Take more individually timed calls:

```wl
ExternalBenchmark["Python", "data = list(range(1000))", "sum(data)",
  "Repetitions" -> 10]["Methodology"]
```

<!-- => <|"Warmup" -> 2, "Batches" -> 10, "BatchSize" -> 1, "Timed" -> "Apply", "Clock" -> "perf_counter_ns", "Bridge" -> "NotTimed"|> -->

### "Warmup"

Run more untimed warmup calls before timing begins:

```wl
ExternalBenchmark["Python", "data = list(range(1000))", "sum(data)",
  "Repetitions" -> 10, "Warmup" -> 5]["Methodology"]
```

<!-- => <|"Warmup" -> 5, "Batches" -> 10, "BatchSize" -> 1, "Timed" -> "Apply", "Clock" -> "perf_counter_ns", "Bridge" -> "NotTimed"|> -->

### "Input"

The `"Input"` expression is evaluated once in the external session and bound to `_input` in the timed call:

```wl
ExternalBenchmark["Python", "", "sorted(_input)",
  "Input" -> "list(range(100, 0, -1))", "Repetitions" -> 5]["Timings"]
```

<!-- => {7.5*^-7, 7.5*^-7, 5.83*^-7, 5.42*^-7, 5.42*^-7} (machine-dependent) -->

## Properties and Relations

Although the timings are taken in the external runtime, the record carries the local machine identity from <code>[MachineProfile]()</code>:

```wl
ExternalBenchmark["Python", "", "1+1",
   "Repetitions" -> 3]["Machine"] === Lookup[MachineProfile[], "MachineID"]
```

<!-- => True -->

---

The methodology records that the language bridge is never part of any timing:

```wl
ExternalBenchmark["Python", "", "1+1", "Repetitions" -> 3]["Methodology"]
```

<!-- => <|"Warmup" -> 2, "Batches" -> 3, "BatchSize" -> 1, "Timed" -> "Apply", "Clock" -> "perf_counter_ns", "Bridge" -> "NotTimed"|> -->

## Possible Issues

A language without a benchmarking template gives a failure:

```wl
ExternalBenchmark["Julia", "", "1+1"]
```

<!-- => Failure["UnsupportedLanguage", <|"Language" -> "Julia"|>], with an ExternalBenchmark::lang message -->

---

An error in the external code gives a failure wrapping the external error:

```wl
ExternalBenchmark["Python", "", "undefined_name_xyz"]
```

<!-- => Failure["ExternalBenchmarkFailed", <|"Result" -> Failure["PythonError", …NameError…]|>] -->
