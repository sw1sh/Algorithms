---
Template: Symbol
Name: AlgorithmData
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/AlgorithmData
Keywords: [algorithm registry, problem record, implementation record, registry lookup]
SeeAlso: [AlgorithmSearch, AlgorithmStudy, AlgorithmEntityStore, AlgorithmEquivalence, ImplementationHash]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [ProfilingAcrossMachines, BehavioralFingerprints, TheAggregatedPriorArt]
---

## Usage

<code>[AlgorithmData]()[]</code> gives the identifiers of all registry entries.

<code>[AlgorithmData]()[*id*]</code> gives the registry record for the problem, algorithm or implementation identifier *id*.

<code>[AlgorithmData]()[*id*, *property*]</code> gives the *property* field of the registry record for *id*.

## Details & Options

- The registry holds three types of entry: problems (`"WAR-P-…"`), algorithms (`"WAR-A-…"`) and implementations (`"WAR-I-…"`); the problem is the primary key, and algorithms are an annotation layer on top of it.
- Identifiers are opaque and immutable: they are never reused or renumbered, and entries are superseded rather than deleted.
- The implementations shipped with the paclet have readable identifiers such as `"WAR-I-merge"`; <code>[ImplementationHash]()</code> derives an identifier from the code itself.
- Every record is an association whose `"Type"` field is `"Problem"`, `"Algorithm"` or `"Implementation"`.
- A problem record carries the verification predicate, machine model, cost measure, parameters, input encoding, taxonomy, completeness and status of the problem.
- An algorithm record names its `"Problem"` and carries complexity `"Claims"` (each a <code>[ComplexityBound]()</code> with its qualifiers) and a typed `"Lineage"` of relations to other algorithms.
- An implementation record names its `"Algorithm"` and `"Problem"` and carries the language, calling contract and provenance; the algorithm attribution can be `Missing` for imported or deliberately unattributed implementations.
- A property not present in a record gives <code>Missing["NotAvailable", *property*]</code>.
- An identifier not in the registry is returned unevaluated.

## Basic Examples

All entry identifiers in the registry:

```wl
AlgorithmData[]
```

<!-- => {"WAR-P-000001", "WAR-P-000002", "WAR-P-000003", "WAR-A-000001", "WAR-A-000002", "WAR-A-000003", "WAR-A-000004", "WAR-A-000005", "WAR-A-000006", "WAR-I-insertion", "WAR-I-merge", "WAR-I-insertion-cslib", "WAR-I-merge-cslib", "WAR-I-insertion-lean", "WAR-I-merge-lean", "WAR-I-quickfirst", "WAR-I-builtin", "WAR-I-lookupcheat", "WAR-I-matmul-wl-naive", "WAR-I-matmul-wl-blocked", "WAR-I-matmul-wl-strassen", "WAR-I-matmul-wl-dot", "WAR-I-matmul-py-numpy", "WAR-I-matmul-c-naive", "WAR-I-matmul-c-blocked"} -->

---

The full record of the comparison-sorting problem:

```wl
AlgorithmData["WAR-P-000001"]
```

<!-- => <|"Type" -> "Problem", "Label" -> "Comparison sorting", "VerificationPredicate" -> sortedPermutationQ, "MachineModel" -> "WordRAM", "CostMeasure" -> "Comparisons", "Parameters" -> <|"n" -> "ElementCount"|>, "InputEncoding" -> "WAR-ENC-List-v1", "Taxonomy" -> {"Sorting", "Comparison"}, "Completeness" -> "Characterized", "Status" -> "Active"|> -->

---

A single field of a record:

```wl
AlgorithmData["WAR-P-000001", "CostMeasure"]
```

<!-- => "Comparisons" -->

## Scope

The complexity claims of an algorithm record pair a bound with its qualifiers:

```wl
AlgorithmData["WAR-A-000002", "Claims"]
```

<!-- => {<|"Predicate" -> "TimeComplexity", "Value" -> O(n log n), "Qualifiers" -> <|"CostMeasure" -> "Comparisons", "Case" -> "Worst"|>, "Rank" -> "Preferred"|>} -->

---

The lineage of an algorithm records typed relations to other algorithms:

```wl
AlgorithmData["WAR-A-000003", "Lineage"]
```

<!-- => {<|"Kind" -> "VariantOf", "Target" -> "Quicksort", "Parameter" -> "PivotRule"|>} -->

---

An implementation record names its algorithm, problem, language, contract and provenance:

```wl
AlgorithmData["WAR-I-merge"]
```

<!-- => <|"Type" -> "Implementation", "Algorithm" -> "WAR-A-000002", "Problem" -> "WAR-P-000001", "Language" -> "WolframLanguage", "Contract" -> "SortingComparator-v1", "Provenance" -> "HandWritten"|> -->

---

An imported implementation can be unattributed to any registered algorithm:

```wl
AlgorithmData["WAR-I-builtin", "Algorithm"]
```

<!-- => Missing["Unattributed"] -->

## Possible Issues

A property not present in a record gives a `Missing` value:

```wl
AlgorithmData["WAR-A-000001", "Inventor"]
```

<!-- => Missing["NotAvailable", "Inventor"] -->

---

An identifier not in the registry is returned unevaluated:

```wl
AlgorithmData["WAR-X-404"]
```

<!-- => AlgorithmData["WAR-X-404"], unevaluated -->
