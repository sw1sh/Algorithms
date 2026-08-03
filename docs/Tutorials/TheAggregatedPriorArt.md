---
Template: TechNote
Name: TheAggregatedPriorArt
Title: The Aggregated Prior Art
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/tutorial/TheAggregatedPriorArt
Keywords: [prior art, entity store, harvested databases, license provenance, algorithm sources, problem taxonomy]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BehavioralFingerprints, BenchmarkingAnAlgorithm, TheQuantumAdvantageLedger]
---

Six decades of algorithm repositories share one structural gap: no predecessor ever joined problem, algorithm, implementation and measurement in a single queryable record. The curated encyclopedias wrote careful prose and attached nothing executable; the NIST Dictionary of Algorithms and Data Structures holds 1,123 entries maintained by one editor. The software indexes classified without executing; NIST GAMS filed thousands of library modules under a problem taxonomy, froze in 2010, and the taxonomy outlived the corpus. The community collections accumulated code with no problem statements or complexity claims attached; TheAlgorithms organization on GitHub keeps thousands of continuously tested source files, and Rosetta Code keeps 1,351 task pages. The structured databases transcribed complexity claims with no code to check them against; the MIT FutureTech Algorithm Wiki extracted its claims by hand from textbooks and papers, and its canonical host now refuses connections. Papers with Code, the project that came closest to the full chain, was shut down by its corporate owner in 2025 and survives only as its final data dumps. Each of these holds two or three links of the chain; none holds them all.

<code>[AlgorithmEntityStore]()</code> aggregates what these databases can lawfully contribute into one <code>[EntityStore]()</code> with four entity types: `"AlgorithmProblem"`, `"NamedAlgorithm"`, `"AlgorithmImplementation"` and `"AlgorithmSource"`, the last being a meta-registry in which every harvested database is itself a record. Every entity keeps per-source provenance: which databases contributed it, at which URLs, under which licenses. Prose descriptions enter only from public-domain sources; share-alike and proprietary sources contribute only uncopyrightable facts, that is labels, slugs, URLs, taxonomy positions, years and counts.

The store is a read-only presentation layer whose property values are plain data, never held code. The executable side of the repository, the curated registry with its verification predicates and fingerprint instruments, begins where the aggregate stops, and this note ends by joining the two.

## One Store, Eleven Databases

Load the paclet and register the aggregated store, which presents the four entity types under one roof:

```wl
Needs["Wolfram`Algorithms`"]
AlgorithmEntityStore[]
```

<!-- => EntityStore object (summary box) listing the entity types "AlgorithmProblem", "NamedAlgorithm", "AlgorithmImplementation" and "AlgorithmSource" -->

---

The aggregate holds 5,459 problems, 6,869 named algorithms, 2,582 implementations and 11 sources:

```wl
AssociationMap[
	Length @ EntityList @ EntityClass[#, All] &,
	{"AlgorithmProblem", "NamedAlgorithm", "AlgorithmImplementation", "AlgorithmSource"}
]
```

<!-- => <|"AlgorithmProblem" -> 5459, "NamedAlgorithm" -> 6869, "AlgorithmImplementation" -> 2582, "AlgorithmSource" -> 11|> -->

---

The harvested databases, named live from the source meta-registry:

```wl
EntityValue[EntityClass["AlgorithmSource", All], "Label"]
```

<!-- => {"CP-Algorithms (e-maxx-eng)", "Curated cross-linkage seeds", "NIST Dictionary of Algorithms and Data Structures", "NIST GAMS (Guide to Available Mathematical Software) Problem Classification", "MIT FutureTech Algorithm Wiki (Sherry & Thompson, \"How Fast Do Algorithms Improve?\", Proc. IEEE 2021)", "Papers with Code (Methods and Tasks)", "Quantum Algorithm Zoo", "Rosetta Code", "Stony Brook Algorithm Repository (Skiena)", "TheAlgorithms (GitHub organization)", "Wikidata"} -->

## Finding an Algorithm Across the Sources

In the harvested landscape one algorithm lives in disconnected places: a dictionary writes its definition, a structured wiki transcribes its complexity, a code collection holds files that claim to implement it. The store folds these into one entity per algorithm, and the `"Sources"` property records every contributing database with its own URL back into that source.

Quicksort is one entity, recorded by four databases:

```wl
quicksort = Entity["NamedAlgorithm", "quicksort"];
quicksort["Sources"]
```

<!-- => <|"crosslinks" -> "https://mathworld.wolfram.com/Quicksort.html", "dads" -> "https://xlinux.nist.gov/dads/HTML/quicksort.html", "mit-algwiki" -> "https://algorithm-wiki.org/domains/combinatorics/families/sorting/variations/comparison-sorting", "wikidata" -> "https://en.wikipedia.org/wiki/Quicksort"|> -->

---

Attribution facts are uncopyrightable and travel from any source:

```wl
quicksort[{"Year", "Authors"}]
```

<!-- => {1961, {"C. A. R. Hoare"}} -->

---

Prose enters the store only from the license-clean sources, the public-domain dictionary first and the CC0 Wikidata harvest where the dictionary is silent, and the description names its origin:

```wl
quicksort[{"Description", "DescriptionSource"}]
```

<!-- => {"Pick an element from the array (the pivot), partition the remaining elements into those greater than and less than this pivot, and recursively sort the partitions. …", "dads"} -->

---

An algorithm recorded by Wikidata carries its item identifier, a stable key into the largest open knowledge graph:

```wl
quicksort["WikidataID"]
```

<!-- => "Q486598" -->

---

Across the whole store, 343 algorithms are independently recorded by two or more databases:

```wl
Count[EntityValue["NamedAlgorithm", "Sources"], sources_Association /; Length[sources] >= 2]
```

<!-- => 343 -->

## Complexity Claims Keep Their Source

The MIT wiki holds the largest harvested collection of complexity claims, and every one of them is a transcription from a paper or a textbook, made by a project with no code to check it against. The curated registry states its claims as <code>[ComplexityBound]()</code> records with qualifiers, since a bound without its cost measure, machine model and case is not a comparable claim. The store does not adjudicate between the two: each claim carries a `"Source"` field, and reconciling them is a query, not an editorial decision.

Merge sort carries four complexity claims, each attributed to the source that made it:

```wl
Entity["NamedAlgorithm", "merge-sort"]["ComplexityClaims"]
```

<!-- => {<|"Raw" -> "$O(n \log n)$", "Kind" -> "Time", "Source" -> "mit-algwiki"|>, <|"Raw" -> "$O(n)$", "Kind" -> "Space", "Source" -> "mit-algwiki"|>, <|"Raw" -> "O (n \log n)", "Kind" -> "Time", "Source" -> "wikidata"|>, <|"Raw" -> "n log n (CostMeasure: Comparisons, Case: Worst)", "Kind" -> "Time", "Source" -> "registry"|>} -->

The three time claims happen to agree here, but the agreement is a query result, never a stored assumption: a transcribed $O(n \log n)$ with no cost measure and no case is a different object from the registry's worst-case comparison-count bound, and the store keeps them distinct.

---

The Quantum Algorithm Zoo contributes speedup labels the same way, as attributed facts rather than adjudicated truths:

```wl
Entity["NamedAlgorithm", "factoring"]["QuantumSpeedup"]
```

<!-- => "Superpolynomial" -->

## Implementations by Language

The implementation layer is harvested from TheAlgorithms on GitHub, 2,535 source files across its Python, C++, Java and Rust trees, together with the Quantum Algorithm Zoo's external implementation links. An implementation record points at the file it names and carries the license under which that file is distributed; the store holds no code.

The quicksort entity links to four harvested implementations:

```wl
EntityList[EntityClass["AlgorithmImplementation", "Algorithm" -> "quicksort"]]
```

<!-- => {Entity["AlgorithmImplementation", "quick-sort-cpp"], Entity["AlgorithmImplementation", "quick-sort-java"], Entity["AlgorithmImplementation", "quick-sort-python"], Entity["AlgorithmImplementation", "quick-sort-rust"]} -->

---

Each implementation record carries its own language and license:

```wl
EntityValue[
	EntityClass["AlgorithmImplementation", "Algorithm" -> "quicksort"],
	{"Language", "License"},
	"EntityAssociation"
]
```

<!-- => <|Entity["AlgorithmImplementation", "quick-sort-cpp"] -> {"C++", "MIT"}, Entity["AlgorithmImplementation", "quick-sort-java"] -> {"Java", "MIT"}, Entity["AlgorithmImplementation", "quick-sort-python"] -> {"Python", "MIT"}, Entity["AlgorithmImplementation", "quick-sort-rust"] -> {"Rust", "MIT"}|> -->

---

A census of the implementation layer by language; the zoo's external links carry no language field:

```wl
Counts[EntityValue["AlgorithmImplementation", "Language"]]
```

<!-- => <|"C++" -> 356, "Python" -> 965, "Java" -> 820, Missing["NotAvailable"] -> 47, "Rust" -> 394|> -->

---

Two distinct Python merge sorts remain two distinct records, because aggregation never merges artifacts:

```wl
EntityValue[
	EntityClass["AlgorithmImplementation", {"Algorithm" -> "merge-sort", "Language" -> "Python"}],
	"URL"
]
```

<!-- => {"https://github.com/TheAlgorithms/Python/blob/master/sorts/merge_sort.py", "https://github.com/TheAlgorithms/Python/blob/master/divide_and_conquer/mergesort.py"} -->

## Problems by Taxonomy

The oldest design decision the aggregate inherits is the GAMS inversion: the problem, not the software, is the primary key, and implementations attach to it. A problem entity keeps each source's classification as plain data, the union of the source paths in `"Taxonomy"` and the exact GAMS tree node in `"GAMSClass"`, so the taxonomy that outlived its own corpus is queryable again.

The sorting problem is indexed by four databases at once:

```wl
sorting = Entity["AlgorithmProblem", "sorting"];
sorting["Sources"]
```

<!-- => <|"stonybrook" -> "https://www.algorist.com/problems/Sorting.html", "gams" -> "https://gams.nist.gov/cgi-bin/serve.cgi/Class/N6", "mit-algwiki" -> "https://algorithm-wiki.org/domains/combinatorics/families/sorting", "crosslinks" -> "https://mathworld.wolfram.com/topics/Algorithms.html"|> -->

---

Its GAMS class code pins the tree node, and its taxonomy is the union of the source classification paths:

```wl
sorting[{"GAMSClass", "Taxonomy"}]
```

<!-- => {"N6", {"Combinatorial Problems", "Data handling", "Combinatorics", "Sorting"}} -->

---

A taxonomy query finds the fifteen problems filed under sorting, from GAMS's active and passive variants over integer, real and character keys to the Stony Brook and Rosetta Code entries:

```wl
EntityValue[EntityClass["AlgorithmProblem", "Taxonomy" -> (MemberQ[#, "Sorting"] &)], "Label"]
```

<!-- => {"Active", "Character", "Character", "Comparison sorting", "Dutch national flag", "External", "Integer", "Integer", "Internal", "Merge", "Passive (i.e. construct pointer array, rank)", "Real", "Real", "Sorting", "Topological Sorting"} -->

## The Source Meta-Registry

Licensing decided the fate of more than one predecessor: the best-loved numerical cookbook of its era was boycotted into irrelevance over a redistribution ban, and an injunction once took the largest mathematics encyclopedia on the web offline for a year. The harvest therefore treats license provenance as data. Every source is an entity carrying its license, a license note recording the exact redistribution decision, the harvest date, the harvest method and the entry count.

Papers with Code survives as its share-alike data dumps, and the harvest records the license and the retrieval date:

```wl
Entity["AlgorithmSource", "pwc-methods"][{"License", "EntryCount", "Retrieved"}]
```

<!-- => {"CC-BY-SA-4.0", 5337, DateObject[{2026, 8, 3}, "Day"]} -->

---

The license note records the redistribution decision applied to every record from the source:

```wl
Entity["AlgorithmSource", "pwc-methods"]["LicenseNote"]
```

<!-- => "CC BY-SA 4.0 share-alike: we redistribute only names, slugs, URLs, taxonomy facts, years and counts (facts are not copyrightable); all prose descriptions are omitted to avoid share-alike contamination." -->

---

The harvest method is an audit trail, and for the MIT wiki it documents the citation rot it had to route around:

```wl
Entity["AlgorithmSource", "mit-algwiki"]["Method"]
```

<!-- => "Canonical host algorithm-wiki.csail.mit.edu refused connections, so the full dataset (12 domains, 192 families, 606 problem variations, 1907 algorithm rows) was extracted from the embedded Nuxt __NUXT_DATA__ payload of https://algorithm-wiki.org/download and normalized with a Python script." -->

---

The same harvest metadata is available as a <code>[Dataset]()</code> for tabular queries:

```wl
AlgorithmEntityStore["Sources"][All, {"Count", "Retrieved"}]
```

<!-- => Dataset with one row per source id (cpalgorithms 161, crosslinks 331, dads 1123, gams 781, mit-algwiki 1906, pwc-methods 5337, quantum-zoo 74, rosettacode 1351, stonybrook 75, thealgorithms 2535), each retrieved 2026-08-03 -->

## Joining the Store to the Executable Side

Everything harvested so far is inert by construction: labels, URLs, transcribed claims. The missing links of the chain, correctness tests, measured behavior and measured performance, cannot be harvested from prose; they need executable records, and those live in the curated registry. Entities whose `"Curation"` is `"Curated"` cross over, and `"RegistryID"` is the join key.

The comparison-sorting entity is curated and carries the registry key:

```wl
Entity["AlgorithmProblem", "comparison-sorting"][{"Curation", "RegistryID"}]
```

<!-- => {"Curated", "WAR-P-000001"} -->

---

Behind the entity, the registry record given by <code>[AlgorithmData]()</code> is executable, with a verification predicate, a machine model, a cost measure and a legislated input encoding:

```wl
AlgorithmData["WAR-P-000001"]
```

<!-- => <|"Type" -> "Problem", "Label" -> "Comparison sorting", "VerificationPredicate" -> sortedPermutationQ, "MachineModel" -> "WordRAM", "CostMeasure" -> "Comparisons", "Parameters" -> <|"n" -> "ElementCount"|>, "InputEncoding" -> "WAR-ENC-List-v1", "Taxonomy" -> {"Sorting", "Comparison"}, "Completeness" -> "Characterized", "Status" -> "Active"|> -->

---

Five registered implementations attach to the problem key through <code>[AlgorithmSearch]()</code>, including a deliberate lookup-table cheat:

```wl
implementations = Keys @ AlgorithmSearch[<|"Type" -> "Implementation", "Problem" -> "WAR-P-000001"|>]
```

<!-- => {"WAR-I-insertion", "WAR-I-merge", "WAR-I-quickfirst", "WAR-I-builtin", "WAR-I-lookupcheat"} -->

---

Shrink the fingerprint battery to small sizes and two seeds so the classification below runs in a fraction of a second, and rename it so nothing computed here is mistaken for a result at the shipped `ComparisonSorting-v1` battery:

```wl
Wolfram`Algorithms`PackageScope`$sortingBattery["Name"] = "ComparisonSorting-v1-technote";
Wolfram`Algorithms`PackageScope`$sortingBattery["Sizes"] = {16, 64, 256};
Wolfram`Algorithms`PackageScope`$sortingBattery["Seeds"] = {0, 1};
KeyTake[Wolfram`Algorithms`PackageScope`$sortingBattery, {"Name", "Sizes", "Seeds"}]
```

<!-- => <|"Name" -> "ComparisonSorting-v1-technote", "Sizes" -> {16, 64, 256}, "Seeds" -> {0, 1}|> -->

---

<code>[BehavioralClassify]()</code> runs the five executable bodies over the battery with an instrumented comparator; they fall into five behavioral classes, and the cheat is exposed by a growth exponent of 0:

```wl
BehavioralClassify[KeyTake[Wolfram`Algorithms`PackageScope`registryImplementation, implementations]]
```

<!-- => {<|"Members" -> {"WAR-I-insertion"}, "Hash" -> "WAR-BF-a856bf1043d69ccd", "Battery" -> "ComparisonSorting-v1-technote", "GrowthExponent" -> 2.01|>, <|"Members" -> {"WAR-I-merge"}, "Hash" -> "WAR-BF-cb5f68176fceb6bb", …, "GrowthExponent" -> 1.3|>, <|"Members" -> {"WAR-I-quickfirst"}, "Hash" -> "WAR-BF-5488b1d210af4f77", …, "GrowthExponent" -> 1.34|>, <|"Members" -> {"WAR-I-builtin"}, "Hash" -> "WAR-BF-3871808ea058f086", …, "GrowthExponent" -> 1.29|>, <|"Members" -> {"WAR-I-lookupcheat"}, "Hash" -> "WAR-BF-a91fb99c1d979678", …, "GrowthExponent" -> 0.|>} -->

The walk is now the chain no predecessor closed: a problem indexed by four databases, an algorithm attributed across four, complexity claims that keep their sources, implementations recorded per language with per-file licenses, and, on the executable side, a verification predicate and measured operation-count behavior for every registered implementation. How those fingerprints define behavioral identity is the subject of [Behavioral Fingerprints](paclet:Wolfram/Algorithms/tutorial/BehavioralFingerprints), and how measurements become append-only records with hardware provenance is the subject of [Benchmarking an Algorithm](paclet:Wolfram/Algorithms/tutorial/BenchmarkingAnAlgorithm).
