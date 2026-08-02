---
Template: Symbol
Name: ComplexityCompare
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/ComplexityCompare
Keywords: [complexity, asymptotic comparison, big O, ordering]
SeeAlso: [ComplexityBound, ComplexityBoundQ, ComplexityExponent, ComplexityConsistency]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[ComplexityCompare]()[*a*, *b*]</code> compares two single-variable <code>[ComplexityBound]()</code> objects asymptotically, giving `"Less"`, `"Equal"`, `"Greater"` or `"Undetermined"`.

## Details & Options

- The result is one of the strings `"Less"`, `"Equal"`, `"Greater"` or `"Undetermined"`.
- Comparison is asymptotic as the formal variable tends to infinity, established with `AsymptoticLessEqual` in both directions; constant factors are ignored, so bounds differing only by a constant factor compare `"Equal"`.
- A single-variable bound may be written in any formal symbol; the variable is canonically renamed before comparison, so a bound in \[FormalM] compares against one in \[FormalN]. Bounds in several formal variables give `"Undetermined"`.
- Each direction of the comparison is limited to 10 seconds; a comparison that cannot be decided in time gives `"Undetermined"`.
- Both arguments must pass <code>[ComplexityBoundQ]()</code>; otherwise <code>[ComplexityCompare]()</code> returns unevaluated.
- Two bounds with the same <code>[ComplexityExponent]()</code> can still compare strictly, since the comparison sees logarithmic factors that the exponent ignores.

## Basic Examples

The bound of merge sort grows more slowly than a quadratic bound:

```wl
Needs["Wolfram`Algorithms`"]
ComplexityCompare[ComplexityBound[\[FormalN] Log[\[FormalN]]], ComplexityBound[\[FormalN]^2]]
```

<!-- => "Less" -->

---

Constant factors do not affect the comparison:

```wl
ComplexityCompare[ComplexityBound[2 \[FormalN]^2], ComplexityBound[\[FormalN]^2]]
```

<!-- => "Equal" -->

## Scope

Reversing the arguments reverses the verdict:

```wl
ComplexityCompare[ComplexityBound[\[FormalN]^2], ComplexityBound[\[FormalN] Log[\[FormalN]]]]
```

<!-- => "Greater" -->

---

Logarithmic factors are ranked, even though they do not change the growth exponent:

```wl
ComplexityCompare[ComplexityBound[\[FormalN] Log[\[FormalN]]], ComplexityBound[\[FormalN]]]
```

<!-- => "Greater" -->

---

An exponential bound dominates every polynomial one:

```wl
ComplexityCompare[ComplexityBound[2^\[FormalN]], ComplexityBound[\[FormalN]^100]]
```

<!-- => "Greater" -->

---

Constant bounds compare against growing ones:

```wl
ComplexityCompare[ComplexityBound[1], ComplexityBound[Log[\[FormalN]]]]
```

<!-- => "Less" -->

## Possible Issues

Bounds in several formal variables are out of scope for comparison:

```wl
ComplexityCompare[ComplexityBound[\[FormalM] \[FormalN]], ComplexityBound[\[FormalN]]]
```

<!-- => "Undetermined" -->

---

Single-variable bounds in different formal symbols are canonically renamed and compared:

```wl
ComplexityCompare[ComplexityBound[\[FormalM]^2], ComplexityBound[\[FormalN]^2]]
```

<!-- => "Equal" -->

---

An argument that fails <code>[ComplexityBoundQ]()</code> leaves <code>[ComplexityCompare]()</code> unevaluated:

```wl
ComplexityCompare[ComplexityBound[n^2], ComplexityBound[\[FormalN]]]
```

<!-- => ComplexityCompare[ComplexityBound[n^2], ComplexityBound[\[FormalN]]] (unevaluated) -->
