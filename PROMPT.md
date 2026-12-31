# Work queue

- CSLib bridge: complexity claims that point to checked proofs. The Lean project,
  the models of the two sorts, their proofs and the checked environments are in
  projects/cslib-algorithms of WolframInstitute/TypeTheoryBridge; the sorts, their
  entries and the test against Lean's comparisons are here. Done: the exports are
  checked again in TypeTheory, WAR-I-insertion-cslib and WAR-I-merge-cslib are
  proved to match CSLib's sorts (a model of each is), and CSLib's own sorts have
  entries, WAR-I-insertion-lean and WAR-I-merge-lean. Next, each step waiting for
  the one before:
  1. an evidence field on claims, naming the proof's asset, its SHA-256 and the
     ImplementationHash of the program it is about, and `AlgorithmEquivalence`
     answering `True` for "Refinement" only with such a certificate, for the program
     as it is now; it needs the first release of TypeTheoryBridge, whose assets
     have fixed addresses
  2. the lower bound Ceiling[Log2[n!]], the largest import
  3. the reference pages, and a tutorial in TypeTheoryBridge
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
- a sorting battery whose sizes are not all powers of two: ComparisonSorting-v1
  gives WAR-I-merge and WAR-I-merge-cslib one fingerprint, although they make
  different comparisons from three elements on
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
- harvest AxQM (github.com/Axiomatic-AI/AxQM, Apache-2.0 + database-rights
  grant) as an AlgorithmSource: its bench/manifest.json is 1,019 fingerprinted
  Lean statements over Nielsen & Chuang; link tasks whose modules name an
  algorithm we hold (Shor, Grover, Deutsch, QFT, teleportation, CSS codes) to
  the NamedAlgorithm entities as a "FormalStatements" property carrying the
  declaration, module and task fingerprint; harvest from a regime branch, not
  main, and record its "no CI" status as provenance
