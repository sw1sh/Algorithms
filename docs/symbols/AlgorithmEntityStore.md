---
Template: Symbol
Name: AlgorithmEntityStore
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/AlgorithmEntityStore
Keywords: [prior art, entity store, algorithm databases, provenance, harvest]
SeeAlso: [AlgorithmData, AlgorithmSearch, ImplementationHash]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [TheAggregatedPriorArt]
---

## Usage

<code>[AlgorithmEntityStore]()[]</code> registers and gives the prior-art entity store aggregated from the harvested algorithm databases.

<code>[AlgorithmEntityStore]()["Sources"]</code> gives the per-database harvest metadata as a <code>[Dataset]()</code>.

## Details & Options

- The store holds four entity types: `"AlgorithmProblem"`, `"NamedAlgorithm"`, `"AlgorithmImplementation"` and `"AlgorithmSource"`, aggregated from eleven harvested algorithm databases.
- The first evaluation registers the store with <code>[EntityRegister]()</code>, so <code>[Entity]()</code>, <code>[EntityClass]()</code> and <code>[EntityValue]()</code> queries work by type name; later evaluations give the same registered store.
- Property values are plain data: strings, integers, lists, associations and dates, never held code.
- Problem and algorithm entities carry a `"Sources"` property, an association from source identifier to the URL of the entry in that database; an implementation entity names its single `"Source"`.
- `"AlgorithmSource"` is the meta-registry of the harvested databases themselves: each source entity records its `"License"`, `"LicenseNote"`, `"EntryCount"`, `"Retrieved"` date and harvest `"Method"`.
- Prose `"Description"` values come only from license-clean sources, the public-domain NIST Dictionary of Algorithms and Data Structures (preferred) and the CC0 Wikidata harvest, and `"DescriptionSource"` names the source of each; share-alike and proprietary sources contribute only uncopyrightable facts: labels, slugs, URLs, taxonomy, years and counts.
- A `"NamedAlgorithm"` entity recorded by Wikidata carries its item identifier in `"WikidataID"`.
- A property not recorded for an entity gives <code>Missing["NotAvailable"]</code>.
- If the prior-art data asset shipped with the paclet cannot be found or read, a <code>[Failure]()</code> is returned.

## Basic Examples

Register and get the prior-art entity store:

```wl
AlgorithmEntityStore[]
```

<!-- => EntityStore with entity types "AlgorithmProblem", "NamedAlgorithm", "AlgorithmImplementation" and "AlgorithmSource" -->

---

The display label of a named algorithm:

```wl
Entity["NamedAlgorithm", "quicksort"]["Label"]
```

<!-- => "Quicksort" -->

---

The year quicksort was introduced:

```wl
Entity["NamedAlgorithm", "quicksort"]["Year"]
```

<!-- => 1961 -->

---

The Wikidata item identifier of a named algorithm:

```wl
Entity["NamedAlgorithm", "quicksort"]["WikidataID"]
```

<!-- => "Q486598" -->

---

The databases an entity was harvested from, with the URL of its entry in each:

```wl
Entity["NamedAlgorithm", "quicksort"]["Sources"]
```

<!-- => <|"crosslinks" -> "https://mathworld.wolfram.com/Quicksort.html", "dads" -> "https://xlinux.nist.gov/dads/HTML/quicksort.html", "mit-algwiki" -> "https://algorithm-wiki.org/domains/combinatorics/families/sorting/variations/comparison-sorting", "wikidata" -> "https://en.wikipedia.org/wiki/Quicksort"|> -->

## Scope

The number of entities of each type:

```wl
AssociationMap[Length[EntityList[EntityClass[#, All]]] &, {"AlgorithmProblem", "NamedAlgorithm", "AlgorithmImplementation", "AlgorithmSource"}]
```

<!-- => <|"AlgorithmProblem" -> 5459, "NamedAlgorithm" -> 6869, "AlgorithmImplementation" -> 2582, "AlgorithmSource" -> 11|> -->

---

An implicit entity class selects entities by property value; the implementations of quicksort:

```wl
EntityList[EntityClass["AlgorithmImplementation", "Algorithm" -> "quicksort"]]
```

<!-- => {Entity["AlgorithmImplementation", "quick-sort-cpp"], Entity["AlgorithmImplementation", "quick-sort-java"], Entity["AlgorithmImplementation", "quick-sort-python"], Entity["AlgorithmImplementation", "quick-sort-rust"]} -->

---

The meta-registry of the harvested databases as a dataset:

```wl
AlgorithmEntityStore["Sources"]
```

<!-- => Dataset of 11 rows, one per harvested database, with columns Source, SourceLabel, URL, License, LicenseNote, Retrieved, Count and Method -->

---

The license and entry count of each harvested database:

```wl
AlgorithmEntityStore["Sources"][All, {"SourceLabel", "License", "Count"}]
```

<!-- => Dataset; first rows: cpalgorithms: "CP-Algorithms (e-maxx-eng)", "CC-BY-SA-4.0", 161; crosslinks: "Curated cross-linkage seeds", "CC0-1.0", 331; dads: "NIST Dictionary of Algorithms and Data Structures", "Public domain (US Government work, 17 U.S.C. 105); some entries copyright CRC Press", 1123 -->

---

A prose description, present only when the NIST dictionary or Wikidata provides one:

```wl
Entity["NamedAlgorithm", "quicksort"]["Description"]
```

<!-- => "Pick an element from the array (the pivot), partition the remaining elements into those greater than and less than this pivot, and recursively sort the partitions. There are many variants of the basic scheme above: to select the pivot, to partition the array, to stop the recursion or switch to another algorithm for small partitions, etc." -->

---

The database a description was taken from:

```wl
Entity["NamedAlgorithm", "quicksort"]["DescriptionSource"]
```

<!-- => "dads" -->

## Properties and Relations

A curated entity names its registry record, linking the store to <code>[AlgorithmData]()</code>:

```wl
Entity["NamedAlgorithm", "merge-sort"]["RegistryID"]
```

<!-- => "WAR-A-000002" -->

---

The share-alike sources, which contribute facts but no prose:

```wl
EntityList[EntityClass["AlgorithmSource", "License" -> "CC-BY-SA-4.0"]]
```

<!-- => {Entity["AlgorithmSource", "cpalgorithms"], Entity["AlgorithmSource", "pwc-methods"]} -->

## Possible Issues

A property no source recorded gives a `Missing` value:

```wl
Entity["NamedAlgorithm", "dijkstra-s-algorithm"]["Year"]
```

<!-- => Missing["NotAvailable"] -->

---

An argument other than `"Sources"` is returned unevaluated:

```wl
AlgorithmEntityStore["Counts"]
```

<!-- => AlgorithmEntityStore["Counts"], unevaluated -->
