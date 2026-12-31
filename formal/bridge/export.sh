#!/bin/sh
# Writes the theorems the registry cites, with everything they depend on, in Lean's export format:
#     ./export.sh [output directory]
# Run `lake build` first. The same pins give the same file, so its hash identifies the export.
set -eu
cd "$(dirname "$0")"
out="${1:-export}"
mkdir -p "$out"
sorts=Cslib.Algorithms.Lean.Query.Sort
lake env leanexport $sorts.Insertion.Lemmas -- \
  Cslib.Query.insertionSort_upperBound Cslib.Query.insertionSort_countQueries_le \
  Cslib.Query.insertionSort_isSort > "$out/insertionSort.ndjson"
lake env leanexport $sorts.Merge.Lemmas -- \
  Cslib.Query.mergeSort_upperBound Cslib.Query.mergeSort_isSort > "$out/mergeSort.ndjson"
shasum -a 256 "$out"/*.ndjson
