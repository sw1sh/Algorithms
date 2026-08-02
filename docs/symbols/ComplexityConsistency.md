---
Template: Symbol
Name: ComplexityConsistency
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/ComplexityConsistency
Keywords: [complexity, benchmarking, scaling, empirical validation, generator ladder]
SeeAlso: [ComplexityBound, ComplexityBoundQ, ComplexityCompare, ComplexityExponent]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[ComplexityConsistency]()[*f*, *generator*, *sizes*, *claim*]</code> measures *f* on *generator*[*n*] over the given *sizes*, fits the growth exponent of the timing curve, and compares it with the claimed <code>[ComplexityBound]()</code>, giving the measured exponent with its uncertainty and a consistency verdict.

## Details & Options

- For each size $n$, <code>[ComplexityConsistency]()</code> benchmarks `f[generator[n]]` with <code>[AlgorithmBenchmark]()</code> (12 measurement batches after one warmup) and takes the median per-evaluation time in seconds.
- The measured exponent is the least-squares slope of log time against log size; its standard error is reported when more than two sizes are given, and is `Missing["TooFewSizes"]` for exactly two sizes.
- The claimed exponent is <code>[ComplexityExponent]()[*claim*]</code>.
- The verdict `"Consistent"` is `True` when the absolute difference between the measured and claimed exponents is at most the tolerance plus twice the slope standard error, `False` when it exceeds that slack, and `Indeterminate` when the claimed exponent is not numeric.
- The result is an association with the following fields:

| field | value |
|---|---|
| <code>"MeasuredExponent"</code> | fitted slope of log time against log size, rounded to 0.01 |
| <code>"ExponentStandardError"</code> | standard error of the slope, or `Missing["TooFewSizes"]` |
| <code>"ClaimedExponent"</code> | <code>[ComplexityExponent]()</code> of the claim |
| <code>"Claim"</code> | the claimed <code>[ComplexityBound]()</code> |
| <code>"Consistent"</code> | `True`, `False` or `Indeterminate` |
| <code>"Sizes"</code> | the instance sizes measured |
| <code>"MedianSeconds"</code> | median per-evaluation seconds for each size |
| <code>"Basis"</code> | always `"GeneratorLadder"` |
| <code>"Machine"</code> | the machine identity from <code>[MachineProfile]()</code> |

- The basis is always a generator ladder: scaling exponents are only statistically meaningful along a ladder of growing instances produced by one generator, never on frozen heterogeneous instances.
- If any size fails to measure, the result is `<|"Consistent" -> Indeterminate, "Reason" -> "MeasurementFailed"|>`.
- The claim must pass <code>[ComplexityBoundQ]()</code>; otherwise <code>[ComplexityConsistency]()</code> returns unevaluated.
- The following options can be given:

| option | default | effect |
|---|---|---|
| <code>"Tolerance"</code> | <code>0.35</code> | allowed absolute difference between the measured and claimed exponents, on top of twice the slope standard error; logarithmic factors blur the slope by about 0.15 at moderate sizes |
| <code>TimeConstraint</code> | <code>30</code> | time limit in seconds for a single evaluation during benchmarking |

## Basic Examples

Define an implementation doing quadratic work in the length of its input list:

```wl
Needs["Wolfram`Algorithms`"]
quadratic = Function[list, Total[Outer[Times, list, list], 2]];
```

Its measured scaling on a ladder of `Range` instances is consistent with a quadratic claim:

```wl
ComplexityConsistency[quadratic, Range, {200, 400, 800}, ComplexityBound[\[FormalN]^2]]
```

<!-- => <|"MeasuredExponent" -> 1.87, "ExponentStandardError" -> 0.01, "ClaimedExponent" -> 2, "Claim" -> ComplexityBound[\[FormalN]^2], "Consistent" -> True, "Sizes" -> {200, 400, 800}, "MedianSeconds" -> <|200 -> 0.000033, 400 -> 0.00012, 800 -> 0.00044|>, "Basis" -> "GeneratorLadder", "Machine" -> "WAR-M-..."|> (timings and machine id vary) -->

---

A linear claim for the same implementation is flagged as inconsistent:

```wl
ComplexityConsistency[quadratic, Range, {200, 400, 800}, ComplexityBound[\[FormalN]]]
```

<!-- => <|"MeasuredExponent" -> 1.86, "ExponentStandardError" -> 0.02, "ClaimedExponent" -> 1, "Claim" -> ComplexityBound[\[FormalN]], "Consistent" -> False, ...|> -->

## Scope

Define an implementation doing quadratic work in the length of its input list:

```wl
quadratic = Function[list, Total[Outer[Times, list, list], 2]];
```

With exactly two sizes the slope has no standard error:

```wl
ComplexityConsistency[quadratic, Range, {400, 800}, ComplexityBound[\[FormalN]^2]]
```

<!-- => <|"MeasuredExponent" -> 1.9, "ExponentStandardError" -> Missing["TooFewSizes"], "ClaimedExponent" -> 2, ..., "Consistent" -> True, ...|> -->

## Options

### "Tolerance"

Define an implementation doing quadratic work in the length of its input list:

```wl
quadratic = Function[list, Total[Outer[Times, list, list], 2]];
```

A stricter tolerance rejects a measured exponent the default would accept:

```wl
ComplexityConsistency[quadratic, Range, {200, 400, 800}, ComplexityBound[\[FormalN]^2], "Tolerance" -> 0.05]
```

<!-- => <|"MeasuredExponent" -> 1.88, "ExponentStandardError" -> 0.03, "ClaimedExponent" -> 2, ..., "Consistent" -> False, ...|> -->

## Possible Issues

When each evaluation is too fast, dispatch overhead dominates the timings and the fitted exponent reflects the harness rather than the algorithm:

```wl
ComplexityConsistency[Total, Range, {200, 400, 800}, ComplexityBound[\[FormalN]]]
```

<!-- => <|"MeasuredExponent" -> 0.33, "ExponentStandardError" -> 0.06, "ClaimedExponent" -> 1, ..., "Consistent" -> False, ...|> (Total on these sizes runs in well under a microsecond) -->

---

Define an implementation doing quadratic work in the length of its input list:

```wl
quadratic = Function[list, Total[Outer[Times, list, list], 2]];
```

A claim with no finite polynomial exponent gives an `Indeterminate` verdict:

```wl
ComplexityConsistency[quadratic, Range, {200, 400, 800}, ComplexityBound[2^\[FormalN]]]
```

<!-- => <|"MeasuredExponent" -> 1.86, "ExponentStandardError" -> 0.03, "ClaimedExponent" -> Indeterminate, ..., "Consistent" -> Indeterminate, ...|> -->

---

A claim that fails <code>[ComplexityBoundQ]()</code> leaves <code>[ComplexityConsistency]()</code> unevaluated:

```wl
ComplexityConsistency[Total, Range, {100, 200}, ComplexityBound[n]]
```

<!-- => ComplexityConsistency[Total, Range, {100, 200}, ComplexityBound[n]] (unevaluated) -->
