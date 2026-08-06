---
Template: Paclet
ResourceType: Paclet
Name: Wolfram/Algorithms
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
Description: A computable repository of algorithms: problems, implementations, fingerprints, measurements, and a quantum-advantage ledger
ContributedBy: Nikolay Murzin
Keywords: [algorithms, benchmarking, complexity, performance, hardware profiling, quantum advantage, algorithm selection]
MainGuide: Documentation/English/Guides/WolframAlgorithms.nb
License: MIT
WolframVersion: 14.3+
Categories: [Symbolic & Numeric Computation, System Operation & Setup]
Disclosures: [LocalFiles, PacletDependencies, ExternalServices]
SourceControlURL: https://github.com/sw1sh/Algorithms
Links: ["[Design rationale](https://github.com/sw1sh/Algorithms/blob/main/docs/DESIGN.md)", "[Quantum-advantage ledger design](https://github.com/sw1sh/Algorithms/blob/main/docs/QUANTUM-ADVANTAGE.md)"]
---

## Details & Options

- The Wolfram Algorithm Repository makes algorithms computable objects rather than prose: problems are the primary keys, implementations are content-addressed artifacts, and every empirical fact (a timing distribution, a hardware profile, an operation-count fingerprint, a quantum-advantage verdict) is a typed, versioned, append-only record with its provenance attached.
- Complexity: [`ComplexityBound`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ComplexityBound.html) is an inert, comparable asymptotic bound over formal symbols; [`ComplexityCompare`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ComplexityCompare.html) and [`ComplexityExponent`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ComplexityExponent.html) compare and summarize bounds, and [`ComplexityConsistency`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ComplexityConsistency.html) checks measured scaling against a claimed bound on a generator ladder.
- Machines: [`MachineProfile`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/MachineProfile.html) gives a structured hardware descriptor with a stable machine identity, [`MachineState`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/MachineState.html) records the volatile state alongside each measurement, and [`MachineCeilings`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/MachineCeilings.html) measures the machine's performance ceilings.
- Measurements: [`AlgorithmBenchmark`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmBenchmark.html) records full timing distributions, never a mean, with cold-start time, detected steady state, correctness, machine identity and calibration; [`AlgorithmCalibrate`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmCalibrate.html) runs the fixed reference workload that makes machines comparable, and [`MeasurementStore`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/MeasurementStore.html) is the append-only store.
- Units are carried by the values, not by the field names: a dimensional value is a `Quantity` and a timing distribution is one `QuantityArray` in seconds, while counts, exponents, fractions and relative tolerances stay plain numbers. Records are stored at schema version 2; a record written under the earlier schema is normalized to it when read, and nothing on disk is rewritten.
- Fingerprints: [`BehavioralFingerprint`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/BehavioralFingerprint.html) counts intercepted operations over a versioned instance battery and [`BehavioralClassify`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/BehavioralClassify.html) groups implementations into behavioral classes; equal fingerprints mean indistinguishable at the battery, never identity.
- Registry: [`AlgorithmData`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmData.html) and [`AlgorithmSearch`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmSearch.html) query the curated registry and the aggregated entity store of problems, algorithms and implementations; [`AlgorithmEquivalence`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmEquivalence.html) gives named equivalence relations with typed evidence, and [`ImplementationHash`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ImplementationHash.html) derives content-addressed implementation ids.
- Selection and remote measurement: [`AlgorithmSelect`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmSelect.html) derives a measured recommendation for a concrete instance at query time; [`AlgorithmBenchmarkRemote`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmBenchmarkRemote.html) benchmarks on remote batch infrastructure, and [`ExternalBenchmark`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ExternalBenchmark.html) benchmarks external-language implementations with in-process self-timing.
- Quantum advantage: [`QuantumAdvantageClaim`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumAdvantageClaim.html), [`QuantumAdvantageStatus`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumAdvantageStatus.html), [`QuantumAdvantageAssumption`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumAdvantageAssumption.html), [`QuantumCircuitProfile`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumCircuitProfile.html) and [`QuantumJobMeasurement`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumJobMeasurement.html) maintain a ledger in which claims admit at graded evidence tiers, refutations are first-class records, and advantage is always a dated, derived quantity over the current classical frontier.
- Measurements, calibrations and ceilings are stored locally under [`$AlgorithmsDataDirectory`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/$AlgorithmsDataDirectory.html); the component areas shared by the kernel, test and documentation trees are listed by [`$WolframAlgorithmsComponents`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/$WolframAlgorithmsComponents.html).

## Usage

The paclet provides [`ComplexityBound`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ComplexityBound.html), [`ComplexityBoundQ`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ComplexityBoundQ.html), [`ComplexityCompare`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ComplexityCompare.html), [`ComplexityExponent`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ComplexityExponent.html) and [`ComplexityConsistency`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ComplexityConsistency.html) for symbolic, comparable complexity claims.

Hardware and measurement records come from [`MachineProfile`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/MachineProfile.html), [`MachineState`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/MachineState.html), [`MachineCeilings`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/MachineCeilings.html), [`AlgorithmBenchmark`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmBenchmark.html), [`AlgorithmCalibrate`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmCalibrate.html) and [`MeasurementStore`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/MeasurementStore.html).

Implementation identity and the registry are handled by [`BehavioralFingerprint`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/BehavioralFingerprint.html), [`BehavioralClassify`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/BehavioralClassify.html), [`AlgorithmData`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmData.html), [`AlgorithmSearch`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmSearch.html), [`AlgorithmEquivalence`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmEquivalence.html) and [`ImplementationHash`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ImplementationHash.html).

Measured recommendations and remote benchmarking use [`AlgorithmSelect`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmSelect.html), [`AlgorithmBenchmarkRemote`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmBenchmarkRemote.html) and [`ExternalBenchmark`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ExternalBenchmark.html).

The quantum-advantage ledger consists of [`QuantumAdvantageClaim`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumAdvantageClaim.html), [`QuantumAdvantageStatus`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumAdvantageStatus.html), [`QuantumAdvantageAssumption`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumAdvantageAssumption.html), [`QuantumCircuitProfile`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumCircuitProfile.html) and [`QuantumJobMeasurement`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumJobMeasurement.html), with parameters [`$WolframAlgorithmsComponents`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/$WolframAlgorithmsComponents.html) and [`$AlgorithmsDataDirectory`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/$AlgorithmsDataDirectory.html).

## Basic Examples

Complexity claims are symbolic and comparable; merge sort's bound grows strictly slower than insertion sort's:

```wl
ComplexityCompare[ComplexityBound[\[FormalN] Log[\[FormalN]]], ComplexityBound[\[FormalN]^2]]
```

<!-- => "Less" -->

---

Every measurement is keyed to a structured hardware descriptor with a stable machine identity; core counts are plain and the installed memory is a quantity in bytes:

```wl
KeyTake[MachineProfile[], {"Model", "Cores", "Memory", "MachineID"}]
```

<!-- => on the authoring machine: <|"Model" -> "Apple M3 Max", "Cores" -> <|"Performance" -> <|"PhysicalCores" -> 12, "LogicalCores" -> 12|>, "Efficiency" -> <|"PhysicalCores" -> 4, "LogicalCores" -> 4|>|>, "Memory" -> Quantity[51539607552, "Bytes"], "MachineID" -> "WAR-M-d432d060eaab72e5"|> -->

---

Benchmark a computation; the record keeps the complete timing distribution, the detected phase and the cold-start time, which is a quantity in seconds:

```wl
record = AlgorithmBenchmark[Sort, RandomReal[1, 10^5], MaxIterations -> 10];
KeyTake[record, {"Status", "Phase", "ColdTime"}]
```

<!-- => <|"Status" -> "OK", "Phase" -> "SteadyState", "ColdTime" -> Quantity[0.002418, "Seconds"]|> (timings and the detected phase are machine-dependent) -->

---

A lookup-table cheat that returns `Range[Length[list]]` without ever calling the comparator is exposed by its fingerprint, with zero intercepted comparisons over the whole battery:

```wl
fp = BehavioralFingerprint[Function[{list, compare}, Range[Length[list]]]];
Total[fp["Counts"], Infinity]
```

<!-- => 0 -->

---

The same fingerprint records an invalid output on the duplicate-heavy family:

```wl
fp["Valid"]
```

<!-- => False -->

## Author Notes

This paclet was developed with the assistance of an AI model: Claude (Anthropic), supervised by Nikolay Murzin. The model drafted the kernel components, tests and documentation against the design documents in the source repository ([DESIGN.md](https://github.com/sw1sh/Algorithms/blob/main/docs/DESIGN.md), [QUANTUM-ADVANTAGE.md](https://github.com/sw1sh/Algorithms/blob/main/docs/QUANTUM-ADVANTAGE.md), [PRIOR-ART.md](https://github.com/sw1sh/Algorithms/blob/main/docs/PRIOR-ART.md) and [REVIEW.md](https://github.com/sw1sh/Algorithms/blob/main/REVIEW.md)), which record the design rationale, the prior-art survey and the prototype review the implementation was validated against. All code paths are exercised by the shipped test suite and the examples were evaluated live; the human author reviewed and edited the result.
