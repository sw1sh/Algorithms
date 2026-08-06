---
Template: Symbol
Name: ExternalBenchmark
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/ExternalBenchmark
Keywords: [external evaluation, Python benchmarking, C benchmarking, cross-language timing, bridge overhead]
SeeAlso: [AlgorithmBenchmark, AlgorithmBenchmarkRemote, AlgorithmCalibrate, MachineProfile, MachineState]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[ExternalBenchmark]()["Python", *setup*, *call*]</code> benchmarks the Python expression *call* after running the *setup* code, with all timing done in-process by the external runtime, and gives a measurement record with the external environment recorded.

<code>[ExternalBenchmark]()["C", *setup*, *call*]</code> compiles a self-contained C program in which *setup* is at file scope and *call* is the timed expression or block, runs it, and gives the measurement record the program printed.

## Details & Options

- <code>[ExternalBenchmark]()</code> never times across the language bridge: the external code times itself in-process and returns only finished numbers, so the `ExternalEvaluate` round trip (an overhead on the order of a millisecond, larger than many benchmark subjects) never enters a timing. The record's `"Methodology"` carries `"Bridge" -> "NotTimed"`.
- `"Python"` and `"C"` are the supported languages. Any other language gives `Failure["UnsupportedLanguage", …]` with an `ExternalBenchmark::lang` message.
- The in-process clock is `time.perf_counter_ns` for `"Python"` and `clock_gettime(CLOCK_MONOTONIC)` for `"C"`; the one that was used is recorded in `"Methodology"` as `"Clock"`.
- The measurement protocol matches <code>[AlgorithmBenchmark]()</code>: one cold timing, then untimed warmup calls, then individually timed repetitions, recorded as `"Phase" -> "WarmFirst"`.
- The record combines the external-side fields (`"ColdSeconds"`, `"Timings"` in seconds, and an `"Environment"` with the language and its runtime or toolchain identification) with the local `"Machine"`, `"MachineState"`, `"Calibration"` and `"Timestamp"` identity fields from <code>[MachineProfile]()</code>, <code>[MachineState]()</code> and <code>[AlgorithmCalibrate]()</code>.
- The `"Input"` option carries the problem size or the prepared input into the external code. For `"Python"` it is an expression evaluated once during setup and bound to `_input`. For `"C"` it is an integer expression: the macro `ALGORITHM_INPUT` holds it at compile time, so file-scope *setup* can size a static buffer with it, and the volatile `long algorithm_input` holds it at run time, so the timed *call* uses a size the optimizer cannot fold away.
- The generated C program declares `volatile long algorithm_sink`, which a *call* whose result is otherwise unused can be assigned to so that the kernel is not optimized away at `-O3`.
- Compilation runs before any clock starts, so the time spent in the compiler is part of no measurement.
- The C program is compiled with the `"Compiler"` executable (`Automatic` uses the `CC` environment variable, or `cc`) and the `"CompilerOptions"` flags, to which `-lm` is appended. When the compiler rejects `-march=native`, the program is compiled again without it; the flags that were actually used are recorded in `"Environment"` as `"CompilerOptions"`, alongside `"CompilerIdentification"` (the compiler's own version line) and `"CompilerMacro"` (the `__VERSION__` string the program was built with).
- A single C call is often faster than the resolution of `clock_gettime`, so calls are batched: the program grows a batch until one timed region exceeds `"MinimumBatchSeconds"`, then reports per-call seconds. The batch that was used is recorded in `"Methodology"` as `"BatchSize"`.
- If no compiler can be run, the result is `Failure["CompilerNotFound", …]`; if compilation fails, the result is `Failure["CompilationFailed", …]` carrying the compiler's `"StandardError"`, `"ExitCode"`, the flags used and the generated `"Source"`.
- If the external evaluation itself fails (for example, a Python exception, or a compiled program that prints no record), the result is `Failure["ExternalBenchmarkFailed", …]`.
- The following options can be given:

| Option | Default | Description |
|---|---|---|
| <code>"Repetitions"</code> | <code>20</code> | number of individually timed calls |
| <code>"Warmup"</code> | <code>2</code> | untimed warmup calls before timing begins |
| <code>"Input"</code> | <code>"None"</code> | prepared input bound to `_input`, or the C problem size (`"None"` compiles as 0) |
| <code>"Compiler"</code> | <code>Automatic</code> | C compiler executable, `Automatic` being `CC` or `cc` |
| <code>"CompilerOptions"</code> | <code>{"-O3", "-march=native"}</code> | flags passed to the C compiler |
| <code>"MinimumBatchSeconds"</code> | <code>0.01</code> | timing-floor a C batch must clear before it is sampled |

## Basic Examples

Benchmark sorting a reversed list in Python, with all timing done inside the Python process:

```wl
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

---

Benchmark a C kernel, compiled and timed by the program itself:

```wl
ExternalBenchmark["C",
  "static double buffer[ALGORITHM_INPUT];
   static double buffer_sum(long n) { double s = 0.0; long i; for (i = 0; i < n; i++) { s += buffer[i]; } return s; }",
  "algorithm_sink = (long) buffer_sum(algorithm_input)",
  "Input" -> "4096", "Repetitions" -> 5]["Timings"]
```

<!-- => {2.776*^-10, 2.784*^-10, 2.767*^-10, 2.764*^-10, 2.776*^-10} (machine-dependent) -->

## Scope

The setup code runs once before any timing and can import modules:

```wl
ExternalBenchmark["Python", "import math", "math.sqrt(2.0)",
  "Repetitions" -> 5]["Timings"]
```

<!-- => {2.92*^-7, 3.34*^-7, 2.08*^-7, 2.08*^-7, 1.66*^-7} (machine-dependent) -->

---

C setup code is at file scope, so it holds the includes and the helper functions the timed call uses:

```wl
ExternalBenchmark["C", "#include <math.h>",
  "algorithm_sink = (long) sqrt((double) algorithm_input)",
  "Input" -> "1000", "Repetitions" -> 5]["Timings"]
```

<!-- => {5.837*^-10, 5.588*^-10, 5.538*^-10, 5.567*^-10, 5.597*^-10} (machine-dependent) -->

---

The C environment records the toolchain the timings came from:

```wl
ExternalBenchmark["C", "", "algorithm_sink = algorithm_input + 1",
  "Repetitions" -> 3]["Environment"]
```

<!-- => <|"Language" -> "C", "Compiler" -> "cc", "CompilerIdentification" -> "Apple clang version 16.0.0 (clang-1600.0.26.6)", "CompilerMacro" -> "Apple LLVM 16.0.0 (clang-1600.0.26.6)", "CompilerOptions" -> {"-O3", "-march=native", "-lm"}, "ProcessorCount" -> 16, "InputSize" -> 0|> (machine-dependent) -->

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

---

For C the `"Input"` is the problem size, available to the timed call as `algorithm_input` and to file-scope setup as the macro `ALGORITHM_INPUT`:

```wl
ExternalBenchmark["C",
  "static long sum_to(long n) { long s = 0, i; for (i = 0; i < n; i++) { s += i; } return s; }",
  "algorithm_sink = sum_to(algorithm_input)",
  "Input" -> "1024", "Repetitions" -> 3]["Environment", "InputSize"]
```

<!-- => 1024 -->

### "Compiler"

Name the C compiler executable to build the benchmark with:

```wl
ExternalBenchmark["C", "", "algorithm_sink = algorithm_input + 1",
  "Compiler" -> "cc", "Repetitions" -> 3]["Environment", "Compiler"]
```

<!-- => "cc" -->

### "CompilerOptions"

Compile the kernel unoptimized, and the loop that `-O3` collapses into a closed form is really executed:

```wl
ExternalBenchmark["C",
  "static long sum_to(long n) { long s = 0, i; for (i = 0; i < n; i++) { s += i; } return s; }",
  "algorithm_sink = sum_to(algorithm_input)",
  "Input" -> "1000", "Repetitions" -> 3, "CompilerOptions" -> {"-O0"}]["Timings"]
```

<!-- => {8.683*^-7, 8.682*^-7, 8.516*^-7} (machine-dependent; the same kernel at the default -O3 gives about 4.2*^-10) -->

---

The flags that were actually used are recorded with the measurement:

```wl
ExternalBenchmark["C", "", "algorithm_sink = algorithm_input + 1",
  "Repetitions" -> 3, "CompilerOptions" -> {"-O0"}]["Environment", "CompilerOptions"]
```

<!-- => {"-O0", "-lm"} -->

### "MinimumBatchSeconds"

Lower the floor a batch of C calls must clear, and a smaller batch is used:

```wl
ExternalBenchmark["C",
  "static long sum_to(long n) { long s = 0, i; for (i = 0; i < n; i++) { s += i; } return s; }",
  "algorithm_sink = sum_to(algorithm_input)",
  "Input" -> "1000", "Repetitions" -> 3, "MinimumBatchSeconds" -> 0.001]["Methodology"]
```

<!-- => <|"Warmup" -> 2, "Batches" -> 3, "BatchSize" -> 4194304, "MinimumBatchSeconds" -> 0.001, "Timed" -> "Apply", "Clock" -> "clock_gettime(CLOCK_MONOTONIC)", "Bridge" -> "NotTimed"|> (machine-dependent) -->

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

---

The C program times itself with the monotonic clock, and the time spent compiling it is part of no measurement:

```wl
ExternalBenchmark["C", "", "algorithm_sink = algorithm_input + 1",
  "Repetitions" -> 3]["Methodology", "Clock"]
```

<!-- => "clock_gettime(CLOCK_MONOTONIC)" -->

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

---

C code that does not compile gives a failure carrying the compiler's own diagnostics:

```wl
ExternalBenchmark["C", "", "no_such_function(1)"]
```

<!-- => Failure["CompilationFailed", <|…, "ExitCode" -> 1, "StandardError" -> "…error: call to undeclared function 'no_such_function'…", "Source" -> "…"|>] -->

---

Without a C compiler on the machine, nothing is compiled and the failure names the executable that could not be run:

```wl
ExternalBenchmark["C", "", "algorithm_sink = 1", "Compiler" -> "cc-that-does-not-exist"]
```

<!-- => Failure["CompilerNotFound", <|"MessageTemplate" -> "No C compiler was found: `1` could not be run.", "MessageParameters" -> {"cc-that-does-not-exist"}, "Language" -> "C", "Compiler" -> "cc-that-does-not-exist"|>] -->

---

A C kernel the optimizer can rewrite in closed form is measured as that closed form, not as the loop it was written as; here a thousand-iteration sum takes under a nanosecond at the default `-O3`, against about `8.7*^-7` for the same source at `-O0`:

```wl
ExternalBenchmark["C",
  "static long sum_to(long n) { long s = 0, i; for (i = 0; i < n; i++) { s += i; } return s; }",
  "algorithm_sink = sum_to(algorithm_input)",
  "Input" -> "1000", "Repetitions" -> 3]["Timings"]
```

<!-- => {4.265*^-10, 4.164*^-10, 4.104*^-10} (machine-dependent) -->
