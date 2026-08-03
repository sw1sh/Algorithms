---
Template: Data
ResourceType: Data
Name: Aggregated Algorithm Databases
Context: Wolfram`Algorithms`
Description: Problems, named algorithms and implementations aggregated from eleven public algorithm databases, provenance embedded
ContributedBy: Nikolay Murzin
Keywords: [algorithms, prior art, provenance, complexity, registry, entity store, quantum algorithms]
Categories: [Computer Systems, Mathematics, Reference]
ContentTypes: [Entity Store, Text]
Author: Nikolay Murzin
Date: 2026
Publisher: Wolfram Institute
GeographicCoverage: Global
TemporalCoverage: 1202-2026
Language: English
Rights: "Facts-only aggregate: NIST DADS and NIST GAMS public domain, cross-linkage seeds and Wikidata CC0-1.0, TheAlgorithms MIT, CP-Algorithms and Papers with Code CC-BY-SA-4.0, Rosetta Code GFDL-1.3, MIT Algorithm Wiki and Quantum Algorithm Zoo unlicensed, Stony Brook proprietary; prose only from public-domain NIST DADS and CC0 Wikidata; per-record provenance embedded"
RelatedSymbols: [EntityStore, EntityRegister, EntityValue, EntityList, Dataset]
Links: ["[NIST Dictionary of Algorithms and Data Structures](https://xlinux.nist.gov/dads/)", "[NIST GAMS Problem Classification](https://gams.nist.gov/)", "[MIT FutureTech Algorithm Wiki](https://algorithm-wiki.org/)", "[Papers with Code data dumps](https://github.com/paperswithcode/paperswithcode-data)", "[Rosetta Code programming tasks](https://rosettacode.org/wiki/Category:Programming_Tasks)", "[TheAlgorithms GitHub organization](https://github.com/TheAlgorithms)", "[CP-Algorithms](https://cp-algorithms.com)", "[Quantum Algorithm Zoo](https://quantumalgorithmzoo.org/)", "[Stony Brook Algorithm Repository](https://www.algorist.com/algorist.html)", "[MathWorld algorithms topic index](https://mathworld.wolfram.com/topics/Algorithms.html)", "[Wikidata](https://www.wikidata.org)"]
SubmissionNotes: Per-database licenses were read live from the aggregate's own AlgorithmSource registry at authoring time; the harvest scripts live in the Wolfram/Algorithms source repository.
---

Eleven public algorithm databases describe overlapping slices of the same
literature: dictionaries of problems, catalogs of named algorithms with their
complexity bounds, and open-source implementation collections. This dataset
merges their factual content into one registry of 14921 records in four types
(algorithm problems, named algorithms, implementations, and the harvested
databases themselves), keyed by stable slugs, with every record carrying the
exact source pages it was harvested from.

## Details

- The aggregate holds 14921 records: 5459 algorithm problems, 6869 named algorithms, 2582 implementations and the 11-entry registry of the harvested databases themselves.
- Per-record provenance is embedded: every harvested record carries a `Sources` field mapping each contributing database id to the exact page it was harvested from, and every prose description carries a `DescriptionSource` field naming the database it quotes.
- Prose descriptions come only from the public-domain NIST Dictionary of Algorithms and Data Structures (preferred) and the CC0 Wikidata harvest; share-alike, unlicensed and proprietary databases contribute only uncopyrightable facts: labels, slugs, URLs, taxonomy, years and counts.
- Named-algorithm records include 2745 machine-readable complexity claims (a raw TeX bound with its kind and source database), the quantum speedup labels of the Quantum Algorithm Zoo, and 2310 Wikidata item ids in the `WikidataID` field.
- The `Curation` field separates the 12323 harvested problem and algorithm records from the 5 curated seed records, which carry registry ids of the form WAR-P-000001.

| Element | Records | Content |
| --- | --- | --- |
| default | 14921 | one flat table of every record, with `Type` and `ID` columns prepended |
| Problems | 5459 | slug-keyed problem records: label, taxonomy, GAMS class, provenance, curation |
| Algorithms | 6869 | slug-keyed named-algorithm records: label, problem, year, authors, complexity claims, quantum speedup, Wikidata id, provenance |
| Implementations | 2582 | slug-keyed implementation records: label, algorithm, language, URL, repository, license, source |
| Sources | 11 | the harvested databases: label, URL, license, license note, entry count, retrieval date, method |
| EntityStore | 4 types | the same records as a registrable `EntityStore` with entity types `AlgorithmProblem`, `NamedAlgorithm`, `AlgorithmImplementation` and `AlgorithmSource` |

The harvested databases and their licenses, as recorded in the `Sources`
element (per-database entry counts exceed the 14921 aggregate records because
mentions of the same object in several databases merge into one record):

| Database | Registry id | License | Entries |
| --- | --- | --- | --- |
| NIST Dictionary of Algorithms and Data Structures | dads | Public domain (US Government work, 17 U.S.C. 105); some entries copyright CRC Press | 1123 |
| NIST GAMS Problem Classification | gams | Public Domain (U.S. Government work, NIST) | 781 |
| Curated cross-linkage seeds | crosslinks | CC0-1.0 | 331 |
| Wikidata | wikidata | CC0-1.0 | 2332 |
| TheAlgorithms (GitHub organization) | thealgorithms | MIT | 2535 |
| CP-Algorithms (e-maxx-eng) | cpalgorithms | CC-BY-SA-4.0 | 161 |
| Papers with Code (Methods and Tasks) | pwc-methods | CC-BY-SA-4.0 | 5337 |
| Rosetta Code | rosettacode | GFDL-1.3 | 1351 |
| MIT FutureTech Algorithm Wiki | mit-algwiki | Unspecified (no license stated on algorithm-wiki.org) | 1906 |
| Quantum Algorithm Zoo | quantum-zoo | No license stated (all rights reserved by default) | 74 |
| Stony Brook Algorithm Repository (Skiena) | stonybrook | Proprietary (all rights reserved) | 75 |

## Content

The records are built from the prior-art aggregation layer of the
Wolfram/Algorithms paclet, whose `AlgorithmEntityStore` deserializes the
harvest into an `EntityStore` of four entity types:

```wl
Needs["Wolfram`Algorithms`"]
priorArtStore = AlgorithmEntityStore[];
priorArtTypes = First[priorArtStore]["Types"];
problems = Dataset[priorArtTypes["AlgorithmProblem", "Entities"]];
algorithms = Dataset[priorArtTypes["NamedAlgorithm", "Entities"]];
implementations = Dataset[priorArtTypes["AlgorithmImplementation", "Entities"]];
sources = Dataset[priorArtTypes["AlgorithmSource", "Entities"]];
allRecords = Dataset[Join @@ KeyValueMap[
    Function[{type, info},
        KeyValueMap[Join[<|"Type" -> type, "ID" -> #1|>, #2] &, info["Entities"]]
    ],
    priorArtTypes
]];
```

The primary content is the flat table of all 14921 records:

```wl
#| eval: false
ResourceData[ResourceObject[EvaluationNotebook[]]] = allRecords
```

Each record type is also a named element, keyed by registry slug:

```wl
#| eval: false
ResourceData[ResourceObject[EvaluationNotebook[]], "Problems"] = problems
```

```wl
#| eval: false
ResourceData[ResourceObject[EvaluationNotebook[]], "Algorithms"] = algorithms
```

```wl
#| eval: false
ResourceData[ResourceObject[EvaluationNotebook[]], "Implementations"] = implementations
```

```wl
#| eval: false
ResourceData[ResourceObject[EvaluationNotebook[]], "Sources"] = sources
```

The `EntityStore` element carries the same records ready for
<code>[EntityRegister]()</code>:

```wl
#| eval: false
ResourceData[ResourceObject[EvaluationNotebook[]], "EntityStore"] = priorArtStore
```

## Basic Examples

Look up a named algorithm by its registry slug; the year, authors, complexity claims, public-domain NIST description, Wikidata item id and per-database provenance travel with the record:

```wl
algorithms["quicksort"]
```

<!-- => Dataset row: <|"Label" -> "Quicksort", "Problem" -> "comparison-sorting", "Taxonomy" -> {"Sorting", "Combinatorics", "Comparison Sorting", "comparison sort", "divide-and-conquer algorithm", "sorting algorithm"}, "Description" -> "Pick an element from the array (the pivot), ...", "DescriptionSource" -> "dads", "Year" -> 1961, "Authors" -> {"C. A. R. Hoare"}, "ComplexityClaims" -> {<|"Raw" -> "$O(n^2)$", "Kind" -> "Time", "Source" -> "mit-algwiki"|>, <|"Raw" -> "$O(\log n)$", "Kind" -> "Space", "Source" -> "mit-algwiki"|>, <|"Raw" -> "O(n^2)", "Kind" -> "Time", "Source" -> "wikidata"|>}, "WikidataID" -> "Q486598", "Curation" -> "Harvested", "ImplementationCount" -> 4, "Sources" -> <|"crosslinks" -> ..., "dads" -> ..., "mit-algwiki" -> ..., "wikidata" -> ...|>|> -->

---

The aggregate is one flat table of 14921 records:

```wl
Length[allRecords]
```

<!-- => 14921 -->

---

Count the records by type:

```wl
allRecords[Counts, "Type"]
```

<!-- => Dataset of <|"AlgorithmProblem" -> 5459, "NamedAlgorithm" -> 6869, "AlgorithmImplementation" -> 2582, "AlgorithmSource" -> 11|> -->

## Scope & Additional Elements

A problem record from the Problems element; curated seeds carry a stable registry id:

```wl
problems["comparison-sorting"]
```

<!-- => Dataset row: <|"Label" -> "Comparison sorting", "Taxonomy" -> {"Sorting", "Comparison"}, "Curation" -> "Curated", "RegistryID" -> "WAR-P-000001", "Sources" -> <|"crosslinks" -> "https://mathworld.wolfram.com/topics/Algorithms.html"|>|> -->

---

Tally the Implementations element by language; the 47 records without a single language are the CP-Algorithms reference pages:

```wl
implementations[Counts, "Language"]
```

<!-- => Dataset of <|"C++" -> 356, "Python" -> 965, "Java" -> 820, Missing["KeyAbsent", "Language"] -> 47, "Rust" -> 394|> -->

---

The Sources element is the registry of the harvested databases themselves, each with its license and harvest size:

```wl
sources[All, {"Label", "License", "EntryCount"}]
```

<!-- => 11-row Dataset; e.g. "dads" -> <|"Label" -> "NIST Dictionary of Algorithms and Data Structures", "License" -> "Public domain (US Government work, 17 U.S.C. 105); some entries copyright CRC Press", "EntryCount" -> 1123|> -->

---

After <code>[EntityRegister]()</code> on the EntityStore element, every record is an addressable entity; the year Hoare published quicksort:

```wl
EntityValue[Entity["NamedAlgorithm", "quicksort"], "Year"]
```

<!-- => 1961 -->

---

The license of a harvested database, read from its own entity:

```wl
EntityValue[Entity["AlgorithmSource", "dads"], "License"]
```

<!-- => "Public domain (US Government work, 17 U.S.C. 105); some entries copyright CRC Press" -->

## Visualizations

Harvest sizes of the eleven databases, from the 5337 Papers with Code methods and tasks down to the 74 Quantum Algorithm Zoo entries:

```wl
BarChart[
    ReverseSort[Normal[sources[All, "EntryCount"]]],
    BarOrigin -> Left, ChartLabels -> Automatic, ImageSize -> 500
]
```

<!-- => horizontal bar chart: pwc-methods 5337, thealgorithms 2535, wikidata 2332, mit-algwiki 1906, rosettacode 1351, dads 1123, gams 781, crosslinks 331, cpalgorithms 161, stonybrook 75, quantum-zoo 74 -->

---

Named algorithms with a known publication year, per decade since 1900; the 1990s peak reflects the MIT Algorithm Wiki's coverage of algorithmic improvements:

```wl
years = Cases[Lookup[Values[Normal[algorithms]], "Year"], _Integer];
BarChart[
    KeySort[Counts[10 Floor[#/10] & /@ Select[years, # >= 1900 &]]],
    ChartLabels -> Automatic, ImageSize -> 500
]
```

<!-- => bar chart: 1900 -> 1, 1920 -> 5, 1930 -> 9, 1940 -> 75, 1950 -> 40, 1960 -> 98, 1970 -> 213, 1980 -> 406, 1990 -> 638, 2000 -> 333, 2010 -> 266, 2020 -> 82 -->

## Analysis

Cross-database corroboration: 343 named algorithms are recorded independently by two or more of the harvested databases:

```wl
Count[Values[Normal[algorithms]], r_ /; Length[Lookup[r, "Sources", <||>]] >= 2]
```

<!-- => 343 -->

---

The most common quantum speedup labels among the Quantum Algorithm Zoo entries:

```wl
speedups = Select[Lookup[Values[Normal[algorithms]], "QuantumSpeedup"], StringQ];
Take[ReverseSort[Counts[speedups]], 5]
```

<!-- => <|"Superpolynomial" -> 33, "Polynomial" -> 28, "Varies" -> 3, "Exponential" -> 2, "A plausible example of superpolynomial speedup appears in [530]" -> 1|> -->

---

The five most frequently claimed time bounds across the 2745 harvested complexity claims:

```wl
claims = Join @@ Select[Lookup[Values[Normal[algorithms]], "ComplexityClaims"], ListQ];
Take[ReverseSort[Counts[Cases[claims, KeyValuePattern[{"Raw" -> r_, "Kind" -> "Time"}] :> r]]], 5]
```

<!-- => <|"$O(n^2)$" -> 151, "$O(n)$" -> 107, "$O(\log n)$" -> 92, "$O(n^3)$" -> 75, "$O(n \log n)$" -> 58|> -->

## Citation

Murzin, N. (2026). Aggregated Algorithm Databases. Wolfram Data Repository. Aggregates facts from: NIST Dictionary of Algorithms and Data Structures (public domain); NIST GAMS Problem Classification (public domain); curated cross-linkage seeds (CC0-1.0); Wikidata (CC0-1.0); TheAlgorithms (MIT); CP-Algorithms (CC-BY-SA-4.0); Papers with Code Methods and Tasks (CC-BY-SA-4.0); Rosetta Code (GFDL-1.3); MIT FutureTech Algorithm Wiki (no stated license); Quantum Algorithm Zoo (no stated license); Stony Brook Algorithm Repository (proprietary).

## Author Notes

This resource was drafted with the assistance of an AI model: Claude (Anthropic), supervised by Nikolay Murzin. The model authored the definition document and its examples against the live prior-art aggregation layer of the Wolfram/Algorithms paclet; every example was evaluated against the shipped data, and the per-database license statements were read from the aggregate's own AlgorithmSource registry. The human author reviewed and edited the result.
