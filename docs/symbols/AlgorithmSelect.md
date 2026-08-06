---
Template: Symbol
Name: AlgorithmSelect
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/AlgorithmSelect
Keywords: [algorithm selection, racing, method recommendation, linear solve, empirical performance]
SeeAlso: [AlgorithmBenchmark, AlgorithmData, MeasurementStore, MachineProfile]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[AlgorithmSelect]()[*problem*, {*matrix*, *rhs*}]</code> races the applicable methods for *problem* on the given instance and gives the measured winner together with its evidence.

## Details & Options

- <code>[AlgorithmSelect]()</code> measures every applicable method on the concrete instance with <code>[AlgorithmBenchmark]()</code> and recommends the method with the smallest median timing among those that succeed.
- The verdict is derived at query time from fresh measurements; it is never stored as a fact. It carries the UTC query instant under `"AsOf"` and the identity of the machine that ran the race under `"Machine"`.
- The result is an association with the following fields:

| field | contents |
|---|---|
| <code>"Problem"</code> | the problem id the race was run for |
| <code>"Recommendation"</code> | the winning method, or <code>Missing["NoViableMethod"]</code> if no method succeeded |
| <code>"Basis"</code> | how the verdict was derived, currently always <code>"Race"</code> |
| <code>"MarginOverNext"</code> | ratio of the runner-up's median timing to the winner's |
| <code>"Statuses"</code> | the per-method outcome of the race |
| <code>"Evidence"</code> | stored measurement ids, one per raced method |
| <code>"Machine"</code> | the machine identity from <code>[MachineProfile]()</code> |
| <code>"AsOf"</code> | the UTC instant the verdict was derived |

- `"MarginOverNext"` is a ratio of two medians, so it is dimensionless; with `"Explain" -> True` the per-method medians under `"Timings"` are <code>[Quantity]()</code> objects in seconds, one `"MedianTime"` per method, and a crashed method has `Missing[]` in place of one.
- Each solution is checked with the problem's registered verification predicate from <code>[AlgorithmData]()</code>; a method's status is one of `"OK"`, `"Timeout"`, `"Crash"`, `"WrongAnswer"` or `"NotConverged"`.
- A method unavailable on the current platform reports `"Crash"`; availability is recorded as data in `"Statuses"`, not raised as an error.
- Every per-method measurement is stored, and the ids under `"Evidence"` read the full records back with <code>[MeasurementStore]()</code>.
- The registered selection problem is currently `"WAR-P-000002"` (linear system solving); the raced <code>[LinearSolve]()</code> methods are `"Multifrontal"`, `"Krylov"`, `"Cholesky"` and `"Pardiso"`.
- Any other problem id, or an instance that is not a `{matrix, rhs}` pair, is returned unevaluated.
- Because every call runs a fresh race, `"MarginOverNext"` and the measured timings vary between calls.
- The following options can be given:

| option | default | effect |
|---|---|---|
| <code>"Explain"</code> | <code>False</code> | whether to include each method's median timing in the verdict |
| <code>TimeConstraint</code> | <code>30</code> | seconds allowed for each single evaluation of a raced method |

## Basic Examples

Race the applicable linear-solve methods on a small tridiagonal positive-definite system:

```wl
matrix = SparseArray[{Band[{1, 1}] -> 2., Band[{2, 1}] -> -1., Band[{1, 2}] -> -1.}, {400, 400}];
verdict = AlgorithmSelect["WAR-P-000002", {matrix, ConstantArray[1., 400]}]
```

<!-- => <|"Problem" -> "WAR-P-000002", "Recommendation" -> <|"Method" -> "Krylov"|>, "Basis" -> "Race", "MarginOverNext" -> 5.47, "Statuses" -> <|"Multifrontal" -> "OK", "Krylov" -> "OK", "Cholesky" -> "OK", "Pardiso" -> "Crash"|>, "Evidence" -> <|"Multifrontal" -> "WAR-MS-…", "Krylov" -> "WAR-MS-…", "Cholesky" -> "WAR-MS-…", "Pardiso" -> "WAR-MS-…"|>, "Machine" -> "WAR-M-d432d060eaab72e5", "AsOf" -> DateObject[…]|> -->

Method availability is part of the verdict: on this machine `"Pardiso"` reports `"Crash"`, a platform finding recorded as data:

```wl
verdict["Statuses"]
```

<!-- => <|"Multifrontal" -> "OK", "Krylov" -> "OK", "Cholesky" -> "OK", "Pardiso" -> "Crash"|> -->

The verdict is derived at query time: it carries the UTC query instant and the identity of the machine that ran the race:

```wl
KeyTake[verdict, {"Machine", "AsOf"}]
```

<!-- => <|"Machine" -> "WAR-M-d432d060eaab72e5", "AsOf" -> DateObject[{2026, 8, 6, 15, 13, 51.94}, "Instant", "Gregorian", 0.]|> -->

## Options

### "Explain"

With `"Explain" -> True`, the verdict includes each method's median timing:

```wl
matrix = SparseArray[{Band[{1, 1}] -> 2., Band[{2, 1}] -> -1., Band[{1, 2}] -> -1.}, {400, 400}];
AlgorithmSelect["WAR-P-000002", {matrix, ConstantArray[1., 400]}, "Explain" -> True]["Timings"]
```

<!-- => <|"Multifrontal" -> <|"MedianTime" -> Quantity[0.000135370, "Seconds"], "Status" -> "OK"|>, "Krylov" -> <|"MedianTime" -> Quantity[0.0000235551, "Seconds"], "Status" -> "OK"|>, "Cholesky" -> <|"MedianTime" -> Quantity[0.000131014, "Seconds"], "Status" -> "OK"|>, "Pardiso" -> <|"MedianTime" -> Missing[], "Status" -> "Crash"|>|> -->

### TimeConstraint

`TimeConstraint` limits each single evaluation of a raced method; a method that exceeds it reports `"Timeout"`:

```wl
matrix = SparseArray[{Band[{1, 1}] -> 2., Band[{2, 1}] -> -1., Band[{1, 2}] -> -1.}, {400, 400}];
AlgorithmSelect["WAR-P-000002", {matrix, ConstantArray[1., 400]}, TimeConstraint -> 10]["Recommendation"]
```

<!-- => <|"Method" -> "Krylov"|> -->

## Properties and Relations

The ids under `"Evidence"` read the full stored measurement records back with <code>[MeasurementStore]()</code>:

```wl
matrix = SparseArray[{Band[{1, 1}] -> 2., Band[{2, 1}] -> -1., Band[{1, 2}] -> -1.}, {400, 400}];
verdict = AlgorithmSelect["WAR-P-000002", {matrix, ConstantArray[1., 400]}];
MeasurementStore[First[verdict["Evidence"]]]["Metadata"]
```

<!-- => <|"Problem" -> "WAR-P-000002", "Method" -> "Multifrontal"|> -->

## Possible Issues

Only registered selection problems are raced; any other problem id is returned unevaluated:

```wl
AlgorithmSelect["WAR-P-000999", {{{2., -1.}, {-1., 2.}}, {1., 1.}}]
```

<!-- => AlgorithmSelect["WAR-P-000999", {{{2., -1.}, {-1., 2.}}, {1., 1.}}], unevaluated ("WAR-P-000999" is not registered for selection) -->

---

The instance must be a `{matrix, rhs}` pair; a bare matrix is returned unevaluated:

```wl
AlgorithmSelect["WAR-P-000002", {{2., -1.}, {-1., 2.}}]
```

<!-- => AlgorithmSelect["WAR-P-000002", {{2., -1.}, {-1., 2.}}], unevaluated -->
