---
Template: Symbol
Name: AlgorithmSearch
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/AlgorithmSearch
Keywords: [algorithm registry, registry query, search criteria, pattern matching]
SeeAlso: [AlgorithmData, AlgorithmProblem, AlgorithmEquivalence, ImplementationHash]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[AlgorithmSearch]()[*criteria*]</code> gives the registry records matching the association of criteria *criteria*.

## Details & Options

- The result is an association of registry identifiers to their records, as given by <code>[AlgorithmData]()</code>.
- Each criterion is a rule from a field name to a value or pattern; a record matches when the value of every named field matches the corresponding pattern.
- Patterns such as `_Missing` or `_String` match against the field value, so criteria can select on the shape of a field, not only on explicit values.
- A field absent from a record has a `Missing` value, which fails to match unless the pattern allows it.
- Criteria matching no record give the empty association.
- An argument that is not an association is returned unevaluated.

## Basic Examples

Find the registered implementations of the merge sort algorithm:

```wl
Needs["Wolfram`Algorithms`"]
AlgorithmSearch[<|"Type" -> "Implementation", "Algorithm" -> "WAR-A-000002"|>]
```

<!-- => <|"WAR-I-merge" -> <|"Type" -> "Implementation", "Algorithm" -> "WAR-A-000002", "Problem" -> "WAR-P-000001", "Language" -> "WolframLanguage", "Contract" -> "SortingComparator-v1", "Provenance" -> "HandWritten"|>|> -->

---

The algorithms registered for the comparison-sorting problem:

```wl
Keys[AlgorithmSearch[<|"Type" -> "Algorithm", "Problem" -> "WAR-P-000001"|>]]
```

<!-- => {"WAR-A-000001", "WAR-A-000002", "WAR-A-000003"} -->

## Scope

A single criterion lists all entries of one type:

```wl
Keys[AlgorithmSearch[<|"Type" -> "Problem"|>]]
```

<!-- => {"WAR-P-000001", "WAR-P-000002"} -->

---

A pattern criterion selects on the shape of a field, here the implementations not attributed to any registered algorithm:

```wl
Keys[AlgorithmSearch[<|"Type" -> "Implementation", "Algorithm" -> _Missing|>]]
```

<!-- => {"WAR-I-builtin", "WAR-I-lookupcheat"} -->

## Possible Issues

Criteria matching no record give the empty association:

```wl
AlgorithmSearch[<|"Type" -> "Algorithm", "Problem" -> "WAR-P-000002"|>]
```

<!-- => <||> -->

---

An argument that is not an association is returned unevaluated:

```wl
AlgorithmSearch[{"Type" -> "Problem"}]
```

<!-- => AlgorithmSearch[{"Type" -> "Problem"}], unevaluated -->
