# The CSLib bridge

A Lean project that collects the theorems of [CSLib](https://github.com/leanprover/cslib) about
algorithms in the registry, so that a complexity claim can point to a checked proof.

`lean-toolchain`, `lakefile.toml` and `lake-manifest.json` pin Lean 4.36.0, CSLib v4.36.0 and every
package CSLib uses. Mathlib's compiled files take about 7 GB.

```
cd formal/bridge
lake exe cache get        # Mathlib, compiled
lake build                # compiles the CSLib files the bridge imports and checks the statements
lake env lean Audit.lean  # prints each theorem and the axioms it uses
./export.sh               # writes the theorems for another kernel to check, with their SHA-256
```

| Theorem, in `Cslib.Query` | Statement, for CSLib's own programs |
| --- | --- |
| `insertionSort_upperBound` | insertion sort makes at most n² comparisons on a list of at most n elements |
| `insertionSort_countQueries_le` | insertion sort makes at most n(n − 1)/2 comparisons on n elements |
| `mergeSort_upperBound` | merge sort makes at most n⌈log₂ n⌉ comparisons on a list of at most n elements |
| `insertionSort_isSort`, `mergeSort_isSort` | the output is a permutation of the input, sorted when the comparison is a total order |

## Checked by a second kernel

On 2026-12-31 the exports were checked again by the kernel of
[TypeTheory](https://github.com/WolframInstitute/TypeTheory) 0.102.0, imported with
[LeanLink](https://github.com/WolframInstitute/LeanLink) 1.4.2.

| Export | SHA-256 | Declarations |
| --- | --- | --- |
| `insertionSort.ndjson` | `64f12782962700b1ef2c7b557ed646ea4018b16cd9f663411ce09ccf20187a63` | 2,488 |
| `mergeSort.ndjson` | `e427fd71d1cf18cf0c917122b8b0ec770351b4d4b8dd598f7417b8e4acb40de5` | 4,012 |

- Two separate builds gave the same files.
- Every declaration checks and none is taken on trust. The theorems use the axioms Lean reports:
  `propext`, `Classical.choice` and `Quot.sound`.
- LeanLink's default import trusts five operations on number literals (`Nat.mod`, `Nat.div`,
  `Nat.land`, `Nat.shiftRight`, `Nat.gcd`). The checks were run without them.

## The registry's two sorts

`WAR-I-insertion-cslib` and `WAR-I-merge-cslib` are written to make CSLib's comparisons in CSLib's
order. The registry's other sorts work in another order and make other comparisons, so nothing here
covers them.

Proved in TypeTheory, for a model of each of the two programs and any comparison function:

- the output and the number of comparisons are those of CSLib's program
- the output is a permutation of the input, and is sorted when the comparison decides a total,
  transitive relation
- the comparisons are at most n(n − 1)/2, and so at most n², for insertion sort, and at most
  n⌈log₂ n⌉ for merge sort

The same proofs are refused, and the statements proved false, for wrong bounds (n and 0) and for
sorts that make one comparison more than CSLib's.

Not proved:

- That the models are the programs. They were written by reading the code: one step of a model is one
  step of a `NestWhile`, and `Fold`, `Reverse`, `Take`, `Drop`, `First`, `Rest`, `Append`, `Join`,
  `Quotient`, `If`, `!` and `&&` are read as the same operations on lists, numbers and truth values.
  The merge sort model also has a limit on its depth, the length of the list, which is never reached
  because the halves are shorter.
- Anything for a comparison function that keeps state or gives something other than `True` or
  `False`.
- Running time or the cost of list operations. The bounds count comparisons only.

For n = 0 the bound n⌈log₂ n⌉ is 0, as `Nat.clog 2 0 = 0` in Lean.

The first point is tested. `Comparisons.lean` prints the comparisons CSLib's two sorts make on 396
inputs, and `Algorithms/Tests/Registry/CSLibSorts.wlt` checks that the two implementations make the
same ones in the same order:

```
lake env lean --run Comparisons.lean > ../../Algorithms/Tests/Registry/CSLibSorts.json
```

The models and their proofs are not in this repository yet, and no claim of the registry cites a
theorem yet.
