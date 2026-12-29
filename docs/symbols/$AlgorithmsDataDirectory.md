---
Template: Symbol
Name: $AlgorithmsDataDirectory
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/$AlgorithmsDataDirectory
Keywords: [data directory, record stores, application data, measurements]
SeeAlso: [$WolframAlgorithmsComponents, MeasurementStore, MachineCeilings, AlgorithmCalibrate]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BenchmarkingAnAlgorithm, TheQuantumAdvantageLedger]
---

## Usage

<code>[$AlgorithmsDataDirectory]()</code> gives the directory holding the local Wolfram/Algorithms stores.

## Details & Options

- The directory is `ApplicationData/Algorithms` under <code>[$UserBaseDirectory]()</code>.
- It is created the first time it is needed, and the resolved path is cached for the rest of the session.
- It holds the paclet's append-only record stores, each in its own subdirectory created on first append: `"measurements"` and `"calibrations"` written by <code>[MeasurementStore]()</code> and <code>[AlgorithmCalibrate]()</code>, `"ceilings"` written by <code>[MachineCeilings]()</code>, and `"claims"` written by <code>[QuantumAdvantageClaim]()</code>.
- Each store keeps one WXF file per record, named by a content-derived id, together with a lossy JSONL index file `index.jsonl`.
- Records in the stores are never deleted or rewritten; a new record supersedes an old one.

## Basic Examples

The end of the path of the local data directory; the part before it is machine-specific:

```wl
FileNameTake[$AlgorithmsDataDirectory, -2]
```

<!-- => "ApplicationData/Algorithms" -->

---

The directory is created the first time it is needed:

```wl
DirectoryQ[$AlgorithmsDataDirectory]
```

<!-- => True -->

## Scope

Each record store is a subdirectory, created on its first append:

```wl
FileNameTake /@ Select[FileNames["*", $AlgorithmsDataDirectory], DirectoryQ]
```

<!-- => {"calibrations", "ceilings", "claims", "measurements"} (on this machine) -->
