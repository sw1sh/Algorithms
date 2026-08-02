---
Template: Symbol
Name: ImplementationHash
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/ImplementationHash
Keywords: [content addressing, implementation identity, hash, canonicalizer]
SeeAlso: [AlgorithmData, AlgorithmSearch, AlgorithmEquivalence, BehavioralFingerprint]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[ImplementationHash]()[HoldComplete[*expr*]]</code> gives the content-derived implementation identifier of the held expression *expr*.

## Details & Options

- The identifier has the form `"WAR-I-"` followed by 32 hexadecimal digits of a SHA-256 hash over the serialized held expression.
- The hash also covers the canonicalizer version, so identifiers can be migrated when the canonicalizer changes.
- The current canonicalizer (`"VerbatimV0"`) hashes the expression exactly as written: renaming a local variable changes the identifier, even though the implementations behave identically.
- The serialization records full symbol names including their contexts, so the same-looking code whose symbols live in different contexts gets different identifiers; an expression built only from `System` symbols hashes the same everywhere.
- Wrapping the implementation body in `HoldComplete` keeps it from evaluating before it is hashed, so the identifier is derived from the code as written, not from its value.
- An argument with any head other than `HoldComplete` is returned unevaluated.
- Behavioral rather than textual identity is compared with <code>[BehavioralFingerprint]()</code> and <code>[AlgorithmEquivalence]()</code>.

## Basic Examples

The content-derived identifier of a comparison-sorting implementation taking a list and a comparator:

```wl
Needs["Wolfram`Algorithms`"]
ImplementationHash[HoldComplete[Sort[#1, #2] &]]
```

<!-- => "WAR-I-3ff6e0dcc51c9817764ad9999afff427" -->

---

The identifier is deterministic; hashing the same expression again gives the same identifier:

```wl
ImplementationHash[HoldComplete[Sort[#1, #2] &]] ===
	ImplementationHash[HoldComplete[Sort[#1, #2] &]]
```

<!-- => True -->

---

Any change to the body gives a different identifier:

```wl
ImplementationHash[HoldComplete[Reverse[Sort[#1, #2]] &]]
```

<!-- => "WAR-I-ca7f01c71c88261117c83015776526b6" -->

## Scope

Any held expression can be hashed, not only a function, and it is hashed unevaluated:

```wl
ImplementationHash[HoldComplete[1 + 1]]
```

<!-- => "WAR-I-91e9fade809e43e4da84d8b466d822be" -->

## Possible Issues

Under the verbatim canonicalizer, renaming a bound variable changes the identifier even though the two functions are behaviorally identical:

```wl
ImplementationHash[HoldComplete[Function[x, x + 1]]] ===
	ImplementationHash[HoldComplete[Function[y, y + 1]]]
```

<!-- => False -->

---

An argument not wrapped in `HoldComplete` is returned unevaluated, even for other holding wrappers:

```wl
ImplementationHash[Hold[1 + 1]]
```

<!-- => ImplementationHash[Hold[1 + 1]], unevaluated -->
