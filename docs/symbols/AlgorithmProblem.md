---
Template: Symbol
Name: AlgorithmProblem
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/AlgorithmProblem
Keywords: [algorithm registry, problem search, taxonomy, problem lookup]
SeeAlso: [AlgorithmData, AlgorithmSearch, AlgorithmEquivalence, ImplementationHash]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[AlgorithmProblem]()[*query*]</code> gives the problem records whose label or taxonomy matches the string *query*.

## Details & Options

- The result is an association of problem identifiers (`"WAR-P-…"`) to their registry records, as given by <code>[AlgorithmData]()</code>.
- A record matches when *query* is a case-insensitive substring of its `"Label"` or of any entry of its `"Taxonomy"`.
- Only records of type `"Problem"` are searched; algorithms and implementations are found with <code>[AlgorithmSearch]()</code>.
- A query matching no problem gives the empty association.
- A non-string query is returned unevaluated.

## Basic Examples

Find the problems whose label mentions sorting:

```wl
Needs["Wolfram`Algorithms`"]
AlgorithmProblem["sorting"]
```

<!-- => <|"WAR-P-000001" -> <|"Type" -> "Problem", "Label" -> "Comparison sorting", "VerificationPredicate" -> sortedPermutationQ, "MachineModel" -> "WordRAM", "CostMeasure" -> "Comparisons", "Parameters" -> <|"n" -> "ElementCount"|>, "InputEncoding" -> "WAR-ENC-List-v1", "Taxonomy" -> {"Sorting", "Comparison"}, "Completeness" -> "Characterized", "Status" -> "Active"|>|> -->

---

A query can match the taxonomy rather than the label:

```wl
Keys[AlgorithmProblem["LinearAlgebra"]]
```

<!-- => {"WAR-P-000002"} -->

## Scope

Matching ignores case:

```wl
Keys[AlgorithmProblem["SORTING"]]
```

<!-- => {"WAR-P-000001"} -->

## Possible Issues

A query matching no problem gives the empty association:

```wl
AlgorithmProblem["quantum"]
```

<!-- => <||> -->

---

A non-string query is returned unevaluated:

```wl
AlgorithmProblem[42]
```

<!-- => AlgorithmProblem[42], unevaluated -->
