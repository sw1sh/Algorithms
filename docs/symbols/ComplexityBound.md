---
Template: Symbol
Name: ComplexityBound
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/ComplexityBound
Keywords: [complexity, asymptotic, big O, upper bound]
SeeAlso: [ComplexityBoundQ, ComplexityCompare, ComplexityExponent, ComplexityConsistency]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BenchmarkingAnAlgorithm]
---

## Usage

<code>[ComplexityBound]()[*expr*]</code> represents an asymptotic upper bound *expr* in formal symbols, displayed as $O(expr)$.

## Details & Options

- <code>[ComplexityBound]()</code> is inert: it never evaluates its contents, and displays as $O(expr)$.
- The bound expression must be written in formal symbols (\[FormalN], \[FormalM], …), never session symbols: a session symbol would capture whatever value it happens to hold, and the built-in `O` is series big-O, which evaluates with an error outside `Series`.
- Bounds are compared asymptotically with <code>[ComplexityCompare]()</code> and summarized by <code>[ComplexityExponent]()</code>.
- In registry records, a complexity claim is a <code>[ComplexityBound]()</code> together with its qualifiers: the cost measure, the machine model, and the case (worst, average, amortized). A bare bound without qualifiers is not a comparable claim.

## Basic Examples

The comparison-count bound of merge sort:

```wl
ComplexityBound[\[FormalN] Log[\[FormalN]]]
```

<!-- => O(n log n), displayed with formal symbols -->

---

A well-formed bound uses only formal symbols:

```wl
ComplexityBoundQ[ComplexityBound[\[FormalN]^2]]
```

<!-- => True -->

## Scope

Bounds in several formal symbols are represented but not compared:

```wl
ComplexityBound[\[FormalM] + \[FormalN] Log[\[FormalN]]]
```

<!-- => O(m + n log n) -->

---

Constant bounds are represented with no variables at all:

```wl
ComplexityBound[1]
```

<!-- => O(1) -->

## Possible Issues

A bound over session symbols is rejected by <code>[ComplexityBoundQ]()</code>:

```wl
ComplexityBoundQ[ComplexityBound[n^2]]
```

<!-- => False -->
