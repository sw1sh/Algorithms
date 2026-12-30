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

| Theorem | Statement |
| --- | --- |
| `Cslib.Query.insertionSort_upperBound` | CSLib's insertion sort makes at most n² comparisons on a list of at most n elements |

## Checked by a second kernel

On 2026-12-30 the export of `insertionSort_upperBound` was checked again by the kernel of
[TypeTheory](https://github.com/WolframInstitute/TypeTheory) 0.102.0, imported with
[LeanLink](https://github.com/WolframInstitute/LeanLink) 1.4.2.

- Two separate builds gave the same export, SHA-256
  `53765080af57e48804aafac5a462bf3a7761594a7031cb66404ef7af2425bd23`.
- All 2,372 declarations check, 1,016 theorems among them, and none is taken on trust. The theorem
  uses the axioms Lean reports: `propext`, `Classical.choice` and `Quot.sound`.
- LeanLink's default import trusts five operations on number literals (`Nat.mod`, `Nat.div`,
  `Nat.land`, `Nat.shiftRight`, `Nat.gcd`). The check was run without them.
- The same proof is refused for the bounds n and 0, and both bounds are proved false.

## What it covers

The theorem is about CSLib's own insertion sort, which inserts each element into the sorted rest of
the list. The registry's `WAR-I-insertion` works in a different order and makes different
comparisons on the same input, so the theorem does not cover it.

`WAR-I-insertion-cslib` and `WAR-I-merge-cslib` are written to make CSLib's comparisons in CSLib's
order. `Comparisons.lean` prints the comparisons CSLib's two sorts make on 396 inputs, and
`Algorithms/Tests/Registry/CSLibSorts.wlt` checks that the two implementations make the same ones:

```
lake env lean --run Comparisons.lean > ../../Algorithms/Tests/Registry/CSLibSorts.json
```

That is a test, not a proof that the programs match. No claim of the registry cites a theorem yet.
