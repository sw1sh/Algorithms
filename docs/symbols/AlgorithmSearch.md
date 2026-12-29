---
Template: Symbol
Name: AlgorithmSearch
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/AlgorithmSearch
Keywords: [search, query, registry, entity store, algorithms, problems, implementations]
SeeAlso: [AlgorithmEntityStore, AlgorithmData, AlgorithmEquivalence, ImplementationHash]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [TheAggregatedPriorArt]
---

## Usage

<code>[AlgorithmSearch]()[*query*]</code> searches the aggregated entity store and the curated registry by label, canonical name and taxonomy, giving a <code>Dataset</code> of matches.

<code>[AlgorithmSearch]()[*criteria*]</code> gives the entries whose properties match an association of patterns, such as <code><|"Language" -> "Rust"|></code>.

<code>[AlgorithmSearch]()[*query*, *criteria*]</code> applies the text query and the property criteria together.

## Details & Options

- <code>[AlgorithmSearch]()</code> searches the entities of <code>[AlgorithmEntityStore]()</code> together with the curated registry records, in one result.
- Each result row carries the entry's label, its type, its canonical id, its curation tier and the corresponding <code>Entity</code>; registry records that have no store entity carry <code>Missing["RegistryOnly"]</code> in the entity column.
- Matches are ranked: exact label matches come first, then label prefixes, label substrings, canonical-name substrings, and finally taxonomy matches; curated entries precede harvested entries at equal rank.
- Criteria may be given as an association or as a list of rules.
- Criteria patterns are matched against entity property values with <code>MatchQ</code>, so patterns such as <code>_?(# < 1960 &)</code> apply to numeric properties.

| Option | Default | Description |
|---|---|---|
| <code>"Type"</code> | <code>All</code> | restrict to <code>"Problem"</code>, <code>"Algorithm"</code>, <code>"Implementation"</code> or <code>"Source"</code> entries |
| <code>"Curation"</code> | <code>All</code> | restrict to <code>"Curated"</code> or <code>"Harvested"</code> entries |
| <code>MaxItems</code> | <code>50</code> | the maximum number of result rows, or <code>All</code> |
| <code>IgnoreCase</code> | <code>True</code> | whether text matching ignores case |

## Basic Examples

Search the aggregation for an algorithm by name:

```wl
AlgorithmSearch["dijkstra", MaxItems -> 3]
```

<!-- => Dataset with 3 rows; the top row has Label "Dijkstra", Type "Algorithm", Curation "Harvested" -->

---

Restrict a search to problems:

```wl
AlgorithmSearch["shortest path", "Type" -> "Problem", MaxItems -> 5]
```

<!-- => Dataset of problem entries whose labels or taxonomies mention shortest path -->

## Scope

Search by property criteria alone:

```wl
AlgorithmSearch[<|"Language" -> "Rust"|>, "Type" -> "Implementation", MaxItems -> 3]
```

<!-- => Dataset of 3 Rust implementation entries: "Abs (Rust)", "Adam (Rust)", "Aes (Rust)" -->

---

Combine a text query with property criteria:

```wl
AlgorithmSearch["sort", <|"Problem" -> "comparison-sorting"|>, "Type" -> "Algorithm"]
```

<!-- => Dataset of sorting algorithms attached to the comparison-sorting problem, including quicksort -->

---

The entity in each row supports the full <code>EntityValue</code> property surface:

```wl
First[Normal[AlgorithmSearch["quicksort", "Type" -> "Algorithm", MaxItems -> 1][All, "Entity"]]]["Sources"]
```

<!-- => the quicksort entity's source association, spanning several harvested databases -->

## Possible Issues

An unrecognized <code>"Type"</code> gives a <code>Failure</code> after a message:

```wl
AlgorithmSearch["x", "Type" -> "Nonsense"]
```

<!-- => Failure["InvalidType", ...], after the message AlgorithmSearch::type -->

---

Out-of-scope input is returned unevaluated:

```wl
AlgorithmSearch[42]
```

<!-- => AlgorithmSearch[42] -->
