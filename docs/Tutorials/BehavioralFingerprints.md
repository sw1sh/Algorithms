---
Template: TechNote
Name: BehavioralFingerprints
Title: Behavioral Fingerprints
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/tutorial/BehavioralFingerprints
Keywords: [behavioral fingerprint, algorithm identity, operation counts, behavioral class, algorithm equivalence, instance battery]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BenchmarkingAnAlgorithm, TheQuantumAdvantageLedger]
---

A correctness test decides whether an output solves a problem; it says nothing about how the output was produced. The Wolfram Algorithm Repository therefore never asks a test suite to certify that an implementation implements a particular algorithm. It ships a cheap, mechanical instrument instead: <code>[BehavioralFingerprint]()</code> runs an implementation over a versioned instance battery with an instrumented comparator and records how many abstract operations it performs, and where. Equal fingerprints group implementations into a behavioral class (indistinguishable at this battery) and never assert identity; distinct fingerprints are a recorded separation. This note shows why the instrument is needed, what a fingerprint contains, and how the three-valued semantics of <code>[AlgorithmEquivalence]()</code> keep the repository honest about what it can and cannot decide.

## Tests Verify the Problem, Not the Algorithm

In the repository the problem is the primary key, and every problem record carries an executable verification predicate that decides whether an output is correct for a given input. For comparison sorting, an output is correct when it is ordered and is a permutation of the input.

Load the paclet and get the comparison-sorting problem record, whose verification predicate is an executable function:

```wl
Needs["Wolfram`Algorithms`"]
AlgorithmData["WAR-P-000001"]
```

<!-- => <|"Type" -> "Problem", "Label" -> "Comparison sorting", "VerificationPredicate" -> Function[...], "MachineModel" -> "WordRAM", "CostMeasure" -> "Comparisons", "Parameters" -> <|"n" -> "ElementCount"|>, "InputEncoding" -> "WAR-ENC-List-v1", "Taxonomy" -> {"Sorting", "Comparison"}, "Completeness" -> "Characterized", "Status" -> "Active"|> -->

---

The predicate accepts a correctly sorted permutation:

```wl
verify = AlgorithmData["WAR-P-000001", "VerificationPredicate"];
input = BlockRandom[RandomSample[Range[20]], RandomSeeding -> 0];
verify[input, Sort[input]]
```

<!-- => True -->

---

Here is a cheat. It ignores its input and its comparator entirely and returns a precomputed answer; on any instance that is a permutation of `Range[n]`, that answer happens to be correct.

A lookup table that never looks at its input passes the same test:

```wl
lookupCheat = Function[{list, compare}, Range[Length[list]]];
verify[input, lookupCheat[input, LessEqual]]
```

<!-- => True -->

---

It passes one hundred randomized sorting tests on permutation instances without performing a single comparison:

```wl
AllTrue[
	Table[BlockRandom[RandomSample[Range[64]], RandomSeeding -> seed], {seed, 0, 99}],
	verify[#, lookupCheat[#, LessEqual]] &
]
```

<!-- => True -->

---

The registry keeps exactly this cheat as a standing demonstration, deliberately attributed to no algorithm:

```wl
AlgorithmData["WAR-I-lookupcheat"]
```

<!-- => <|"Type" -> "Implementation", "Algorithm" -> Missing["Cheat"], "Problem" -> "WAR-P-000001", "Language" -> "WolframLanguage", "Contract" -> "SortingComparator-v1", "Provenance" -> "HandWritten", "Notes" -> "deliberate lookup-table cheat kept as the standing fingerprint demonstration"|> -->

No amount of testing on permutation instances distinguishes the cheat from a real sort; the test verifies the problem. Telling implementations apart takes an instrument that watches what they do, not just what they return.

## Fingerprinting an Implementation

A comparison-sorting implementation follows the contract `impl[list, compare]`, where `compare[a, b]` gives `True` when *a* is ordered no later than *b*, and the implementation performs all its element comparisons through *compare*. <code>[BehavioralFingerprint]()</code> injects a counting comparator and runs the implementation over a battery of instance families (random permutations, sorted and reverse-sorted input, duplicate-heavy lists, sawtooth and organ-pipe shapes) at pinned sizes and generator seeds. The battery is versioned: counts are comparable only within one battery, and the battery name travels inside every fingerprint.

Shrink the battery to small sizes and two seeds so that every fingerprint in this note runs in a fraction of a second, and rename it so nothing computed here is mistaken for a fingerprint at the shipped `ComparisonSorting-v1` battery, which uses sizes 64, 256 and 1024 with five seeds:

```wl
Wolfram`Algorithms`PackageScope`$sortingBattery["Name"] = "ComparisonSorting-v1-tutorial";
Wolfram`Algorithms`PackageScope`$sortingBattery["Sizes"] = {16, 64, 256};
Wolfram`Algorithms`PackageScope`$sortingBattery["Seeds"] = {0, 1};
KeyTake[Wolfram`Algorithms`PackageScope`$sortingBattery, {"Name", "Sizes", "Seeds"}]
```

<!-- => <|"Name" -> "ComparisonSorting-v1-tutorial", "Sizes" -> {16, 64, 256}, "Seeds" -> {0, 1}|> -->

---

Define an insertion sort that performs every element comparison through *compare*:

```wl
insertionSort = Function[{list, compare},
	Module[{values = list, current, position},
		Do[
			current = values[[i]];
			position = i;
			While[position > 1 && ! compare[values[[position - 1]], current],
				values[[position]] = values[[position - 1]];
				position--
			];
			values[[position]] = current,
			{i, 2, Length[values]}
		];
		values
	]
];
```

---

Define a top-down merge sort under the same contract:

```wl
mergeSort = Function[{list, compare},
	Module[{merge, sort},
		merge = Function[{left, right},
			Module[{result = {}, l = left, r = right},
				While[l =!= {} && r =!= {},
					If[compare[First[l], First[r]],
						AppendTo[result, First[l]]; l = Rest[l],
						AppendTo[result, First[r]]; r = Rest[r]
					]
				];
				Join[result, l, r]
			]
		];
		sort = Function[values,
			If[Length[values] <= 1, values,
				With[{half = Floor[Length[values] / 2]},
					merge[sort[Take[values, half]], sort[Drop[values, half]]]
				]
			]
		];
		sort[list]
	]
];
```

---

Define a quicksort that always picks the first element as its pivot:

```wl
quickFirst = Function[{list, compare},
	Module[{sort},
		sort = Function[values,
			If[Length[values] <= 1, values,
				With[{pivot = First[values], rest = Rest[values]},
					Join[
						sort[Select[rest, compare[#, pivot] &]],
						{pivot},
						sort[Select[rest, ! compare[#, pivot] &]]
					]
				]
			]
		];
		sort[list]
	]
];
```

---

Fingerprint the insertion sort; besides the per-family counts, the record carries the battery name, output validity, a growth exponent fitted on the `"Random"` family and a hash of the whole count vector:

```wl
insertionFingerprint = BehavioralFingerprint[insertionSort];
KeyDrop[insertionFingerprint, "Counts"]
```

<!-- => <|"Battery" -> "ComparisonSorting-v1-tutorial", "Valid" -> True, "GrowthExponent" -> 2.01, "Hash" -> "WAR-BF-a856bf1043d69ccd"|> -->

---

On already sorted input, insertion sort performs exactly $n - 1$ comparisons; its adaptivity is visible in the count vector:

```wl
insertionFingerprint["Counts"]["Sorted"]
```

<!-- => <|16 -> 15, 64 -> 63, 256 -> 255|> -->

---

Randomized families record one count per pinned generator seed, close to the expected $n^2/4$ comparisons on random permutations:

```wl
insertionFingerprint["Counts"]["Random"]
```

<!-- => <|16 -> <|0 -> 60, 1 -> 66|>, 64 -> <|0 -> 1033, 1 -> 982|>, 256 -> <|0 -> 16218, 1 -> 16744|>|> -->

---

Sorted input is the first-pivot quicksort's worst case, $n(n - 1)$ comparisons here (each partition pass compares every remaining element against the pivot twice), and this characteristic pathology is part of its signature:

```wl
BehavioralFingerprint[quickFirst]["Counts"]["Sorted"]
```

<!-- => <|16 -> 240, 64 -> 4032, 256 -> 65280|> -->

---

The growth exponent alone already separates the quadratic sort from the two $n \log n$ sorts:

```wl
Map[
	BehavioralFingerprint[#]["GrowthExponent"] &,
	<|"insertion sort" -> insertionSort, "merge sort" -> mergeSort, "first-pivot quicksort" -> quickFirst|>
]
```

<!-- => <|"insertion sort" -> 2.01, "merge sort" -> 1.3, "first-pivot quicksort" -> 1.34|> -->

Merge sort and the quicksort grow similarly on random input; what separates them is the full count vector: quadratic counts on the `"Sorted"` and `"Reverse"` families for the first-pivot quicksort, flat $n \log n$ counts everywhere for merge sort. The fingerprint hash condenses the whole vector, so a difference on any family separates two implementations.

## Exposing the Cheat

A comparison sort must be able to distinguish all $n!$ input orders, so on some instance it needs at least $\log_2 n!$ comparisons. Zero comparisons everywhere is not a possible signature of anything that sorts by comparing.

The lookup table is exposed instantly, with zero intercepted comparisons, a growth exponent of 0 and failed validity on the duplicate-heavy `"FewUnique"` family, whose instances are not permutations of `Range[n]`:

```wl
cheatFingerprint = BehavioralFingerprint[lookupCheat];
KeyDrop[cheatFingerprint, "Counts"]
```

<!-- => <|"Battery" -> "ComparisonSorting-v1-tutorial", "Valid" -> False, "GrowthExponent" -> 0., "Hash" -> "WAR-BF-a91fb99c1d979678"|> -->

---

Every count on the `"Random"` family is zero, an impossible signature for a comparison sort:

```wl
cheatFingerprint["Counts"]["Random"]
```

<!-- => <|16 -> <|0 -> 0, 1 -> 0|>, 64 -> <|0 -> 0, 1 -> 0|>, 256 -> <|0 -> 0, 1 -> 0|>|> -->

A more determined cheat could memorize the pinned battery instances themselves. Against that, continuous integration draws fresh generator seeds after submission: the pinned seeds remain the citable baseline battery, while admission is decided on instances the submitter has never seen.

## Behavioral Classes, Never Identities

<code>[BehavioralClassify]()</code> fingerprints a whole association of implementations and groups them by exact count-vector agreement. Equal fingerprints put implementations into one behavioral class, read as "indistinguishable at this battery", never as "the same algorithm". Distinct fingerprints are a recorded separation. The asymmetry is deliberate: a fingerprint can refute sameness with a concrete behavioral difference, but no finite battery can prove it.

Define a cosmetically different first-pivot quicksort, with different names and spelling but the same comparison sequence:

```wl
quickFirstTidy = Function[{items, precedes},
	Module[{qs},
		qs = Function[vals,
			If[Length[vals] <= 1, vals,
				With[{pivot = First[vals], others = Rest[vals]},
					Join[
						qs[Select[others, precedes[#, pivot] &]],
						{pivot},
						qs[Select[others, ! precedes[#, pivot] &]]
					]
				]
			]
		];
		qs[items]
	]
];
```

---

Five implementations fall into four behavioral classes; the two quicksort spellings land in one class, and the cheat is separated from everything:

```wl
BehavioralClassify[<|
	"insertion" -> insertionSort,
	"merge" -> mergeSort,
	"quickfirst" -> quickFirst,
	"quickfirst tidy" -> quickFirstTidy,
	"lookup cheat" -> lookupCheat
|>]
```

<!-- => {<|"Members" -> {"insertion"}, "Hash" -> "WAR-BF-a856bf1043d69ccd", "Battery" -> "ComparisonSorting-v1-tutorial", "GrowthExponent" -> 2.01|>, <|"Members" -> {"merge"}, "Hash" -> "WAR-BF-cb5f68176fceb6bb", ..., "GrowthExponent" -> 1.3|>, <|"Members" -> {"quickfirst", "quickfirst tidy"}, "Hash" -> "WAR-BF-5488b1d210af4f77", ..., "GrowthExponent" -> 1.34|>, <|"Members" -> {"lookup cheat"}, "Hash" -> "WAR-BF-a91fb99c1d979678", ..., "GrowthExponent" -> 0.|>} -->

Membership in one class licenses a graded claim, not a merge: the two quicksort entries are trace-consistent at this battery, but a third implementation could be engineered to match their counts while computing something else internally. A shared class defends against accidental mislabeling; defending against adversarial trace simulation takes a certificate, not a larger battery.

## Equivalence Is Three-Valued

<code>[AlgorithmEquivalence]()</code> asks a sharper question about registered implementations, and it names the relation it is answering. The result is always one of `True`, `False` or `Indeterminate`, together with its evidence. For the `"Extensional"` relation (equal outputs on all inputs) the general question is undecidable, so `True` is never returned: a differing instance is a witnessed refutation, and agreement on the whole battery is recorded as `Indeterminate` with the evidence attached.

Merge sort and first-pivot quicksort agree on every battery instance, and the verdict is deliberately `Indeterminate`, because battery agreement is evidence, never identity:

```wl
AlgorithmEquivalence["WAR-I-merge", "WAR-I-quickfirst", "Extensional"]
```

<!-- => <|"Result" -> Indeterminate, "Relation" -> "Extensional", "Evidence" -> <|"AgreedOnBattery" -> "ComparisonSorting-v1-tutorial", "Note" -> "extensional equivalence is undecidable; battery agreement is not identity"|>|> -->

---

One differing instance suffices for a witnessed `False`; the registered lookup-table cheat is refuted on the first duplicate-heavy instance:

```wl
AlgorithmEquivalence["WAR-I-merge", "WAR-I-lookupcheat", "Extensional"]
```

<!-- => <|"Result" -> False, "Relation" -> "Extensional", "Evidence" -> <|"Witness" -> <|"Family" -> "FewUnique", "Size" -> 16, "Outputs" -> {{1, 1, 1, 2, 2, 2, 3, 4, 5, 5, 6, 7, 7, 7, 7, 8}, {1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16}}|>|>|> -->

---

The finer relations (operational alignment, refinement and rewrite-theoretic membership) are certificate-based, and they stay `Indeterminate` until a certificate is supplied:

```wl
AlgorithmEquivalence["WAR-I-insertion", "WAR-I-merge", "Operational"]
```

<!-- => <|"Result" -> Indeterminate, "Relation" -> "Operational", "Evidence" -> <|"Note" -> "certificate-based relation; supply a certificate (planned, v2)"|>|> -->

The three answers carry different weight by design. `False` is permanent: the witness is kept and the separation is a recorded fact. `Indeterminate` is honest ignorance with its evidence attached. `True` is reserved for relations where a certificate can actually establish it. Between tests that only verify the problem and proofs that rarely arrive, behavioral fingerprints occupy the useful middle ground: cheap enough to run on every submission, sharp enough to separate real algorithms, and modest enough never to claim more than they measured.
