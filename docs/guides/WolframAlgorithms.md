---
Template: Guide
Name: WolframAlgorithms
Title: Wolfram Algorithm Repository
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/guide/WolframAlgorithms
Description: A computable repository of algorithms: problems, implementations, fingerprints, measurements, and a quantum-advantage ledger
Keywords: [algorithms, benchmarking, complexity, performance, hardware profiling, algorithm selection, quantum advantage]
RelatedTutorials: [TheAggregatedPriorArt, BenchmarkingAnAlgorithm, ProfilingAcrossMachines, BehavioralFingerprints, TheQuantumAdvantageLedger]
Links: ["[Wolfram/Algorithms on GitHub](https://github.com/sw1sh/Algorithms)", "[Design rationale](https://github.com/sw1sh/Algorithms/blob/main/docs/DESIGN.md)"]
---

## Abstract

An algorithm solves a computational problem at a cost, and both the problem and the cost can be stated precisely. The Wolfram Algorithm Repository keeps problems, algorithms and implementations as records that can be computed with, together with symbolic complexity bounds, operation-count fingerprints, timing distributions and the machines they were measured on. Recommendations and comparisons are computed from the stored measurements. Claims of quantum advantage are recorded with their evidence, and their status is derived for a given date.

## Functions

### Complexity

- `ComplexityBound` an inert, comparable asymptotic bound in formal symbols
- `ComplexityBoundQ` validate a complexity bound
- `ComplexityCompare` asymptotic comparison of two bounds
- `ComplexityExponent` polynomial growth exponent of a bound
- `ComplexityConsistency` check measured scaling against a claimed bound on a generator ladder

### Machines

- `MachineProfile` structured hardware descriptor with a stable machine identity
- `MachineState` volatile machine state recorded alongside each measurement
- `MachineCeilings` measured performance ceilings of the current machine

### Measurements

- `AlgorithmBenchmark` measure a computation with full timing distributions and correctness
- `AlgorithmCalibrate` the fixed reference workload that makes machines comparable
- `MeasurementStore` the append-only store of measurement records

### Fingerprints

- `BehavioralFingerprint` operation-count fingerprint of an implementation over the instance battery
- `BehavioralClassify` group implementations into behavioral classes

### Registry

- `AlgorithmData` registry records for problems, algorithms and implementations
- `AlgorithmSearch` search the aggregated store and registry by query or property criteria
- `AlgorithmEquivalence` named equivalence relations with typed evidence
- `ImplementationHash` content-derived implementation identity
- `AlgorithmStudy` committed study of one problem across implementations and machines
- `AlgorithmEntityStore` the prior-art entity store aggregated from the harvested algorithm databases

### Selection

- `AlgorithmSelect` measured algorithm recommendation for a concrete instance

### Remote

- `AlgorithmBenchmarkRemote` benchmark on remote batch infrastructure
- `ExternalBenchmark` benchmark external-language implementations with in-process self-timing

### Quantum Advantage

- `QuantumAdvantageClaim` register an advantage claim or relation edge with tiered admission
- `QuantumAdvantageStatus` the derived, dated status of a claim
- `QuantumAdvantageAssumption` hardness assumptions as first-class versioned objects
- `QuantumCircuitProfile` structural statics of a quantum circuit for claim screening
- `QuantumJobMeasurement` quantum-side cost fields from a hardware job

### Parameters

- `$WolframAlgorithmsComponents` the component areas shared by the kernel, test and documentation trees
- `$AlgorithmsDataDirectory` the directory holding the local stores

## Tech Notes

- [The Aggregated Prior Art](paclet:Wolfram/Algorithms/tutorial/TheAggregatedPriorArt)
- [Benchmarking an Algorithm](paclet:Wolfram/Algorithms/tutorial/BenchmarkingAnAlgorithm)
- [Profiling Across Machines](paclet:Wolfram/Algorithms/tutorial/ProfilingAcrossMachines)
- [Behavioral Fingerprints](paclet:Wolfram/Algorithms/tutorial/BehavioralFingerprints)
- [The Quantum Advantage Ledger](paclet:Wolfram/Algorithms/tutorial/TheQuantumAdvantageLedger)
