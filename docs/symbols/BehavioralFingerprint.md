---
Template: Symbol
Name: BehavioralFingerprint
Context: Wolfram`Algorithms`
ContextPath: [Wolfram`Algorithms`PackageScope`]
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/BehavioralFingerprint
Keywords: [behavioral fingerprint, operation counts, comparison counting, instance battery, sorting]
SeeAlso: [BehavioralClassify, AlgorithmEquivalence, ImplementationHash, AlgorithmData]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BehavioralFingerprints]
---

## Usage

<code>[BehavioralFingerprint]()[*impl*]</code> runs the comparison-sorting implementation *impl* over the versioned instance battery with an instrumented comparator and gives its operation-count fingerprint.

## Details & Options

- <code>[BehavioralFingerprint]()</code> expects an implementation of the form `impl[list, compare]`, where `compare[a, b]` gives `True` when *a* is ordered no later than *b*, and the implementation performs all of its element comparisons through *compare*.
- The battery `"ComparisonSorting-v1"` runs six instance families (`"Random"`, `"Sorted"`, `"Reverse"`, `"FewUnique"`, `"Sawtooth"` and `"OrganPipe"`) at sizes 64, 256 and 1024, with pinned generator seeds 0 through 4.
- The fingerprint is an association with the keys `"Battery"`, `"Counts"`, `"Valid"`, `"GrowthExponent"` and `"Hash"`.
- `"Counts"` gives the number of intercepted comparisons for every family and size; the randomized families `"Random"` and `"FewUnique"` are run once per pinned seed and give per-seed count associations, while the deterministic families are run once per size.
- `"Valid"` is `True` when the output for every family at the smallest battery size is a sorted permutation of the input.
- `"GrowthExponent"` is the least-squares exponent of the median comparison count against size on the `"Random"` family, rounded to the nearest 0.01.
- `"Hash"` is the fingerprint identity `"WAR-BF-…"`, 16 hexadecimal digits derived from an SHA-256 hash of `"Counts"`.
- Equal fingerprints mean the implementations are indistinguishable at this battery, never that they are the same algorithm: <code>[BehavioralClassify]()</code> places them in one behavioral class and never merges their identities.
- Each single battery run is limited to 30 seconds and performed with `$RecursionLimit` raised to $2^{16}$, so an implementation may recurse to the instance length.
- The registered sorting implementations used below are functions held in `` Wolfram`Algorithms`PackageScope`registryImplementation ``, keyed by identifier.

## Basic Examples

Fingerprint the registered insertion sort:

```wl
fingerprint = BehavioralFingerprint[Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-insertion"]];
fingerprint["Hash"]
```

<!-- => "WAR-BF-4bb7cfcc49584ab1" -->

The growth exponent fitted to the `"Random"` family counts reflects insertion sort's quadratic comparison behavior:

```wl
fingerprint["GrowthExponent"]
```

<!-- => 2.02 -->

The implementation sorted every checked instance:

```wl
fingerprint["Valid"]
```

<!-- => True -->

---

Merge sort gets a distinct fingerprint with a near-linearithmic exponent:

```wl
KeyTake[BehavioralFingerprint[Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-merge"]], {"Valid", "GrowthExponent", "Hash"}]
```

<!-- => <|"Valid" -> True, "GrowthExponent" -> 1.22, "Hash" -> "WAR-BF-0415770eab629179"|> -->

---

The registry's lookup-table cheat returns `Range[Length[list]]` without ever calling the comparator, and is exposed at zero intercepted comparisons with `"Valid" -> False`:

```wl
KeyTake[BehavioralFingerprint[Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-lookupcheat"]], {"Valid", "GrowthExponent", "Hash"}]
```

<!-- => <|"Valid" -> False, "GrowthExponent" -> 0., "Hash" -> "WAR-BF-24cc7228de3ed28f"|> -->

## Scope

Any function of the form `impl[list, compare]` can be fingerprinted, not just registry implementations; here the kernel <code>[Sort]()</code> runs with an explicit ordering function:

```wl
KeyTake[BehavioralFingerprint[Function[{list, compare}, Sort[list, compare]]], {"Valid", "GrowthExponent", "Hash"}]
```

<!-- => <|"Valid" -> True, "GrowthExponent" -> 1.21, "Hash" -> "WAR-BF-…"|> -->

---

The `"Counts"` field records intercepted comparisons for every family and size; a deterministic family such as `"Sorted"` is run once per size:

```wl
counts = BehavioralFingerprint[Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-insertion"]]["Counts"];
counts["Sorted"]
```

<!-- => <|64 -> 63, 256 -> 255, 1024 -> 1023|> -->

A randomized family is run once per pinned seed and records per-seed counts:

```wl
counts["Random"]
```

<!-- => <|64 -> <|0 -> 1033, 1 -> 982, 2 -> 1099, 3 -> 963, 4 -> 988|>, 256 -> <|0 -> 16218, …|>, 1024 -> <|0 -> 264794, …|>|> -->

## Properties and Relations

Generator seeds are pinned, so fingerprinting the same implementation twice gives identical hashes:

```wl
BehavioralFingerprint[Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-merge"]]["Hash"] ===
 BehavioralFingerprint[Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-merge"]]["Hash"]
```

<!-- => True -->

---

First-pivot quicksort betrays its quadratic worst case on the `"Sorted"` family, at $n(n-1)$ comparisons, because each partition pass compares every remaining element with the pivot twice:

```wl
BehavioralFingerprint[Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-quickfirst"]]["Counts"]["Sorted"]
```

<!-- => <|64 -> 4032, 256 -> 65280, 1024 -> 1047552|> -->

---

Equal fingerprints mean indistinguishable at this battery, never identity: <code>[BehavioralClassify]()</code> keeps both names in a single behavioral class rather than merging them:

```wl
With[{merge = Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-merge"]},
 BehavioralClassify[<|"merge" -> merge, "merge again" -> Function[{list, compare}, merge[list, compare]]|>]]
```

<!-- => {<|"Members" -> {"merge", "merge again"}, "Hash" -> "WAR-BF-0415770eab629179", "Battery" -> "ComparisonSorting-v1", "GrowthExponent" -> 1.22|>} -->

## Possible Issues

The argument is not validated: an object that is not a sorting implementation produces the all-zero fingerprint (the same hash as the lookup-table cheat) with `"Valid" -> False`:

```wl
KeyTake[BehavioralFingerprint["not an implementation"], {"Valid", "GrowthExponent", "Hash"}]
```

<!-- => <|"Valid" -> False, "GrowthExponent" -> 0., "Hash" -> "WAR-BF-24cc7228de3ed28f"|> -->

---

With any other argument count, the input is returned unevaluated:

```wl
BehavioralFingerprint[]
```

<!-- => BehavioralFingerprint[] -->
