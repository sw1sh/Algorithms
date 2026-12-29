---
Template: Symbol
Name: ComplexityConsistency
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/ComplexityConsistency
Keywords: [complexity, benchmarking, scaling, empirical validation, generator ladder]
SeeAlso: [ComplexityBound, ComplexityBoundQ, ComplexityCompare, ComplexityExponent]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BenchmarkingAnAlgorithm]
---

## Usage

<code>[ComplexityConsistency]()[*f*, *generator*, *sizes*, *claim*]</code> measures *f* on *generator*[*n*] over the given *sizes*, fits the growth exponent of the timing curve, and compares it with the claimed <code>[ComplexityBound]()</code>, giving the measured exponent with its uncertainty and a consistency verdict.

## Details & Options

- For each size $n$, <code>[ComplexityConsistency]()</code> benchmarks `f[generator[n]]` with <code>[AlgorithmBenchmark]()</code> (12 measurement batches after one warmup) and takes the median per-evaluation time, a <code>[Quantity]()</code> in seconds.
- The measured exponent is the least-squares slope of log time against log size; the medians are divided by one second before the logarithms are taken, so the exponent, its standard error and the tolerance are all dimensionless. Its standard error is reported when more than two sizes are given, and is `Missing["TooFewSizes"]` for exactly two sizes.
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
| <code>"MedianTime"</code> | median per-evaluation time for each size |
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
quadratic = Function[list, Total[Outer[Times, list, list], 2]];
```

Its measured scaling on a ladder of `Range` instances is consistent with a quadratic claim:

```wl
ComplexityConsistency[quadratic, Range, {200, 400, 800}, ComplexityBound[\[FormalN]^2]]
```

<!-- => <|"MeasuredExponent" -> 1.88, "ExponentStandardError" -> 0.04, "ClaimedExponent" -> 2, "Claim" -> ComplexityBound[\[FormalN]^2], "Consistent" -> True, "Sizes" -> {200, 400, 800}, "MedianTime" -> <|200 -> Quantity[0.0000324870, "Seconds"], 400 -> Quantity[0.000113521, "Seconds"], 800 -> Quantity[0.00044025, "Seconds"]|>, "Basis" -> "GeneratorLadder", "Machine" -> "WAR-M-d432d060eaab72e5"|> (timings and machine id vary) -->

A linear claim for the same implementation is flagged as inconsistent:

```wl
ComplexityConsistency[quadratic, Range, {200, 400, 800}, ComplexityBound[\[FormalN]]]
```

<!-- => <|"MeasuredExponent" -> 1.86, "ExponentStandardError" -> 0.01, "ClaimedExponent" -> 1, "Claim" -> ComplexityBound[\[FormalN]], "Consistent" -> False, …|> -->

## Scope

Define an implementation doing quadratic work in the length of its input list:

```wl
quadratic = Function[list, Total[Outer[Times, list, list], 2]];
```

The per-size medians the fit was taken over are times, one for each measured size:

```wl
ComplexityConsistency[quadratic, Range, {200, 400, 800}, ComplexityBound[\[FormalN]^2]]["MedianTime"]
```

<!-- => <|200 -> Quantity[0.0000330247, "Seconds"], 400 -> Quantity[0.000115875, "Seconds"], 800 -> Quantity[0.000432643, "Seconds"]|> (timings vary) -->

With exactly two sizes the slope has no standard error:

```wl
ComplexityConsistency[quadratic, Range, {400, 800}, ComplexityBound[\[FormalN]^2]]
```

<!-- => <|"MeasuredExponent" -> 1.9, "ExponentStandardError" -> Missing["TooFewSizes"], "ClaimedExponent" -> 2, …, "Consistent" -> True, "Sizes" -> {400, 800}, "MedianTime" -> <|400 -> Quantity[0.000114547, "Seconds"], 800 -> Quantity[0.000426167, "Seconds"]|>, …|> -->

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

<!-- => <|"MeasuredExponent" -> 1.87, "ExponentStandardError" -> 0.02, "ClaimedExponent" -> 2, …, "Consistent" -> False, …|> -->

## Possible Issues

When each evaluation is too fast, dispatch overhead dominates the timings and the fitted exponent reflects the harness rather than the algorithm:

```wl
ComplexityConsistency[Total, Range, {200, 400, 800}, ComplexityBound[\[FormalN]]]
```

<!-- => <|"MeasuredExponent" -> 0.37, "ExponentStandardError" -> 0.04, "ClaimedExponent" -> 1, …, "Consistent" -> False, "Sizes" -> {200, 400, 800}, "MedianTime" -> <|200 -> Quantity[2.862*^-7, "Seconds"], 400 -> Quantity[3.530*^-7, "Seconds"], 800 -> Quantity[4.773*^-7, "Seconds"]|>, …|> (Total on these sizes runs in well under a microsecond) -->

---

Define an implementation doing quadratic work in the length of its input list:

```wl
quadratic = Function[list, Total[Outer[Times, list, list], 2]];
```

A claim with no finite polynomial exponent gives an `Indeterminate` verdict:

```wl
ComplexityConsistency[quadratic, Range, {200, 400, 800}, ComplexityBound[2^\[FormalN]]]
```

<!-- => <|"MeasuredExponent" -> 1.85, "ExponentStandardError" -> 0.02, "ClaimedExponent" -> Indeterminate, …, "Consistent" -> Indeterminate, …|> -->

---

A claim that fails <code>[ComplexityBoundQ]()</code> leaves <code>[ComplexityConsistency]()</code> unevaluated:

```wl
ComplexityConsistency[Total, Range, {100, 200}, ComplexityBound[n]]
```

<!-- => ComplexityConsistency[Total, Range, {100, 200}, ComplexityBound[n]] (unevaluated) -->
