import Cslib.Algorithms.Lean.Query.Sort.Insertion.Defs
import Cslib.Algorithms.Lean.Query.Sort.Merge.Defs

/- Prints, as JSON, the comparisons CSLib's two query sorts make on fixed inputs:
     lake build && lake env lean --run Comparisons.lean > ../../Algorithms/Tests/Registry/CSLibSorts.json
   An element is a key with its position in the input, compared by key alone, so that the comparisons
   and the output show which of two equal keys was used. -/

open Cslib Cslib.Query

abbrev Item := Nat × Nat

/-- Answers a comparison by key and records the two positions. -/
def answer : {ι : Type} → LEQuery Item ι → StateM (Array (Nat × Nat)) ι
  | _, .le a b => do
    modify (·.push (a.2, b.2))
    return decide (a.1 ≤ b.1)

def oracle : {ι : Type} → LEQuery Item ι → ι := LEQuery.oracleOf fun a b => decide (a.1 ≤ b.1)

def pairs (a : Array (Nat × Nat)) : String :=
  ",".intercalate (a.toList.map fun (x, y) => s!"[{x},{y}]")

def numbers (l : List Nat) : String := ",".intercalate (l.map toString)

/-- The comparisons and the output of one sort. Fails if CSLib's `countQueries` disagrees. -/
def record (sort : List Item → FreeM (LEQuery Item) (List Item)) (keys : List Nat) : IO String := do
  let items := keys.zipIdx 1
  let (sorted, log) := ((sort items).liftM answer).run #[]
  unless log.size == (sort items).countQueries oracle do
    throw <| IO.userError s!"countQueries disagrees on {keys}"
  return s!"\{\"Comparisons\":[{pairs log}],\"Output\":[{numbers (sorted.map Prod.snd)}]}"

/-- All lists of length `n` over the keys `1` to `k`. -/
def lists (k : Nat) : Nat → List (List Nat)
  | 0 => [[]]
  | n + 1 => (lists k n).flatMap fun l => (List.range k).map fun x => (x + 1) :: l

/-- A fixed list of `n` keys below `k`, from a linear congruential generator. -/
def scattered (n k seed : Nat) : List Nat :=
  ((List.range n).foldl (fun (s, l) _ => let t := (1103515245 * s + 12345) % 2147483648; (t, (t / 65536) % k :: l))
    (seed, [])).2

/-- Every list of up to five elements over three keys, then longer ones: sorted, reversed,
scattered, and scattered with many equal keys. -/
def inputs : List (List Nat) :=
  (List.range 6).flatMap (lists 3) ++
  [6, 7, 8, 9, 15, 16, 17, 33].flatMap fun n =>
    [List.range n, (List.range n).reverse, scattered n 1000 n, scattered n 4 n]

def main : IO Unit := do
  let rows ← inputs.mapM fun keys => do
    return s!"\{\"Input\":[{numbers keys}],\"Insertion\":{← record insertionSort keys},\"Merge\":{← record mergeSort keys}}"
  IO.println s!"[\n{",\n".intercalate rows}\n]"
