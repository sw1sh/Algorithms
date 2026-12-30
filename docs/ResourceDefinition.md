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
Links: ["[Wolfram/Algorithms on GitHub: the source, the tests and the design notes](https://github.com/sw1sh/Algorithms)", "[Design rationale](https://github.com/sw1sh/Algorithms/blob/main/docs/DESIGN.md)", "[Quantum-advantage ledger design](https://github.com/sw1sh/Algorithms/blob/main/docs/QUANTUM-ADVANTAGE.md)"]
---

## Details & Options

- Algorithms are described by records that can be computed with. A problem is the primary key; algorithms, implementations, measurements and claims refer to it, and each empirical record carries where, when and how it was obtained.
- The curated registry given by [`AlgorithmData`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmData.html) holds three problems (comparison sorting, linear systems and dense matrix products), six algorithms and fourteen implementations. The larger store given by [`AlgorithmEntityStore`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmEntityStore.html) holds facts and links harvested from eleven algorithm databases, about 6,900 named algorithms among them, and no code. [`AlgorithmSearch`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmSearch.html) searches both.
- [`ComplexityBound`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ComplexityBound.html) represents an asymptotic bound in formal symbols, [`ComplexityCompare`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ComplexityCompare.html) and [`ComplexityExponent`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ComplexityExponent.html) compute with it, and [`ComplexityConsistency`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ComplexityConsistency.html) compares a claimed bound with measured scaling.
- [`AlgorithmBenchmark`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmBenchmark.html) records the full distribution of timings, the cold-start time, the detected phase, correctness and the machine. [`ExternalBenchmark`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ExternalBenchmark.html) does the same for Python and C, which time themselves, and [`AlgorithmBenchmarkRemote`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmBenchmarkRemote.html) for remote batch jobs.
- [`MachineProfile`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/MachineProfile.html) identifies a machine, [`MachineState`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/MachineState.html) and [`MachineCeilings`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/MachineCeilings.html) record its load and measured limits, and [`AlgorithmCalibrate`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmCalibrate.html) runs a fixed reference workload. [`MeasurementStore`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/MeasurementStore.html) keeps the records under [`$AlgorithmsDataDirectory`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/$AlgorithmsDataDirectory.html); it is append-only.
- [`BehavioralFingerprint`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/BehavioralFingerprint.html) counts the operations an implementation makes over a fixed set of instances, and [`BehavioralClassify`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/BehavioralClassify.html) groups implementations by it. Equal fingerprints mean indistinguishable on those instances, not identical. [`AlgorithmEquivalence`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmEquivalence.html) names the relation it tests and gives its evidence, and [`ImplementationHash`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ImplementationHash.html) identifies code by its content.
- [`AlgorithmSelect`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmSelect.html) recommends an algorithm for a concrete input from measurements, and [`AlgorithmStudy`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmStudy.html) reads a study of matrix multiplication across seven implementations and three machines.
- [`QuantumAdvantageClaim`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumAdvantageClaim.html), [`QuantumAdvantageAssumption`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumAdvantageAssumption.html), [`QuantumCircuitProfile`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumCircuitProfile.html) and [`QuantumJobMeasurement`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumJobMeasurement.html) record claims of quantum advantage and their evidence. [`QuantumAdvantageStatus`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumAdvantageStatus.html) derives the status of a claim at a date; no record stores a verdict.
- Dimensional values are [Quantity]() objects and timing distributions are [QuantityArray]() objects in seconds; counts, exponents, fractions and tolerances are plain numbers.

## Usage

Look up problems, algorithms and implementations with [`AlgorithmData`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmData.html) and [`AlgorithmSearch`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmSearch.html), or as entities through [`AlgorithmEntityStore`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmEntityStore.html).

State complexity claims with [`ComplexityBound`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ComplexityBound.html) and test them with [`ComplexityConsistency`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ComplexityConsistency.html). Measure with [`AlgorithmBenchmark`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmBenchmark.html), [`ExternalBenchmark`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/ExternalBenchmark.html) and [`AlgorithmBenchmarkRemote`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmBenchmarkRemote.html), and read the records back with [`MeasurementStore`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/MeasurementStore.html).

Compare implementations with [`BehavioralFingerprint`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/BehavioralFingerprint.html) and [`AlgorithmEquivalence`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmEquivalence.html), and choose one with [`AlgorithmSelect`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/AlgorithmSelect.html).

Register claims of quantum advantage with [`QuantumAdvantageClaim`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumAdvantageClaim.html) and derive their current status with [`QuantumAdvantageStatus`](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms/Documentation/ref/QuantumAdvantageStatus.html).

## Basic Examples

Compare two complexity bounds; the bound of merge sort grows strictly slower than that of insertion sort:

```wl
ComplexityCompare[ComplexityBound[\[FormalN] Log[\[FormalN]]], ComplexityBound[\[FormalN]^2]]
```

<!-- => "Less" -->

---

The current machine, with its core counts, its memory and a stable identifier:

```wl
KeyTake[MachineProfile[], {"Model", "Cores", "Memory", "MachineID"}]
```

<!-- => on the authoring machine: <|"Model" -> "Apple M3 Max", "Cores" -> <|"Performance" -> <|"PhysicalCores" -> 12, "LogicalCores" -> 12|>, "Efficiency" -> <|"PhysicalCores" -> 4, "LogicalCores" -> 4|>|>, "Memory" -> Quantity[51539607552, "Bytes"], "MachineID" -> "WAR-M-d432d060eaab72e5"|> -->

---

Benchmark a computation; the record holds every timing along with the phase detected and the cold-start time:

```wl
KeyTake[AlgorithmBenchmark[Sort, RandomReal[1, 10^5], MaxIterations -> 10], {"Status", "Phase", "ColdTime"}]
```

<!-- => <|"Status" -> "OK", "Phase" -> "SteadyState", "ColdTime" -> Quantity[0.002418, "Seconds"]|> (timings and the detected phase vary) -->

---

A function that returns `Range[Length[list]]` without comparing anything passes for a sort on permutations; its fingerprint shows no comparisons at all:

```wl
fingerprint = BehavioralFingerprint[Function[{list, compare}, Range[Length[list]]]];
Total[fingerprint["Counts"], Infinity]
```

<!-- => 0 -->

On lists with repeated elements its output is wrong, and the fingerprint records that too:

```wl
fingerprint["Valid"]
```

<!-- => False -->

## Author Notes

This paclet was developed with the assistance of an AI model, Claude (Anthropic), supervised by Nikolay Murzin. The model drafted the kernel components, the tests and the documentation against the design documents in the source repository: [DESIGN.md](https://github.com/sw1sh/Algorithms/blob/main/docs/DESIGN.md), [QUANTUM-ADVANTAGE.md](https://github.com/sw1sh/Algorithms/blob/main/docs/QUANTUM-ADVANTAGE.md), [PRIOR-ART.md](https://github.com/sw1sh/Algorithms/blob/main/docs/PRIOR-ART.md) and [REVIEW.md](https://github.com/sw1sh/Algorithms/blob/main/docs/REVIEW.md). They record the design rationale, the prior-art survey and the review of the prototype. The examples on the reference pages are evaluated each time the documentation is built, except those marked as needing a remote account.
