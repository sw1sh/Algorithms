---
Template: Symbol
Name: AlgorithmEquivalence
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/AlgorithmEquivalence
Keywords: [equivalence, extensional, witness, refutation, certificate]
SeeAlso: [AlgorithmData, AlgorithmSearch, BehavioralFingerprint, BehavioralClassify, ImplementationHash]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BehavioralFingerprints]
---

## Usage

<code>[AlgorithmEquivalence]()[$id_1$, $id_2$, *relation*]</code> gives an association with the `"Result"` and its evidence for comparing the registered implementations $id_1$ and $id_2$ under the named equivalence *relation*.

## Details & Options

- The `"Result"` is `True`, `False` or `Indeterminate`, and the `"Evidence"` field records what the result rests on; an equivalence verdict is always a graded claim with evidence, never a bare boolean.
- The named relations are `"Extensional"`, `"Operational"`, `"Refinement"` and `"Rewrite"`.
- `"Extensional"` runs both implementations over the versioned instance battery used by <code>[BehavioralFingerprint]()</code>; the first disagreement gives `"Result" -> False` with a `"Witness"` recording the instance family, the size and the two outputs.
- `True` is never returned for `"Extensional"`: extensional equivalence is undecidable, so agreement on the whole battery gives `Indeterminate` with the battery name as evidence; battery agreement is not identity.
- `"Operational"`, `"Refinement"` and `"Rewrite"` are certificate-based relations; supplying a certificate is planned, and without one they give `Indeterminate` with a note.
- For `"Extensional"`, both identifiers must name registered implementations; other identifiers leave the expression unevaluated.

## Basic Examples

A lookup-table cheat that returns `Range` without comparing is refuted extensionally, with a witnessed `False`:

```wl
AlgorithmEquivalence["WAR-I-merge", "WAR-I-lookupcheat", "Extensional"]["Result"]
```

<!-- => False -->

---

The witness names the battery instance on which the two implementations disagree:

```wl
KeyTake[
	AlgorithmEquivalence["WAR-I-merge", "WAR-I-lookupcheat", "Extensional"]["Evidence"]["Witness"],
	{"Family", "Size"}
]
```

<!-- => <|"Family" -> "FewUnique", "Size" -> 64|> -->

---

Insertion sort and merge sort agree on the whole battery, which gives `Indeterminate` with the battery as evidence, never `True`:

```wl
AlgorithmEquivalence["WAR-I-insertion", "WAR-I-merge", "Extensional"]
```

<!-- => <|"Result" -> Indeterminate, "Relation" -> "Extensional", "Evidence" -> <|"AgreedOnBattery" -> "ComparisonSorting-v1", "Note" -> "extensional equivalence is undecidable; battery agreement is not identity"|>|> -->

## Scope

Merge sort and first-pivot quicksort also agree on the battery despite their different operation counts:

```wl
AlgorithmEquivalence["WAR-I-merge", "WAR-I-quickfirst", "Extensional"]
```

<!-- => <|"Result" -> Indeterminate, "Relation" -> "Extensional", "Evidence" -> <|"AgreedOnBattery" -> "ComparisonSorting-v1", "Note" -> "extensional equivalence is undecidable; battery agreement is not identity"|>|> -->

---

A certificate-based relation gives `Indeterminate` until a certificate is supplied:

```wl
AlgorithmEquivalence["WAR-I-merge", "WAR-I-quickfirst", "Operational"]
```

<!-- => <|"Result" -> Indeterminate, "Relation" -> "Operational", "Evidence" -> <|"Note" -> "certificate-based relation; supply a certificate (planned, v2)"|>|> -->

---

The same holds for `"Refinement"` and `"Rewrite"`:

```wl
AlgorithmEquivalence["WAR-I-merge", "WAR-I-builtin", "Refinement"]
```

<!-- => <|"Result" -> Indeterminate, "Relation" -> "Refinement", "Evidence" -> <|"Note" -> "certificate-based relation; supply a certificate (planned, v2)"|>|> -->

## Properties and Relations

A refutation witness carries the full outputs of both implementations alongside the instance family and size:

```wl
Keys[AlgorithmEquivalence["WAR-I-merge", "WAR-I-lookupcheat", "Extensional"]["Evidence"]["Witness"]]
```

<!-- => {"Family", "Size", "Outputs"} -->

## Possible Issues

For `"Extensional"`, an identifier that is not a registered implementation leaves the expression unevaluated:

```wl
AlgorithmEquivalence["WAR-I-merge", "nope", "Extensional"]
```

<!-- => AlgorithmEquivalence["WAR-I-merge", "nope", "Extensional"], unevaluated -->
