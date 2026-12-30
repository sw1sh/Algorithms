module

public import Cslib.Algorithms.Lean.Query.Sort.Insertion.Lemmas
public import Cslib.Algorithms.Lean.Query.Sort.Merge.Defs

/-! # The CSLib theorems the registry cites

Each `example` repeats, in full, the statement of a theorem a complexity claim of the registry
points to. The build fails when CSLib changes one of them. `Audit.lean` prints the axioms the
theorems use, and `export.sh` writes them out for a second kernel to check.
-/

open Cslib.Query

/-- Insertion sort makes at most `n ^ 2` comparisons on lists of length at most `n`, whatever the
comparisons answer. -/
example {α : Type} : UpperBound (insertionSort (α := α)) List.length (fun n => n ^ 2) :=
  insertionSort_upperBound
