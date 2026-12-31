module

public import Cslib.Algorithms.Lean.Query.Sort.Insertion.Lemmas
public import Cslib.Algorithms.Lean.Query.Sort.Merge.Lemmas

/-! # The CSLib theorems the registry cites

Each `example` repeats, in full, the statement of a theorem a complexity claim of the registry
points to. The build fails when CSLib changes one of them. `Audit.lean` prints the axioms the
theorems use, and `export.sh` writes them out for a second kernel to check.
-/

open Cslib.Query

variable {α : Type}

/-- Insertion sort makes at most `n ^ 2` comparisons on lists of length at most `n`, whatever the
comparisons answer. -/
example : UpperBound (insertionSort (α := α)) List.length (fun n => n ^ 2) :=
  insertionSort_upperBound

/-- Insertion sort makes at most `n * (n - 1) / 2` comparisons. -/
example (oracle : {ι : Type} → LEQuery α ι → ι) (xs : List α) :
    (insertionSort xs).countQueries oracle ≤ xs.length * (xs.length - 1) / 2 :=
  insertionSort_countQueries_le oracle xs

/-- The output of insertion sort is a permutation of the input, sorted for a total order. -/
example : IsSort (insertionSort (α := α)) := insertionSort_isSort

/-- Merge sort makes at most `n * ⌈log₂ n⌉` comparisons on lists of length at most `n`, whatever
the comparisons answer. -/
example : UpperBound (mergeSort (α := α)) List.length (fun n => n * Nat.clog 2 n) :=
  mergeSort_upperBound

/-- The output of merge sort is a permutation of the input, sorted for a total order. -/
example : IsSort (mergeSort (α := α)) := mergeSort_isSort
