#!/bin/sh
# Writes the theorems the registry cites, with everything they depend on, in Lean's export format:
#     ./export.sh [output directory]
# Run `lake build` first. The same pins give the same file, so its hash identifies the export.
set -eu
cd "$(dirname "$0")"
out="${1:-export}"
mkdir -p "$out"
lake env leanexport Cslib.Algorithms.Lean.Query.Sort.Insertion.Lemmas -- \
  Cslib.Query.insertionSort_upperBound > "$out/insertionSort_upperBound.ndjson"
shasum -a 256 "$out"/*.ndjson
