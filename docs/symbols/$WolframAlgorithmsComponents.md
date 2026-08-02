---
Template: Symbol
Name: $WolframAlgorithmsComponents
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/$WolframAlgorithmsComponents
Keywords: [components, paclet structure, kernel tree]
SeeAlso: [$AlgorithmsDataDirectory]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[$WolframAlgorithmsComponents]()</code> gives the component areas of the Wolfram/Algorithms paclet, shared by the kernel, test and documentation trees.

## Details & Options

- The value is a sorted list of component names, one for each subdirectory of the installed paclet's `Kernel` directory.
- The list is computed from the paclet's source tree the first time it is evaluated and cached for the rest of the session; it is not stored as a literal list.
- Each component names one area of the paclet, such as `"Complexity"`, `"Measurements"` or `"QuantumAdvantage"`, and groups that area's kernel sources, tests and documentation.

## Basic Examples

The component areas of the paclet:

```wl
Needs["Wolfram`Algorithms`"]
$WolframAlgorithmsComponents
```

<!-- => {"Complexity", "Fingerprints", "Machines", "Measurements", "QuantumAdvantage", "Registry", "Remote", "Selection"} -->

---

Test whether an area is a component of the paclet:

```wl
MemberQ[$WolframAlgorithmsComponents, "Selection"]
```

<!-- => True -->

## Properties and Relations

The components mirror the subdirectories of the installed paclet's `Kernel` directory:

```wl
FileNameTake /@ Select[FileNames["*", FileNameJoin[{PacletObject["Wolfram/Algorithms"]["Location"], "Kernel"}]], DirectoryQ]
```

<!-- => {"Complexity", "Fingerprints", "Machines", "Measurements", "QuantumAdvantage", "Registry", "Remote", "Selection"} -->
