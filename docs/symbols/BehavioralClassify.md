---
Template: Symbol
Name: BehavioralClassify
Context: Wolfram`Algorithms`
ContextPath: [Wolfram`Algorithms`PackageScope`]
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/BehavioralClassify
Keywords: [behavioral class, behavioral equivalence, operation counts, instance battery, sorting]
SeeAlso: [BehavioralFingerprint, AlgorithmEquivalence, ImplementationHash, AlgorithmSearch]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BehavioralFingerprints, TheAggregatedPriorArt]
---

## Usage

<code>[BehavioralClassify]()[*implementations*]</code> fingerprints each implementation in the association *implementations* and groups them into behavioral classes by exact count-vector agreement.

## Details & Options

- <code>[BehavioralClassify]()</code> expects an association mapping names to comparison-sorting implementations of the form `impl[list, compare]`; each is fingerprinted with <code>[BehavioralFingerprint]()</code> over the versioned instance battery.
- The result is a list of behavioral classes, one for each distinct fingerprint hash.
- Each class is an association with the keys `"Members"`, `"Hash"`, `"Battery"` and `"GrowthExponent"`.
- Implementations fall in the same class exactly when their fingerprint hashes agree, i.e. when their comparison-count vectors are identical across every family, size and seed of the battery.
- A shared class means the members are indistinguishable at this battery, never that they are the same algorithm: members keep their distinct names, and classes are never merged automatically.
- A class does not record validity: an implementation whose battery outputs fail verification still forms a class, and its `"Valid" -> False` shows only in its <code>[BehavioralFingerprint]()</code>.
- The registered sorting implementations used below are functions held in `` Wolfram`Algorithms`PackageScope`registryImplementation ``, keyed by identifier.
- For input that is not an association, <code>[BehavioralClassify]()</code> returns unevaluated.

## Basic Examples

Three registered sorts and the lookup-table cheat each form their own behavioral class:

```wl
BehavioralClassify[<|
  "insertion" -> Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-insertion"],
  "merge" -> Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-merge"],
  "quickfirst" -> Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-quickfirst"],
  "lookup-cheat" -> Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-lookupcheat"]|>]
```

<!-- => {<|"Members" -> {"insertion"}, "Hash" -> "WAR-BF-4bb7cfcc49584ab1", "Battery" -> "ComparisonSorting-v1", "GrowthExponent" -> 2.02|>, <|"Members" -> {"merge"}, "Hash" -> "WAR-BF-0415770eab629179", "Battery" -> "ComparisonSorting-v1", "GrowthExponent" -> 1.22|>, <|"Members" -> {"quickfirst"}, "Hash" -> "WAR-BF-eb3f71a0e2a41566", "Battery" -> "ComparisonSorting-v1", "GrowthExponent" -> 1.25|>, <|"Members" -> {"lookup-cheat"}, "Hash" -> "WAR-BF-24cc7228de3ed28f", "Battery" -> "ComparisonSorting-v1", "GrowthExponent" -> 0.|>} -->

## Scope

Behaviorally different implementations of the same problem separate into distinct classes; here insertion sort is classified against the kernel <code>[Sort]()</code>:

```wl
BehavioralClassify[<|
  "insertion" -> Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-insertion"],
  "builtin" -> Function[{list, compare}, Sort[list, compare]]|>]
```

<!-- => {<|"Members" -> {"insertion"}, "Hash" -> "WAR-BF-4bb7cfcc49584ab1", "Battery" -> "ComparisonSorting-v1", "GrowthExponent" -> 2.02|>, <|"Members" -> {"builtin"}, "Hash" -> "WAR-BF-…", "Battery" -> "ComparisonSorting-v1", "GrowthExponent" -> 1.21|>} -->

## Properties and Relations

Textually different implementations with equal fingerprints form one class with both names as members; they are indistinguishable at this battery, not identical:

```wl
With[{merge = Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-merge"]},
 BehavioralClassify[<|"merge" -> merge, "merge again" -> Function[{list, compare}, merge[list, compare]]|>]]
```

<!-- => {<|"Members" -> {"merge", "merge again"}, "Hash" -> "WAR-BF-0415770eab629179", "Battery" -> "ComparisonSorting-v1", "GrowthExponent" -> 1.22|>} -->

---

A class hash is its members' <code>[BehavioralFingerprint]()</code> hash:

```wl
First[BehavioralClassify[<|"merge" -> Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-merge"]|>]]["Hash"] ===
 BehavioralFingerprint[Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-merge"]]["Hash"]
```

<!-- => True -->

## Possible Issues

The lookup-table cheat's class shows its zero growth exponent but not its invalidity:

```wl
BehavioralClassify[<|"lookup-cheat" -> Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-lookupcheat"]|>]
```

<!-- => {<|"Members" -> {"lookup-cheat"}, "Hash" -> "WAR-BF-24cc7228de3ed28f", "Battery" -> "ComparisonSorting-v1", "GrowthExponent" -> 0.|>} -->

Validity is recorded on the fingerprint, not the class:

```wl
BehavioralFingerprint[Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-lookupcheat"]]["Valid"]
```

<!-- => False -->

---

Input that is not an association is returned unevaluated:

```wl
BehavioralClassify[{1, 2, 3}]
```

<!-- => BehavioralClassify[{1, 2, 3}] -->
