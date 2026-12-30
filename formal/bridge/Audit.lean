import Cslib.Algorithms.Lean.Query.Sort.Insertion.Lemmas

/- Run with `lake env lean Audit.lean`. It is not a `module`, so that it sees the proofs. -/

#check @Cslib.Query.insertionSort_upperBound
#print axioms Cslib.Query.insertionSort_upperBound
