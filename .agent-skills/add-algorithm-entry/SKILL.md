---
name: add-algorithm-entry
description: Take an algorithmic problem from a research report to a registered Wolfram/Algorithms entry - problem record with legislated encoding, contract-honoring implementations, behavioral fingerprints, measurements, and complexity claims. Use when adding a problem, algorithm, or implementation to the registry.
---

# Add an algorithm entry

The pipeline is problem-first. Never start from an algorithm name; start from
the computational problem, because the problem is the primary key and every
prior repository that keyed on algorithms ossified (docs/PRIOR-ART.md §2 rule 5).

## 0. Preconditions

- A research report exists at `docs/research/<Component>/<Topic>.md` covering:
  sources, known algorithms with complexity claims *and their qualifiers*
  (machine model, cost measure, case), candidate input encodings, existing
  implementations elsewhere. If it does not exist, write it first — but
  re-verify every `$Version`-sensitive claim in the target kernel; research
  reports are not trusted.
- Load the paclet in a **fresh subkernel** (`LaunchKernels[1]` +
  `ParallelEvaluate[PacletDirectoryLoad[...]; Needs["Wolfram`Algorithms`"]; ...]`)
  — MCP sessions share one kernel and `Needs` is a no-op after the first load.

## 1. Problem record (`WAR-P-…`)

Mint the next sequential id — never reuse, never renumber. Required fields
(see `Kernel/Registry/Registry.wl` for live examples):

- `VerificationPredicate` — executable, decides correctness of (input, output).
  It may return `"NotConverged"` for approximate methods.
- `InputEncoding` — a **legislated** canonical encoding id (`WAR-ENC-…`).
  Pin every semantic detail: numeric type, ordering, tie-breaking. TSPLIB's
  ambiguous rounding caused decades of silent incomparability; do not repeat it.
- `MachineModel` + `CostMeasure` — the counted abstract operation is what
  survives hardware generations; wall-clock rots.
- `Taxonomy`, `Completeness` (`"Stub" | "Characterized" | "Comprehensive"`),
  `Status`.

## 2. Instrumentation contract

If the problem's cost measure is countable (comparisons, relaxations, probes),
define the contract implementations must honor — e.g. sorting's
`SortingComparator-v1`: `impl[list, compare]` performs **every** element
comparison through `compare`. The contract is what makes fingerprints and
operation counts meaningful; an implementation that bypasses it is `Provenance`
-marked and excluded from fingerprint classes.

## 3. Implementations (`WAR-I-…`)

- Content-hash via `ImplementationHash[HoldComplete[body]]`.
- Mark `Provenance`: `HandWritten | Imported | LLMGenerated | Synthesized`.
- Keep one deliberately wrong-but-test-passing implementation per problem class
  where feasible (the sorting registry keeps a lookup-table cheat) — it is the
  standing demonstration that tests verify the problem, not the algorithm.
- Style: prefer-unevaluated error doctrine; a reader must see at a glance that
  the reference implementation is correct — honest code that does less beats
  clever code wrong in a corner case.

## 4. Claims

Complexity claims are `ComplexityBound[...]` over **formal symbols** with
qualifiers (`CostMeasure`, `Case`, `Amortized`, `Randomized`) and a `Rank`.
Never a bare string, never session symbols (`System`O` is series big-O and
will throw `Series::ivar`).

## 5. Fingerprint + measure (the gates)

Run in a fresh subkernel; all four must pass before the entry ships:

1. `BehavioralFingerprint[impl]` — `Valid -> True`, and the fingerprint lands
   in the expected `BehavioralClass` (or founds a new one — never auto-merge).
2. `AlgorithmEquivalence[a, b, "Extensional"]` against each sibling — a
   witnessed `False` against a claimed-equivalent sibling is a stop-the-line
   finding.
3. `ComplexityConsistency[impl, generator, sizes, claim]` for every
   `TimeComplexity` claim — `Consistent -> False` means the claim or the
   implementation is wrong; find out which before shipping.
4. `AlgorithmBenchmark[..., "Store" -> True]` on the generator ladder — full
   distributions, `Status` captured (`NotConverged` and platform failures like
   `LinearSolve::nolib` are *data*, store them).

## 6. Tests + docs + tracker

- Add/extend the component `.wlt` (VerificationTest, kebab-case TestID; pin the
  scope boundary: `MatchQ[f[bad], _f]`).
- `wolframscript -f scripts/run_tests.wls <Component>` must be green.
- Markdown page under `docs/symbols/`, listed in `docs/guides/WolframAlgorithms.md`
  (Template: Symbol frontmatter; real outputs pasted as `<!-- => ... -->`
  hints — a wrong hint is worse than none).
- `wolframscript -f scripts/build_docs.wls <PageName>` must report no failed,
  unevaluated or message-bearing page.
