# Wolfram Algorithm Repository

A computable repository of algorithms for the Wolfram Language: problems as
primary keys, implementations as content-addressed artifacts, behavioral
fingerprints as the identity mechanism, full-distribution measurements with
machine profiles and calibration, and a quantum-advantage ledger in which
"advantage" is a dated, derived quantity, never a stored fact.

Published resource (installable, with full documentation):

**https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms**

```wl
PacletInstall[ResourceObject["https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms"]]
Needs["Wolfram`Algorithms`"]
```

## What is in the box

| Component | Symbols |
| --- | --- |
| Complexity | `ComplexityBound`, `ComplexityBoundQ`, `ComplexityCompare`, `ComplexityExponent`, `ComplexityConsistency` |
| Machines | `MachineProfile`, `MachineState`, `MachineCeilings` |
| Measurements | `AlgorithmBenchmark`, `AlgorithmCalibrate`, `MeasurementStore` |
| Fingerprints | `BehavioralFingerprint`, `BehavioralClassify` |
| Registry | `AlgorithmData`, `AlgorithmSearch`, `AlgorithmEntityStore`, `AlgorithmEquivalence`, `ImplementationHash` |
| Selection | `AlgorithmSelect` |
| Remote | `AlgorithmBenchmarkRemote`, `ExternalBenchmark` |
| Quantum Advantage | `QuantumAdvantageClaim`, `QuantumAdvantageStatus`, `QuantumAdvantageAssumption`, `QuantumCircuitProfile`, `QuantumJobMeasurement` |

## Layout

- `Algorithms/` — the paclet (StructuredPackageFormat; one component directory
  per area, taxonomy derived from the tree and pinned by tests)
- `docs/` — all documentation as literate markdown, the source of truth:
  `guides/`, `symbols/`, `Tutorials/`, `ResourceDefinition.md`, plus the design
  briefs [DESIGN.md](docs/DESIGN.md), [PRIOR-ART.md](docs/PRIOR-ART.md),
  [QUANTUM-ADVANTAGE.md](docs/QUANTUM-ADVANTAGE.md), [REVIEW.md](docs/REVIEW.md)
  and the authoring rulebook [dev/doc-guidelines.md](docs/dev/doc-guidelines.md)
- `scripts/` — `run_tests.wls`, `build_docs.wls` (MarkdownToNotebook), `publish.wls`
- `.agent-skills/`, [AGENTS.md](AGENTS.md) — conventions and pipelines for
  AI-agent contributors

## Develop

```bash
wolframscript -f scripts/run_tests.wls     # test suite
wolframscript -f scripts/build_docs.wls    # rebuild documentation notebooks
wolframscript -f scripts/publish.wls       # publish to the Wolfram Cloud
```

MIT licensed.
