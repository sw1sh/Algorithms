---
Template: Symbol
Name: ComplexityBoundQ
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/ComplexityBoundQ
Keywords: [complexity, asymptotic bound, validation, predicate]
SeeAlso: [ComplexityBound, ComplexityCompare, ComplexityExponent, ComplexityConsistency]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[ComplexityBoundQ]()[*expr*]</code> gives `True` if *expr* is a <code>[ComplexityBound]()</code> whose variables are all formal symbols, and `False` otherwise.

## Details & Options

- A well-formed bound is written entirely in formal symbols (\[FormalN], \[FormalM], …): <code>[ComplexityBoundQ]()</code> gives `False` for a bound containing session symbols, which would capture whatever values they happen to hold.
- Protected built-in symbols such as `E` or `Log` appearing inside the bound expression are not counted as variables.
- <code>[ComplexityBoundQ]()</code> gives `False` for any expression that is not a <code>[ComplexityBound]()</code>.
- <code>[ComplexityBoundQ]()</code> is the validation gate of the complexity functions: <code>[ComplexityCompare]()</code>, <code>[ComplexityExponent]()</code> and <code>[ComplexityConsistency]()</code> accept only bounds that pass it, and otherwise return unevaluated.

## Basic Examples

A bound written in formal symbols is well-formed:

```wl
Needs["Wolfram`Algorithms`"]
ComplexityBoundQ[ComplexityBound[\[FormalN]^2]]
```

<!-- => True -->

---

A bound over session symbols is not:

```wl
ComplexityBoundQ[ComplexityBound[n^2]]
```

<!-- => False -->

## Scope

Bounds in several formal symbols are well-formed:

```wl
ComplexityBoundQ[ComplexityBound[\[FormalM] \[FormalN] Log[\[FormalN]]]]
```

<!-- => True -->

---

Constant bounds have no variables to check:

```wl
ComplexityBoundQ[ComplexityBound[1]]
```

<!-- => True -->

---

Any expression that is not a <code>[ComplexityBound]()</code> gives `False`:

```wl
ComplexityBoundQ[\[FormalN]^2]
```

<!-- => False -->

## Properties and Relations

Functions that consume bounds require <code>[ComplexityBoundQ]()</code>; with an invalid bound, <code>[ComplexityCompare]()</code> returns unevaluated:

```wl
ComplexityCompare[ComplexityBound[n^2], ComplexityBound[\[FormalN]]]
```

<!-- => ComplexityCompare[ComplexityBound[n^2], ComplexityBound[\[FormalN]]] (unevaluated, displayed with O(...) formatting) -->
