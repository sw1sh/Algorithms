---
Template: Symbol
Name: ComplexityExponent
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/ComplexityExponent
Keywords: [complexity, growth exponent, polynomial degree, asymptotics]
SeeAlso: [ComplexityBound, ComplexityBoundQ, ComplexityCompare, ComplexityConsistency]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [ProfilingAcrossMachines]
---

## Usage

<code>[ComplexityExponent]()[*bound*]</code> gives the polynomial growth exponent of a single-variable <code>[ComplexityBound]()</code>, or `Indeterminate` when no numeric exponent exists.

## Details & Options

- The exponent is the limit of $\log f(n) / \log n$ as $n \to \infty$ for a bound $O(f(n))$.
- Logarithmic factors do not affect the exponent: any polylogarithmic factor is invisible to it.
- Exponents need not be integers: fractional exponents such as $1/2$ are returned exactly.
- Constant and purely polylogarithmic bounds have exponent $0$.
- Superpolynomial bounds, such as exponential ones, have no finite exponent and give `Indeterminate`.
- The limit computation is bounded to 10 seconds; a limit that cannot be found in time gives `Indeterminate`.
- The argument must pass <code>[ComplexityBoundQ]()</code>; otherwise <code>[ComplexityExponent]()</code> returns unevaluated.
- <code>[ComplexityConsistency]()</code> compares this claimed exponent with the exponent measured from a timing ladder.

## Basic Examples

The growth exponent of a cubic bound:

```wl
ComplexityExponent[ComplexityBound[\[FormalN]^3]]
```

<!-- => 3 -->

---

Logarithmic factors are invisible to the exponent:

```wl
ComplexityExponent[ComplexityBound[\[FormalN]^2 Log[\[FormalN]]]]
```

<!-- => 2 -->

## Scope

Exponents can be fractional:

```wl
ComplexityExponent[ComplexityBound[Sqrt[\[FormalN]]]]
```

<!-- => 1/2 -->

---

A constant bound has exponent zero:

```wl
ComplexityExponent[ComplexityBound[1]]
```

<!-- => 0 -->

---

So does a purely logarithmic bound:

```wl
ComplexityExponent[ComplexityBound[Log[\[FormalN]]]]
```

<!-- => 0 -->

## Properties and Relations

Two bounds can share an exponent yet differ asymptotically; the exponent of the merge-sort bound is the same as that of a linear bound:

```wl
ComplexityExponent[ComplexityBound[\[FormalN] Log[\[FormalN]]]]
```

<!-- => 1 -->

---

<code>[ComplexityCompare]()</code> still ranks the two bounds strictly:

```wl
ComplexityCompare[ComplexityBound[\[FormalN] Log[\[FormalN]]], ComplexityBound[\[FormalN]]]
```

<!-- => "Greater" -->

## Possible Issues

An exponential bound has no finite polynomial exponent:

```wl
ComplexityExponent[ComplexityBound[2^\[FormalN]]]
```

<!-- => Indeterminate -->

---

A bound that fails <code>[ComplexityBoundQ]()</code> leaves <code>[ComplexityExponent]()</code> unevaluated:

```wl
ComplexityExponent[ComplexityBound[n^2]]
```

<!-- => ComplexityExponent[ComplexityBound[n^2]] (unevaluated) -->
