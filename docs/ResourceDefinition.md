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
- The curated registry given by [AlgorithmData]() holds three problems (comparison sorting, linear systems and dense matrix products), six algorithms and twelve implementations. The larger store given by [AlgorithmEntityStore]() holds facts and links harvested from eleven algorithm databases, about 6,900 named algorithms among them, and no code. [AlgorithmSearch]() searches both.
- [ComplexityBound]() represents an asymptotic bound in formal symbols, [ComplexityCompare]() and [ComplexityExponent]() compute with it, and [ComplexityConsistency]() compares a claimed bound with measured scaling.
- [AlgorithmBenchmark]() records the full distribution of timings, the cold-start time, the detected phase, correctness and the machine. [ExternalBenchmark]() does the same for Python and C, which time themselves, and [AlgorithmBenchmarkRemote]() for remote batch jobs.
- [MachineProfile]() identifies a machine, [MachineState]() and [MachineCeilings]() record its load and measured limits, and [AlgorithmCalibrate]() runs a fixed reference workload. [MeasurementStore]() keeps the records under [$AlgorithmsDataDirectory](); it is append-only.
- [BehavioralFingerprint]() counts the operations an implementation makes over a fixed set of instances, and [BehavioralClassify]() groups implementations by it. Equal fingerprints mean indistinguishable on those instances, not identical. [AlgorithmEquivalence]() names the relation it tests and gives its evidence, and [ImplementationHash]() identifies code by its content.
- [AlgorithmSelect]() recommends an algorithm for a concrete input from measurements, and [AlgorithmStudy]() reads a study of matrix multiplication across seven implementations and three machines.
- [QuantumAdvantageClaim](), [QuantumAdvantageAssumption](), [QuantumCircuitProfile]() and [QuantumJobMeasurement]() record claims of quantum advantage and their evidence. [QuantumAdvantageStatus]() derives the status of a claim at a date; no record stores a verdict.
- Dimensional values are [Quantity]() objects and timing distributions are [QuantityArray]() objects in seconds; counts, exponents, fractions and tolerances are plain numbers.

## Usage

Look up problems, algorithms and implementations with [AlgorithmData]() and [AlgorithmSearch](), or as entities through [AlgorithmEntityStore]().

State complexity claims with [ComplexityBound]() and test them with [ComplexityConsistency](). Measure with [AlgorithmBenchmark](), [ExternalBenchmark]() and [AlgorithmBenchmarkRemote](), and read the records back with [MeasurementStore]().

Compare implementations with [BehavioralFingerprint]() and [AlgorithmEquivalence](), and choose one with [AlgorithmSelect]().

Register claims of quantum advantage with [QuantumAdvantageClaim]() and derive their current status with [QuantumAdvantageStatus]().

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
