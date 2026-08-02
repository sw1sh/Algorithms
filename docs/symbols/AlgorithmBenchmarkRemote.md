---
Template: Symbol
Name: AlgorithmBenchmarkRemote
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/AlgorithmBenchmarkRemote
Keywords: [remote benchmarking, batch computation, distributed measurement, cloud workers]
SeeAlso: [ExternalBenchmark, AlgorithmBenchmark, AlgorithmCalibrate, MeasurementStore]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[AlgorithmBenchmarkRemote]()[*f*, *input*, *env*]</code> submits a self-contained benchmark of *f*[*input*] as a batch job to the remote batch submission environment *env* and gives the batch job object.

<code>[AlgorithmBenchmarkRemote]()[*f*, {$in_1$, $in_2$, …}, *env*, "Map" -> True]</code> submits one benchmark job per input.

## Details & Options

- *env* is a `RemoteBatchSubmissionEnvironment` object; the `"AWSBatch"` and `"AzureBatch"` providers are built into the Wolfram Language, and the WolframInstitute/PrimeIntellect paclet registers a `"PrimeIntellect"` provider once it is installed and connected.
- The result is the job object returned by `RemoteBatchSubmit`; once the job has finished, `job["EvaluationResult"]` gives the remote measurement record.
- The submitted expression is self-contained: the remote worker needs no Wolfram/Algorithms installation, and the job captures a reduced environment record (kernel version, system ID, processor count, CPU info) inline.
- The remote measurement record follows the same schema as <code>[AlgorithmBenchmark]()</code> records, with `"Status"`, `"ColdSeconds"`, `"Timings"`, `"Phase"`, `"Methodology"`, `"Environment"`, `"QualityLevel"` and `"Timestamp"` fields.
- Remote workers are not hardware-profiled by <code>[MachineProfile]()</code>, so the record's `"Machine"` field is the placeholder `"WAR-M-remote-unprofiled"`.
- With `"Map" -> True`, the sweep is submitted as separate single jobs rather than as one array job: the PrimeIntellect provider declares `ArrayJobs -> False`, so sweeps are chunked into single-job submissions instead of going through `RemoteBatchMapSubmit`.
- An *env* that is not a `RemoteBatchSubmissionEnvironment` leaves the expression unevaluated.
- The following options can be given:

| Option | Default | Description |
|---|---|---|
| <code>"Map"</code> | <code>False</code> | whether to submit one job per element of a list of inputs |
| <code>TimeConstraint</code> | <code>Quantity[20, "Minutes"]</code> | time limit for each remote job |
| <code>"Repetitions"</code> | <code>20</code> | number of individually timed evaluations on the worker |
| <code>"Warmup"</code> | <code>2</code> | untimed warmup evaluations before timing begins |

## Basic Examples

Connect to a remote batch submission environment, here the provider registered by the WolframInstitute/PrimeIntellect paclet:

```wl
#| eval: false
Needs["Wolfram`Algorithms`"]
env = RemoteBatchSubmissionEnvironment["PrimeIntellect", <||>]
```

<!-- => RemoteBatchSubmissionEnvironment["PrimeIntellect", …]; requires the WolframInstitute/PrimeIntellect paclet, installed and connected -->

---

Submit a benchmark of sorting a million reals as a batch job:

```wl
#| eval: false
job = AlgorithmBenchmarkRemote[Sort, RandomReal[1, 10^6], env]
```

<!-- => RemoteBatchJobObject[…] -->

---

Once the job has finished, its evaluation result is the remote measurement record:

```wl
#| eval: false
job["EvaluationResult"]
```

<!-- => <|"SchemaVersion" -> 1, "Status" -> "OK", "ColdSeconds" -> …, "Timings" -> {…}, "Phase" -> "WarmFirst", "Methodology" -> <|"Warmup" -> 2, "Batches" -> 20, "BatchSize" -> 1, "Timed" -> "Apply", "Clock" -> "AbsoluteTiming"|>, "Machine" -> "WAR-M-remote-unprofiled", "Environment" -> <|"KernelVersion" -> …, "SystemID" -> …, "ProcessorCount" -> …, "CPUInfo" -> …|>, "QualityLevel" -> 1, "Timestamp" -> DateObject[…]|> -->

## Options

### "Map"

A list of inputs with `"Map" -> True` submits one job per input:

```wl
#| eval: false
jobs = AlgorithmBenchmarkRemote[Sort,
  {RandomReal[1, 10^4], RandomReal[1, 10^5], RandomReal[1, 10^6]},
  env, "Map" -> True]
```

<!-- => {RemoteBatchJobObject[…], RemoteBatchJobObject[…], RemoteBatchJobObject[…]} -->

### "Repetitions"

Take more timed evaluations on the worker:

```wl
#| eval: false
AlgorithmBenchmarkRemote[Sort, RandomReal[1, 10^6], env, "Repetitions" -> 50]
```

<!-- => RemoteBatchJobObject[…]; the record's "Timings" has 50 entries -->

### "Warmup"

Run more untimed warmup evaluations before timing begins:

```wl
#| eval: false
AlgorithmBenchmarkRemote[Sort, RandomReal[1, 10^6], env, "Warmup" -> 5]
```

<!-- => RemoteBatchJobObject[…]; the record's "Methodology" carries "Warmup" -> 5 -->

### TimeConstraint

Allow a long-running benchmark more time on the worker:

```wl
#| eval: false
AlgorithmBenchmarkRemote[Sort, RandomReal[1, 10^7], env,
  TimeConstraint -> Quantity[2, "Hours"]]
```

<!-- => RemoteBatchJobObject[…] -->

## Properties and Relations

The local counterpart <code>[AlgorithmBenchmark]()</code> gives the measurement record directly rather than through a job object, and stamps it with the profiled machine identity:

```wl
#| eval: false
AlgorithmBenchmark[Sort, RandomReal[1, 10^6], MaxIterations -> 5]
```

<!-- => <|"SchemaVersion" -> 1, "Status" -> "OK", …, "Machine" -> "WAR-M-d432d060eaab72e5", …|> (probed locally: local records carry the MachineProfile identity, remote records the placeholder "WAR-M-remote-unprofiled") -->

## Possible Issues

An environment argument that is not a `RemoteBatchSubmissionEnvironment` leaves the expression unevaluated:

```wl
#| eval: false
AlgorithmBenchmarkRemote[Sort, Range[100], "cloud"]
```

<!-- => the input, unevaluated -->

---

Until the WolframInstitute/PrimeIntellect paclet is installed, its provider name is not recognized:

```wl
#| eval: false
RemoteBatchSubmissionEnvironment["PrimeIntellect", <||>]
```

<!-- => fails with RemoteBatchSubmissionEnvironment::unknownprovider -->
