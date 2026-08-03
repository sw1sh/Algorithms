# Work queue

- prior-art aggregation follow-ups:
  - clean the Wikidata class-tree noise (non-algorithms arriving via subclass
    chains from Q8366, e.g. football formations) with an exclusion list in
    scripts/build_prior_art.wls, then raise the NamedAlgorithm test floor
  - harvest the >9,800 GAMS software modules attached to leaf classes
    (kind: Implementation; the tree is already in)
  - resolve the 3 DADS slug collisions (b-tree/r-tree/omega families) with a
    disambiguation policy in the generator
  - refresh cadence: re-run harvesters + build_prior_art.wls quarterly;
    sources carry Retrieved dates
- expand the mini-registry toward ~20 problems across the two v0 domains
  (sorting battery variants; sparse/dense linear solve instance families with
  generator ladders — never frozen instances)
- wire `MachineCeilings` results into `AlgorithmSelect` explanations
- first findings to produce and write up (docs/DESIGN.md §8 order):
  1. platform × method availability matrix (Pardiso already fails on
     macOS-ARM64 with `LinearSolve::nolib` — captured, needs the Linux column)
  2. `Method -> Automatic` vs measured-winner disagreement rate
  3. Krylov/direct crossover on the generator ladder
- Linux QL3 runner: cgroups isolation + RAPL/NVML energy fields
- WXF + lossy-JSON dump spec (v0 blocker per docs/DESIGN.md §8)
- MCP endpoint with query logging
