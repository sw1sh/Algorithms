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

The theorem is about CSLib's own insertion sort, which inserts each element into the sorted rest of
the list. The registry's `WAR-I-insertion` works in a different order and makes different
comparisons on the same input, so the theorem does not cover it. No claim of the registry cites a
theorem yet.
