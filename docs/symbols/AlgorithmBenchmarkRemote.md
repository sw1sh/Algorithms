---
Template: Symbol
Name: AlgorithmBenchmarkRemote
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/AlgorithmBenchmarkRemote
Keywords: [remote benchmarking, batch computation, distributed measurement, cloud workers, paclet install]
SeeAlso: [ExternalBenchmark, AlgorithmBenchmark, AlgorithmCalibrate, MeasurementStore]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[AlgorithmBenchmarkRemote]()[*f*, *input*, *env*]</code> submits a benchmark of *f*[*input*] as a batch job to the remote batch submission environment *env* and gives the batch job object.

<code>[AlgorithmBenchmarkRemote]()[*f*, {$in_1$, $in_2$, …}, *env*, "Map" -> True]</code> submits one benchmark job per input.

The option `"PacletInstall"` selects the harness the worker measures with: `True` installs the published Wolfram/Algorithms paclet resource on the worker and measures with <code>[AlgorithmBenchmark]()</code>, `False` submits a self-contained expression that needs no installation, and the default `Automatic` uses the paclet harness when the published resource is reachable.

## Details & Options

- *env* is a `RemoteBatchSubmissionEnvironment` object; the `"AWSBatch"` and `"AzureBatch"` providers are built into the Wolfram Language, and the WolframInstitute/PrimeIntellect paclet registers a `"PrimeIntellect"` provider once it is installed and connected.
- The result is the job object returned by `RemoteBatchSubmit`; once the job has finished, `job["EvaluationResult"]` gives the remote measurement record.
- Every record says which harness produced it, in the field `"Harness"`: `"PacletInstall"` or `"SelfContained"`.
- With `"PacletInstall" -> True` the submitted expression evaluates `PacletInstall[ResourceObject["https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms"]]` and `` Needs["Wolfram`Algorithms`"] `` before measuring, then calls <code>[AlgorithmBenchmark]()</code> on the worker. The record is a first-class measurement: it carries the worker's own <code>[MachineProfile]()</code>, <code>[MachineState]()</code>, <code>[MachineCeilings]()</code> and <code>[AlgorithmCalibrate]()</code> records in the fields `"MachineProfile"`, `"MachineState"`, `"MachineCeilings"` and `"CalibrationRecord"`, along with the installed paclet's name and version in `"Paclet"`.
- With `"PacletInstall" -> False` the submitted expression is self-contained: the remote worker needs no Wolfram/Algorithms installation, and the job captures a reduced environment record (kernel version, system ID, processor count, CPU info) inline. The worker is then not hardware-profiled, so the record's `"Machine"` field is the placeholder `"WAR-M-remote-unprofiled"`.
- With the default `"PacletInstall" -> Automatic`, the published resource is probed once per session; the paclet harness is used when it answers, and the self-contained harness when it does not.
- The remote measurement record follows the same schema as <code>[AlgorithmBenchmark]()</code> records, with `"SchemaVersion"`, `"Status"`, `"ColdTime"`, `"Timings"`, `"Phase"`, `"Methodology"`, `"Environment"`, `"QualityLevel"` and `"Timestamp"` fields.
- The worker writes the record in the current schema form, `"SchemaVersion" -> 2`, under either harness: `"ColdTime"` is a <code>[Quantity]()</code> in seconds and `"Timings"` a <code>[QuantityArray]()</code> in seconds, while `"Repetitions"`, `"Warmup"`, `"Batches"` and `"BatchSize"` are counts and stay plain numbers.
- `"Repetitions"` is the number of timed samples in either harness: it is the length of the timing table in the self-contained harness, and the `MaxIterations` of <code>[AlgorithmBenchmark]()</code> in the paclet harness.
- With `"Map" -> True`, the sweep is submitted as separate single jobs rather than as one array job: the PrimeIntellect provider declares `ArrayJobs -> False`, so sweeps are chunked into single-job submissions instead of going through `RemoteBatchMapSubmit`.
- An *env* that is not a `RemoteBatchSubmissionEnvironment`, or a `"PacletInstall"` setting other than `True`, `False` or `Automatic`, leaves the expression unevaluated.
- The following options can be given:

| Option | Default | Description |
|---|---|---|
| <code>"Map"</code> | <code>False</code> | whether to submit one job per element of a list of inputs |
| <code>TimeConstraint</code> | <code>Quantity[20, "Minutes"]</code> | time limit for each remote job |
| <code>"Repetitions"</code> | <code>20</code> | number of individually timed evaluations on the worker |
| <code>"Warmup"</code> | <code>2</code> | untimed warmup evaluations before timing begins |
| <code>"PacletInstall"</code> | <code>Automatic</code> | whether the worker installs the published paclet and uses the full harness |

## Basic Examples

Connect to a remote batch submission environment, here the provider registered by the WolframInstitute/PrimeIntellect paclet:

```wl
#| eval: false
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

<!-- => <|"SchemaVersion" -> 2, "Status" -> "OK", "ColdTime" -> Quantity[…, "Seconds"], "Timings" -> QuantityArray[{…}, "Seconds"], "Phase" -> "WarmFirst", "Methodology" -> <|"Warmup" -> 2, "Batches" -> 20, "BatchSize" -> 1, "Timed" -> "Apply", "Clock" -> "AbsoluteTiming"|>, "Machine" -> "WAR-M-remote-unprofiled", "Environment" -> <|"KernelVersion" -> …, "SystemID" -> …, "ProcessorCount" -> …, "CPUInfo" -> …|>, "Harness" -> "SelfContained", "QualityLevel" -> 1, "Timestamp" -> DateObject[…]|> -->

---

The record says which harness measured it:

```wl
#| eval: false
job["EvaluationResult"]["Harness"]
```

<!-- => "SelfContained" (with "PacletInstall" -> False; "PacletInstall" with the paclet harness) -->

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

### "PacletInstall"

Have the worker install the published paclet and measure with the full harness, so the record carries the worker's own machine profile, state, ceilings and calibration:

```wl
#| eval: false
AlgorithmBenchmarkRemote[Sort, RandomReal[1, 10^6], env, "PacletInstall" -> True]
```

<!-- => RemoteBatchJobObject[…]; the record carries "Harness" -> "PacletInstall", "MachineProfile", "MachineState", "MachineCeilings", "CalibrationRecord" and "Paclet" -->

---

Keep the submission self-contained, for a worker that must not install anything:

```wl
#| eval: false
AlgorithmBenchmarkRemote[Sort, RandomReal[1, 10^6], env, "PacletInstall" -> False]
```

<!-- => RemoteBatchJobObject[…]; the record carries "Harness" -> "SelfContained" and "Machine" -> "WAR-M-remote-unprofiled" -->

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

<!-- => <|"SchemaVersion" -> 2, "Status" -> "OK", "ColdTime" -> Quantity[0.022063, "Seconds"], …, "Machine" -> "WAR-M-d432d060eaab72e5", …|> (probed locally: local records carry the MachineProfile identity, remote records the placeholder "WAR-M-remote-unprofiled") -->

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

---

A `"PacletInstall"` setting other than `True`, `False` or `Automatic` leaves the expression unevaluated:

```wl
#| eval: false
AlgorithmBenchmarkRemote[Sort, Range[100], env, "PacletInstall" -> "Yes"]
```

<!-- => the input, unevaluated -->

---

The paclet harness needs the worker to reach the published resource; on a worker without network access to it, `"PacletInstall" -> False` is the harness that still measures:

```wl
#| eval: false
AlgorithmBenchmarkRemote[Sort, Range[100], env, "PacletInstall" -> True]
```

<!-- => RemoteBatchJobObject[…]; the job's result is the PacletInstall failure when the resource cannot be reached from the worker -->
