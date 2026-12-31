import Cslib.Algorithms.Lean.Query.Sort.Insertion.Lemmas
import Cslib.Algorithms.Lean.Query.Sort.Merge.Lemmas

/- Run with `lake env lean Audit.lean`. It is not a `module`, so that it sees the proofs. -/

#check @Cslib.Query.insertionSort_upperBound
#print axioms Cslib.Query.insertionSort_upperBound
#check @Cslib.Query.insertionSort_countQueries_le
#print axioms Cslib.Query.insertionSort_countQueries_le
#check @Cslib.Query.insertionSort_isSort
#print axioms Cslib.Query.insertionSort_isSort
#check @Cslib.Query.mergeSort_upperBound
#print axioms Cslib.Query.mergeSort_upperBound
#check @Cslib.Query.mergeSort_isSort
#print axioms Cslib.Query.mergeSort_isSort
