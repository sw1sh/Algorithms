# Working in this repository

Guidance for any AI agent or automated contributor working in this repository.
This file is tool-neutral: plain Markdown any agent (or human) can read. It is
not specific to one vendor's CLI.

## What this is

The **Wolfram Algorithm Repository** (`Wolfram/Algorithms` paclet): a computable
repository of algorithms — problems as primary keys, implementations as
content-addressed artifacts, behavioral fingerprints as the identity mechanism,
full-distribution measurements with machine profiles and calibration, and a
quantum-advantage ledger in which "advantage" is derived at query time, never
stored.

The design rationale lives in `docs/` and is binding until superseded:
[DESIGN.md](docs/DESIGN.md) (architecture and phasing), [PRIOR-ART.md](docs/PRIOR-ART.md)
(what every predecessor got wrong), [QUANTUM-ADVANTAGE.md](docs/QUANTUM-ADVANTAGE.md)
(the ledger), [REVIEW.md](docs/REVIEW.md) (the adversarial review that reshaped all
three). When code and design docs disagree, say so in the commit message and
update the doc — design notes drift from implementations unless every claim is
re-grounded.

## One taxonomy, N trees

`Algorithms/Kernel/`, `Algorithms/Tests/` and the sections of the guide
`docs/guides/WolframAlgorithms.md` share the same component areas:

```
Complexity  Fingerprints  Machines  Measurements  QuantumAdvantage
Registry  Remote  Selection
```

`$WolframAlgorithmsComponents` is derived from the `Kernel/` subdirectories;
`Algorithms/Tests/GeneralParameters.wlt` checks that every test directory is one
of them and that the guide has a section for each and lists every exported
symbol. Do not hand-maintain a component list anywhere.

## House rules (each one is a survival lesson; see the design docs for why)

- **StructuredPackageFormat**: one umbrella context `` Wolfram`Algorithms` ``,
  one `PackageInitialize` call in `Kernel/Algorithms.wl`; every file uses the
  four sections `PackageExported` / `PackageScoped` / `UsageMessages` /
  `Function Definitions`. A file is picked up simply by living under `Kernel/`.
- **Prefer unevaluated; reserve `Failure` for a failed attempt.** Out-of-scope
  input matches nothing and returns unevaluated — no catch-all clauses. Tests
  pin the scope boundary with `MatchQ[f[bad], _f]`.
- **Check System collisions before naming an export**:
  `` Names["System`" <> name] =!= {} `` (this repo already lost `MachineID` that way).
- **Identifiers are immutable, never reused, never renumbered.** Stores are
  append-only; entries are superseded, never deleted.
- **Dimensional values are `Quantity`, dimensionless values are plain, and a
  field name never repeats its unit.** Timings are `QuantityArray[…, "Seconds"]`;
  stored records are v2 and v1 records are upgraded at read time, never
  rewritten. The rulebook is [docs/dev/units.md](docs/dev/units.md).
- **Machine-dependent data is machine-generated** — never hand-author a timing,
  a hardware fact, or a status. Full distributions, never a mean.
- **Never time across a language bridge** (~0.8 ms/round-trip): external
  implementations self-time in-process and return finished numbers.
- **Equal fingerprints ⇒ one `BehavioralClass`, never an auto-merge.** Deep
  recursion on adversarial battery instances is data, not an error.
- **Advantage is derived at query time.** No function may store an advantage
  verdict; `QuantumAdvantageStatus` results carry `AsOf` and are recomputed.
- **Verify facts in the target kernel, never from memory** — `$Version`-sensitive
  claims (method availability, symbol existence) go stale.

## Skills

Skills live in **`.agent-skills/`** (git-tracked, vendor-neutral). Claude Code
auto-discovers skills under `.claude/skills/`; to get that convenience without
committing a vendor path, symlink locally (not committed):
`ln -s ../.agent-skills .claude/skills`.

| Skill | Job |
| --- | --- |
| `add-algorithm-entry` | Take a problem from research report to registered problem + implementations + fingerprints + measurements + claims |
| `quantum-advantage-entry` | Register a claim/refutation/assumption in the ledger with tiered admission and the missingness vocabulary |

### Adding an entry (the pipeline)

0. **Research** → `docs/research/<Component>/<Topic>.md` (sources, prior
   implementations, complexity claims with citations, encoding candidates).
1. **Problem record** → skill `add-algorithm-entry`: legislated `InputEncoding`,
   executable `VerificationPredicate`, `MachineModel` + `CostMeasure`.
2. **Implementations** honoring the problem's instrumentation contract, each
   content-hashed, `Provenance` marked (`HandWritten` / `Imported` /
   `LLMGenerated` / `Synthesized`).
3. **Fingerprint + measure** → battery run, `ComplexityConsistency` against
   every `TimeComplexity` claim, records stored.
4. **Document** → a page under `docs/symbols/` (or `docs/Tutorials/`) following
   [docs/dev/doc-guidelines.md](docs/dev/doc-guidelines.md), listed in the guide,
   built with `scripts/build_docs.wls`.
5. Update `PROMPT.md` if the queue changed.

## Toolchain the skills assume

- **A Wolfram kernel + `wolframscript`** — run tests with
  `wolframscript -f scripts/run_tests.wls [pattern]`.
- **The Wolfram MCP server** (`WolframLanguageEvaluator`) for authoring-time
  verification. Caution: MCP sessions share one kernel — `Needs` is a no-op
  after the first load, so **verify paclet changes in a fresh subkernel**
  (`LaunchKernels[1]` + `ParallelEvaluate`) or a fresh `wolframscript` run.
- **PacletPage** (`WolframInstitute/PacletPage`, 0.4.6 or later) builds the
  documentation with MarkdownToNotebook and publishes the paclet resource and its
  documentation site. `scripts/pacletpage.wl` holds the options,
  `scripts/build_docs.wls` builds, `scripts/release.wls --dry-run` checks a
  release and `scripts/release.wls` publishes it. Do not write another build or
  publish script, and never edit published pages: fix the markdown or the tool.
- **Sibling paclets**: `WolframInstitute/PrimeIntellect` (remote batch provider;
  consume via `RemoteBatchSubmissionEnvironment["PrimeIntellect", <||>]`, its
  provider declares `ArrayJobs -> False` so sweeps chunk into single jobs) and
  `Wolfram/QuantumFramework` (depend, don't vendor; the stable surface is
  `QuantumCircuitOperator` properties, `IBMJobSubmit`/`IBMJob`, and the
  `IBMQuantumPlatform` calibration endpoints).

## Long jobs from an agent harness

Judge work by artifacts, not exit status. Time-box every probe — a probe
running far past its expected time is a broken probe, not hard work. Never
`pkill -f` (it kills your own shell); use `pkill -x WolframKernel`.
