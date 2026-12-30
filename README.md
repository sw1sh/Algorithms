# Wolfram Algorithm Repository

A computable repository of algorithms for the Wolfram Language. Problems are the
primary keys. Implementations are identified by their content and compared by
behavioral fingerprints. Measurements keep full timing distributions together with
the machine and calibration that produced them. A quantum-advantage ledger derives
"advantage" from its records at a date and never stores it as a fact.

- **[Documentation](https://www.wolframcloud.com/obj/wolframinstitute/Algorithms)**:
  the guide, tutorials and reference pages, with a feedback form on every page
- **[Paclet resource](https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms)**:
  install from it in a fresh kernel

```wl
PacletInstall[ResourceObject["https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/Wolfram/Algorithms"]]
Needs["Wolfram`Algorithms`"]
```

## What it does

Look up a problem with its executable verifier, or search about 6,900 named
algorithms harvested from eleven databases:

```wl
AlgorithmData["WAR-P-000001"]
AlgorithmSearch["quicksort"]
```

Compare a claimed bound with measured scaling:

```wl
ComplexityConsistency[Sort, RandomReal[1, #] &, {2000, 8000, 32000}, ComplexityBound[\[FormalN] Log[\[FormalN]]]]
```

Tell two implementations apart by the comparisons they make:

```wl
AlgorithmEquivalence["WAR-I-merge", "WAR-I-lookupcheat", "Extensional"]
```

| Component | Symbols |
| --- | --- |
| Complexity | `ComplexityBound`, `ComplexityBoundQ`, `ComplexityCompare`, `ComplexityExponent`, `ComplexityConsistency` |
| Machines | `MachineProfile`, `MachineState`, `MachineCeilings` |
| Measurements | `AlgorithmBenchmark`, `AlgorithmCalibrate`, `MeasurementStore` |
| Fingerprints | `BehavioralFingerprint`, `BehavioralClassify` |
| Registry | `AlgorithmData`, `AlgorithmSearch`, `AlgorithmEntityStore`, `AlgorithmStudy`, `AlgorithmEquivalence`, `ImplementationHash` |
| Selection | `AlgorithmSelect` |
| Remote | `AlgorithmBenchmarkRemote`, `ExternalBenchmark` |
| Quantum Advantage | `QuantumAdvantageClaim`, `QuantumAdvantageStatus`, `QuantumAdvantageAssumption`, `QuantumCircuitProfile`, `QuantumJobMeasurement` |

The curated registry is small: three problems (comparison sorting, linear systems
and dense matrix products) with six algorithms and fourteen implementations. The
harvested entity store holds facts and links, and no code.

## Layout

- `Algorithms/`: the paclet, with one kernel directory per component
- `docs/`: the documentation in markdown, which is its source: `guides/`,
  `symbols/`, `Tutorials/` and `ResourceDefinition.md`, the design briefs
  [DESIGN.md](docs/DESIGN.md), [PRIOR-ART.md](docs/PRIOR-ART.md),
  [QUANTUM-ADVANTAGE.md](docs/QUANTUM-ADVANTAGE.md) and [REVIEW.md](docs/REVIEW.md),
  and the authoring rules in [dev/](docs/dev/doc-guidelines.md)
- `scripts/`: tests, documentation, releases, and the generators of the two data assets
- `studies/out/`: the snapshots each machine wrote for the matrix-product study
- `data-sources/`: the harvested databases the entity store is built from
- [AGENTS.md](AGENTS.md) and `.agent-skills/`: conventions for contributors, human or not

## Develop

```bash
wolframscript -f scripts/run_tests.wls             # tests; a path substring runs a part
wolframscript -f scripts/build_docs.wls            # documentation notebooks; page names build those pages
wolframscript -f scripts/release.wls --dry-run     # build and check a release without publishing
wolframscript -f scripts/release.wls               # publish the paclet resource and the documentation site
```

Building the documentation needs
[PacletPage](https://www.wolframcloud.com/obj/wolframinstitute/PacletPage).

MIT licensed.
