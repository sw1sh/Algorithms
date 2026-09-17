# Prior Art: Universal Repositories of Algorithms

**Status:** research synthesis, 2026-08. Sources: two multi-agent literature surveys (230 + 186 structured entries across 13 domains, web-verified by the research agents). The adversarial fact-check pass did not complete — see [Provenance](#provenance) before citing any specific number.

---

## 1. The landscape

Six distinct things have been tried. They fail in six different ways.

### 1.1 The curated encyclopedia
Human-written prose entries, tens to low thousands, one expert.

| Project | Era | Status | Scale | Why it stopped |
|---|---|---|---|---|
| Stony Brook Algorithm Repository (Skiena) | 1996– | stagnant | 75 problems | Link farm over other people's code; single maintainer; no execution layer |
| NIST DADS | 1998– | maintenance-only (last edit Aug 2024; founding editor still active) | 1,123 entries | One federal employee's discretionary project; the no-successor risk is a prediction, not yet the status |
| Springer *Encyclopedia of Algorithms* (Kao) | 2008–2016 | static | 630+ entries | Paywalled into invisibility; "living reference" never materialized |
| *Encyclopedia of Parallel Computing* (Padua) | 2011 | static | 1 edition | Architecture-coupled content in a frozen medium; predates GPGPU era |
| Numerical Recipes | 1986– | stagnant | 3 editions | **License**: redistribution ban → actively boycotted into ecosystem irrelevance |
| Knuth TAOCP | 1962– | maintained | 64 yrs, 1 author | Unscalable by construction; not machine-readable |

**The controlled experiment is inside NIST.** Three projects, one institution: DADS (one editor, prose, no versioning) is frozen. GAMS (one team, hand-classification, no succession) is dead. **DLMF** (editorial board, semantic markup, numbered versioned releases, public errata, succession planned after Olver's death) shipped v1.2.7 in June 2026 and is thriving. The differentiator is *an editorial board with succession plus versioned releases* — not funding, not hosting, not technology.

### 1.2 The software index
Catalog what exists, point at it.

| Project | Era | Status | Scale | Why it stopped |
|---|---|---|---|---|
| **NIST GAMS** | 1985–2010 | dead | >9,800 modules, 736-node taxonomy | Hand-classification didn't scale; indexed universe moved; no succession |
| Netlib | 1984– | maintained | 42 yrs; ~1.4B logged requests (counter frozen 2023-05) | Survived by *owning* artifacts, but ossified as a Fortran archive |
| swMATH / zbMATH Software | 2012– | maintained | ~39,500 packages (FIZ live page; earlier reports ~44.6k) | Harvested from literature — but indexes *packages*, not what they compute |
| ASCL | 1999– | thriving | — | Got its IDs indexed by NASA ADS → authors submit for selfish reasons |

GAMS is the closest ancestor of your proposal and the most important corpse. Its **taxonomy-as-primary-key inversion** — the entry is the *problem*, implementations attach to it — is correct and worth copying wholesale. Its taxonomy is still cited in TOMS papers fifteen years after the service froze. **The schema outlived the corpus.**

### 1.3 The community implementation collection

| Project | Status | Scale | Mechanism |
|---|---|---|---|
| TheAlgorithms (GitHub) | thriving | 44 repos, 223k stars | **CI as curator**: ruff, typing, executed doctests. Tiny maintainer core, huge contributor base |
| Rosetta Code | maintained | 1,351 tasks (3,100 content pages), 87 active users | Semantic MediaWiki layer → *gap analysis recruits contributors*. Zero execution → silent rot |
| cp-algorithms | thriving | 10,992 stars | Markdown in Git + external verification links |
| Arcane Algorithm Archive | maintained | — | Code included *by reference* so prose and executable can't drift |
| Wikibooks Algorithm Implementation | dead | — | Lost the contributor pool to Rosetta Code |

### 1.4 The structured algorithm database — the closest prior art

**AlgoWiki** (Moscow State University, Voevodin, with Dongarra; 2014–, dormant since ~2020) is the single most important entry in this survey. Its thesis is *exactly* yours: every algorithm has

- **Part I — machine-independent properties** (10 sections: mathematical description, computational kernel, information graph, serial/parallel complexity, locality, determinacy)
- **Part II — machine-dependent properties** (7 sections: measured scalability, hardware-counter efficiency, memory-access profile on named supercomputers)

Copy the factorization verbatim. It is validated by a decade of serious work and it is the correct schema.

**Then avoid the execution.** Result after 12 years: **29 finished articles (live count, 2026-08), 200+ perpetually "in progress", 5 active users against 73,658 registrations.** The 17-section mandatory template made one article a research project. And Part II — hand-measured on Lomonosov c. 2015 — was archaeology within five years.

**MIT Algorithm Wiki** (Thompson & Lynch, CSAIL FutureTech, 2020–) is the other close prior art: Domain → Family → Problem → Variation → Algorithm, covering 113 problem families hand-extracted from 57 textbooks and 1,137 papers (per-algorithm counts in circulation run to ~1,900 and are mutually inconsistent with the family count — treat both with care). It has **no code at all**, so every complexity claim is an unverified transcription. And its canonical host `algorithm-wiki.csail.mit.edu` refuses connections as of 2026-08 — the citations rot in place.

### 1.5 The commercial marketplace — tested twice, does not clear

| Project | Era | Outcome |
|---|---|---|
| Algorithmia | 2013–2021 | ~$38M raised, ~8–9k algorithms; acquired by DataRobot, shut down |
| Rapid / RapidAPI | 2015–2024 | $1B peak valuation, 4M developers, 40k APIs; ~82% layoffs |

Both built the technical thing — versioned algorithms, typed signatures, generated clients, composability, unified billing. Both failed at the *marketplace* layer. Causes generalize: supply is already free in open source; a network call is a permanent tax versus a local import; the long tail gets ~zero traffic so usage-based incentives evaporate; and without curated quality signals nobody puts a stranger's algorithm in production. **Algorithmia's own pivot revealed where the money was: deployment/MLOps, not discovery.**

The implication is precise. The value is *not* in hosting execution. It is in the curated knowledge layer — formal problem statements, verified correctness, complexity characterization, comparative empirical data — which Algorithmia conspicuously lacked.

### 1.6 The measurement database

| Project | Status | Scale | Note |
|---|---|---|---|
| **OpenML** | maintained, underfunded | — | (Data, Task, Flow, Run) model. **Measured its own read/write asymmetry: 1,127 papers used its data, 3.3% contributed back** |
| **Papers with Code** | **dead 2025-07-24** | 9,327 leaderboards, 79,817 paper-code links, 5,628 datasets | *Exactly your schema, for ML.* Sunset by Meta with no notice — users found 502 errors. Survives only as CC BY-SA dumps |
| SuiteSparse Matrix Collection | maintained | 30 yrs | Gold standard for instance curation. Bus factor ≈ 1. **Stores instances, zero results** |
| MIPLIB | thriving | 1,065 collection / 240 benchmark | Benchmark subset *computed by solving a MIP* over feature and performance space |
| SPEC | thriving, 38 yrs | — | Paid membership, full-time staff, adversarial mutual audit. Invalidated 2,600+ Intel results in 2024 |
| MLPerf / MLCommons | thriving | — | Owns the load generator = owns the chokepoint |
| ASlib | — | — | Primary artifact is the full algorithm × instance × outcome matrix with run statuses |

### 1.7 The success models to steal from (not algorithm repositories)

| Project | Era | Scale | The transferable idea |
|---|---|---|---|
| **OEIS** | 1964– | 397,946 entries; ~$23k/yr operating expenses (FY2024 990 — the Foundation also holds ~$3.1M net assets) | Permanent never-reused IDs; boring machine-readable record format; **search by the object itself**; lightweight fast public review; IP transferred to a 501(c)(3) in 2009 *while the founder was active* |
| **LMFDB** | 2007– | — | Canonical labels computed *from the mathematics*; invariant hashes with published collision policy; epistemic metadata (Source/Completeness/Reliability) on every dataset. Its MongoDB decade is a documented disaster |
| **ISGCI** | 1999– | 1,691 classes → **242,656 derived inclusions** | An inference engine over curated assertions gives ~100× leverage on curator effort |
| **mathlib / Isabelle AFP** | — | 400k declarations / 1,012 entries | Always-green CI makes bit-rot structurally impossible; entries are *citable publications* |
| **Software Heritage** | — | 29.2B files (live counter) | Universality by eliminating curation entirely; SWHID standardized as ISO/IEC 18670 (Apr 2025) — the identifier survives the organization |
| **FindStat** | 2011– | ~2,000 statistics | Typed signature + executable code + **precomputed behavior on a canonical enumeration** → search by behavior |

### 1.8 Omissions caught in review round 1

The systems a referee names in the first minute, absent from the survey above:

- **TPTP + CASC** — the most damaging omission. Thousands of formally-stated problems with *measured, recomputed-per-release difficulty ratings* (1.00 = open problem), solvers, and 30+ years of competition results: the closest thing to the full problem→algorithm→measurement chain actually running, since 1993.
- **SMT-LIB / SMT-COMP and the SAT Competition** — living admission policies, seeded scramblers, and machine-checkable proof certificates: existing practice for the machine-generated-flood problem (§3.4).
- **Collective Knowledge (cTuning: CK → CM → CMX → MLCommons)** — the direct prior attempt at the "unbuilt" measurement database, with its failure mode (three framework rewrites destroyed the accumulated corpus each time) and its eventual consumer: **adopted by MLCommons to power MLPerf automation** — the dependent consumer arrived, externally.
- **OpenBenchmarking.org** — 1.6M+ addressable results with hardware profiles; scale without grading, hence scientifically unusable in bulk — the cautionary complement to SPEC.
- **hwloc / likwid** — the hardware-descriptor problem is a *binding* problem, not a design-from-scratch problem.
- **Wikifunctions** (Wikimedia, 2023–) — a live attempt at a universal function/implementation repository with multi-implementation entries and community governance.
- **functions.wolfram.com** — 300,000+ mathematical formulas, machine-generated from Mathematica, frozen for ~15 years: Wolfram's own strongest evidence for both §5 theses (generation works; neglect kills).
- **CSPLib, PACE, Nix/Guix** — problem libraries and reproducible-build substrates the design should cite rather than reinvent.
- **AlphaDev / AlphaTensor / FunSearch** — the machine-generated flood, already shipping in LLVM libc++ (see §3.4).

---

### 1.9 Post-survey entrants

Scouted after the August 2026 survey closed; recorded here so the landscape stays current.

**AxQM** (Axiomatic AI, released 2026-09-03, Apache-2.0, 11 stars at scouting) — a Lean 4 proof-synthesis benchmark: 1,019 theorem statements formalizing 479 items of Nielsen & Chuang, on a Mathlib fork, with a private reference-solution library, a task dependency graph, five difficulty bands and a grading script. It is not an algorithm repository, but it is the most complete live instance of four ideas this survey filed as whitespace or as lessons, which is why it earns an entry:

| Idea in this survey | What AxQM does |
|---|---|
| Identity computed from content, never registered by name (§2 rule, §3.1) | Every task's elaborated type and the definitions beneath it are Merkle-fingerprinted; grading fails if the statement changed. The theorem being proved is content-addressed. |
| Difficulty measured, not asserted (benchmark lesson L11) | Bands derived from the reference solution's proof length — but from a *private* solution, so measured by the maintainers and not recomputable by anyone else: a half-step. |
| Hidden holdout against gaming (benchmark lesson L6) | Reference proofs held private; the `main` branch does not even contain the library, solvers clone a regime branch. |
| Record the trust base, not a verified flag (formal-methods lesson L4) | The axiom whitelist is explicit and enforced (`propext`, `Classical.choice`, `Quot.sound`); `sorryAx` anywhere in the closure fails the task; the regime used (independent vs dependency-order) must be reported. |
| Licensing settled before the first entry (§2 rule 7, gap G9) | Apache-2.0 plus an explicit grant of sui generis database rights over the task index, dependency graph, bands and fingerprints; the textbook is cited by item and page and never quoted. The CRC/MathWorld lesson applied correctly, in advance. |

And two of this survey's failure modes, present at birth: **no CI** (stated in the README) on a **patched fork of Mathlib**, which is the certificate-rot pattern of formal-methods gap G6 with the odds stacked against it; and a fourth incompatible Lean quantum foundation (after Physlib, Lean-QIT and Lean-Quantum), deepening the fragmentation that formal-methods gap G11 names. See [QUANTUM-ADVANTAGE.md §6.8](QUANTUM-ADVANTAGE.md) for what it means for the ledger's formal layer.

---

## 2. The survival rules

Extracted from the empirical pattern. In rough order of force.

1. **Governance, not technology, determines survival.** Every single-maintainer project surveyed is frozen or dead. The differentiator is an editorial board *with a written succession plan*.
2. **Own and execute the artifact; do not index it.** Every link farm rotted. Every artifact-hosting repository survived. Nothing that cannot be *run* has stayed correct.
3. **CI is the only curation mechanism that scales.** Any human step in the ingestion path becomes the throughput ceiling. Measured throughput under central human review: **~10–500 entries/year, full stop** (ACM CALGO ~16/yr across 66 years — Algorithm 1062 as of June 2026; Citizendium ~8/yr; Wolfram Function Repository ~530/yr *with a paid team*).
4. **Never make review a precondition of visibility.** Nupedia: 24 articles in 3 years behind a review gate; its unreviewed side-project became Wikipedia. Manifold Atlas: journal-grade refereeing, **215 entries in fifteen years**. OEIS: lightweight public review, **~397,000**. That is a factor of ~1,800.
5. **Make the problem the primary key, not the algorithm.** GAMS, Skiena, MIT Algorithm Wiki, Papers with Code, and Springer independently converged on this. Repositories keyed on implementations structurally cannot answer the field's central query.
6. **Express cost as abstract operation count, not time.** Independently invented three times: Knuth's MMIX (exact counts on a defined abstract machine), ISO C++'s normative bounds ("at most N log N comparisons" — checkable by instrumenting the comparator, unrotted for 30 years), Sedgewick & Wayne's doubling-ratio fitted growth exponent. **Cross-machine normalization gets you a factor of ~2 and no further** (Johnson, DIMACS TSP Challenge — still the operative number 25 years later).
7. **Licensing decides whether you become infrastructure.** Numerical Recipes had the best-loved content in the field and was boycotted into irrelevance. LEDA went commercial in 2001 and lost the community to CGAL; its 2024 free release found nothing to return to. The license decision is irreversible.
8. **Make incompleteness visible and queryable.** Rosetta Code's "which tasks lack a solution in language X" turns holes into a to-do list. AlgoWiki hid its gaps behind a heavy template and recruited nobody.
9. **Contributor incentive must be self-interested and workflow-embedded.** What worked: a citable publication (CALGO, AFP, JOSS, Bioconductor), a leaderboard placement your paper needs (Papers with Code), a side effect of something you were doing anyway (Zenodo's GitHub webhook, OpenML's scikit-learn integration). What failed: "visit a portal and fill in metadata", per-call royalties, and "it would be good for science".
10. **Corporate ownership without a succession plan is an existential risk, priced in by contributors.** Freebase (Google), MAG (Microsoft, twice), Papers with Code (Meta), DMOZ (AOL), Google Code, ProgrammableWeb (Salesforce) — every one died on the owner's schedule. The only mitigations that ever worked are structural: an independent foundation holding the content, an irrevocable open license, continuously published runtime-independent dumps.
11. **Deprecate, never delete; never renumber.** OEIS keeps 1,955 tombstoned entries pointing at their replacements. GAP's SmallGrp renumbered the order-p⁷ groups to match Magma and had to ship a permanent global compatibility flag because it silently invalidated every published citation.
12. **Don't ship Xanadu.** Your proposal couples eight requirements (formal spec + complexity + implementations + tests + instances + performance + hardware profile + unified interface). Xanadu had exactly this shape: every requirement correct, every requirement coupled, nothing shippable for 54 years, while the deliberately inferior incrementally-adoptable Web won. A repository where 90% of entries have two of eight fields is alive; one waiting for eight-of-eight is Xanadu.

---

## 3. The four hard problems nobody has solved

### 3.1 Algorithm identity

**Blass–Dershowitz–Gurevich (BSL 2009) argue — deliberately not as a theorem — that no equivalence relation captures "same algorithm"** ("We argue that no such equivalence relation exists"), via worked counterexamples, explicitly restricted to deterministic, small-step, non-interactive algorithms. The paper itself endorses the relativist resolution: "the notion of 'same algorithm' … will depend on what one intends to do with it." Is quicksort-with-median-of-three the same algorithm as quicksort-with-random-pivot? Is introsort one entry or four?

Every existing repository sidesteps this by having few enough entries that a human adjudicates case by case. At 10⁴+ entries that fails.

**What's been tried:** Gurevich's ASM capture theorem (same abstract state + same one-step transition *at a stated abstraction level*); Moschovakis's recursors; Yanofsky's transformation groups; egg's e-classes under a rewrite theory; CoqEAL/Sepref refinement relations.

**Best available attack:** all four traditions converge on the same conclusion — *"same algorithm" is only defined relative to a chosen abstraction level or rewrite theory*. So ship **several named computable equivalence relations** rather than one boolean `sameAs`: extensional (same I/O relation), operational (same transition function at level L), refinement (X refines Y), rewrite-theoretic (same e-class under versioned rule set R). Making these distinct and queryable is the strongest intellectual contribution the project could make, it is squarely in a term-rewriting language's wheelhouse, and **nobody has implemented it.** (For *formal statements* rather than algorithms, the nearest live instance is AxQM's Merkle fingerprint of each theorem's elaborated type, §1.9: content-addressed identity that grading enforces. It answers "is this the same theorem?", which is decidable, not "is this the same algorithm?", which is not.)

Corollary, and it is uncomfortable: the repository's core claim — "here are multiple implementations *of this algorithm*" — is verified nowhere today, and can only ever be a *graded* claim relative to a declared relation, never a boolean. Tests verify a property of the *problem*, not the algorithm; a lookup table passes every sorting test — though an operation-count trace exposes it instantly (0 intercepted comparisons), which is the seed of the fingerprint mechanism in DESIGN.md §1.

### 3.2 Performance-number comparability and rot

Wall-clock numbers rot in one hardware generation. Nearly all empirical performance data generated by this field between 1996 and 2015 is simply *gone*: PHiPAC's measurements, benchFFT's corpus, every ATLAS/FFTW/OSKI search, all of cTuning's crowd-tuning results, a decade of conference artifact-evaluation outputs.

**Three mechanisms exist and only three:** (a) machine-independent work metrics; (b) calibration — run a portable reference workload on the same machine and publish its timing; (c) normalization to a fixed reference configuration. All three top out around a factor of 2.

**What nobody has:** a canonical versioned database of *empirically measured machine ceilings*. Every roofline plot in the literature re-derives these inconsistently — some from vendor sheets, some from ERT, some from hand-rolled STREAM variants — and papers frequently don't say which. This is a live reproducibility failure and the cheapest valuable thing to build.

**Also unsolved:** no agreed formal definition of what an algorithm-level timing *measures*. Under frequency boost, SMT contention, cache warm/cold state, NUMA placement, and input-dependent branching, "the time to solve this instance" is not a well-defined quantity. `uops.info` could not exist until "instruction latency" was redefined as a relation over operand pairs; the analogous work at algorithm level has never been done and is a genuine publishable prerequisite.

### 3.3 Curation economics

Measured cost-per-entry spread across the survivors is roughly **1,800×**. The operative variables are review *latency* and *cost per entry* — not rigor.

A survival study of 326 biological databases found **>60% dead within 18 years**, a further 14% archived. Post-grant death is the default outcome, not the exception.

**Best available attack:** obtain rigor from *automated verification* rather than human ceremony, and split the architecture in two — an uncurated content-addressed automatically-harvested substrate (every implementation, no quality claims) plus a thin curated layer over the head of the demand distribution. Demand is extremely heavy-headed: Skiena's 1,503,135-hit access-log study (1998–99) ranked demand across his 75 pre-existing problems and found it steeply concentrated; GAMS said ~736 problem classes; MIT's Algorithm Wiki found 113 families. **A repository of 500–2,000 deeply-covered problems is fundable and finite. "All algorithms" is not.**

### 3.4 The machine-generated flood

Nobody has built a repository designed from the start to ingest machine-generated entries. When a search system can emit a valid novel algorithm per second, **admission control becomes the entire problem.**

Every existing curation model assumes scarce, human-authored, socially-vetted submissions. What has been shown: superoptimization (Massalin, STOKE, Souper) and verified synthesis (Fiat-Crypto, shipped to billions of devices) find implementations humans don't write — but only for ~10–30 instruction sequences without loops or memory, or for algebraically rigid domains. And the flood is not hypothetical: **AlphaDev's sort3/4/5 kernels were merged into LLVM libc++ in 2023** — the first change to those routines in over a decade (Nature, June 2023) — alongside AlphaTensor's matrix-multiplication schemes and FunSearch. What remains true is that nobody has synthesized a competitive *full* algorithm — loops, memory, data structures — from a specification; the machine wins so far are short straight-line kernels and search-discovered identities.

**Best available attack, and it is unexplored territory:** an automated admission policy of the form *admit iff it Pareto-improves the frontier on measured cost axes for some input regime*. This is arguably the only coherent way to define what belongs in a repository of algorithms in 2026. It requires the measurement layer to exist first — which is the argument for building that layer before the knowledge layer.

---

## 4. The whitespace

Stated precisely, because it is unusually clean:

> **No repository has ever joined the full chain: formal problem statement → complexity characterization → multiple implementations → correctness tests → benchmark instances → measured performance → hardware profile.**
>
> Every surveyed project has two or three of these six or seven. None has all. Papers with Code came closest, for ML, and is dead.

Four supporting gaps, each independently valuable:

- **No database keyed on problems × algorithms holds empirical performance data as curated, versioned, addressable scientific records.** (OpenBenchmarking, SPEC's results database, Mittelmann's site, and MLPerf all store addressable results — but none keys them to a problem/algorithm axis, and none links a measurement to a complexity claim.) Benchmark suites proper are *event*-shaped (a competition result), not *entity*-shaped (an addressable object with an ID, provenance, hardware profile, and cross-links).
- **No repository links empirical performance back to theoretical complexity claims.** "This implementation exhibits measured scaling exponent 2.3 ± 0.1 against a theoretical O(n² log n) bound under this machine model" is a stored, queryable, automatically-maintained fact *nowhere* — despite being exactly what algorithm engineering says the discipline should produce, and despite being entirely mechanizable.
- **No live, continuously-verified artifact status.** ACM badging certifies at publication time only. In the one measured corpus (LLM-for-SE papers, 2024–25), 41.7% of badged artifacts showed versioning defects within months; across EuroSys 2021–25, 161 artifacts earned Available, 136 Functional, and only 75 Results Reproduced; Collberg & Proebsting could build 32.3% of 402 ACM papers' code within 30 minutes (54% under defenders' looser counting). Debian's Reproducible Builds project — a per-package boolean recomputed on every build, publicly dashboarded — went from ~0% to ~95–96% over twelve years (96.2% for published bookworm). **Do not badge. Measure, timestamp, and display.**
- **Search by the object itself exists in several object databases — OEIS, FindStat, Hoogle/Loogle (type-directed function search), LMFDB, House of Graphs — and for algorithms nowhere.** OEIS's killer feature is that you paste your terms and it finds the entry; Hoogle finds a function from its type signature. The algorithm analogue — supply input/output pairs, a specification, or an observed empirical growth curve, and get back candidate algorithms — has never been built. It is the single most valuable unbuilt feature here.

---

## 5. Wolfram-specific findings

The Wolfram-ecosystem survey verified these against live systems. They are the most decision-relevant material in the whole study.

**The signature mistake is prose-not-data, and it recurs in every project.** `NetModel[net,"Performance"]` returns the English string *"This model achieves 75.3% top-1 and 92.2% top-5 accuracy…"* — unqueryable, unsortable, uncomparable. MathWorld has 13,593 precisely-stated entries and no API. NKS characterized thousands of simple programs and published the results as a book. Wolfram repeatedly does world-class systematic characterization and then stores it in a format no program can read.

**Wolfram's repositories are machine-*executable* but not machine-*readable*.** A Function Repository `ResourceObject` enumerates ~50 properties — but the ones that matter are advertised and then withheld: `["VerificationTests"]` and `["TestReport"]` return `Missing["NotAvailable"]` (verified live, 2026-08). The tests exist and WRI runs them continuously; they are invisible through the API.

**There is no anonymous machine-readable index of any Wolfram repository.** The human search pages load anonymously; every machine endpoint fails or 302s to OAuth. In-kernel, `ResourceSearch` has no resource-type filter and poor recall (252 hits for "a" against 3,200+ functions). The root cause is economic (cloud execution is credit-metered), not technical. A scientific repository whose index requires a login will not be cited.

**Curation cost is the binding constraint, and Wolfram has bracketed the design space from both sides.** Demonstrations: heavy human curation → 13,484 entries (reported; the current site renders no count) with ~4.5× growth deceleration. Notebook Archive: no curation → an unfindable pile. Paclet Repository: review removed → 260 distinct paclets (live `PacletFindRemote` count, 2026-08; 1,667 versions, 81 publishers) against the curated Function Repository's 3,200+. **An accidental A/B test in which curation won by ~12× on volume.** The resolution is Wolfram Community's Staff Picks pattern: open unreviewed ingestion, curators *promote* to canonical status. Curation as promotion, not admission control.

**`NDSolve` is the only pluggable algorithm framework Wolfram ever built, it works, and it was never generalized.** Method hierarchy, user extensibility, method classes, automatic selection, plug-in framework, and `MethodMonitor` for genuine runtime introspection. Meanwhile `Integrate` has *no* `Method` option at all; `LinearSolve`/`FindMinimum` offer `Method -> Automatic` with no way to ask what was chosen or why.

**38 years of algorithm-selection expertise is compiled code, not data.** The knowledge of which algorithm wins on which problem class — the most valuable asset in the company for this proposal — exists only as procedural C/WL inside the superfunctions. It cannot be queried, cited, tested, validated independently, or improved by anyone outside WRI, and no empirical basis for any automatic selection has ever been published.

**The benchmarking substrate is the weakest part of the stack.** `RepeatedTiming` returns a point estimate with no variance. `SystemBenchmark` has exactly one option and after ~20 years WRI has never published a results corpus. Worst: **there is no structured hardware descriptor.** `$SystemID = "MacOSX-ARM64"` cannot distinguish an M1 from an M4, and expresses nothing about clock, cache hierarchy, SIMD width, core heterogeneity, or GPU. Every "hardware profiling" ambition is blocked on inventing this from scratch.

**`ExampleData` is the best existing template in the ecosystem and almost nobody knows it exists.** 19 collections, 3,347 entries — including 2,338 sparse matrices each carrying 22 computable structural properties, 137 Netlib LPs, 228 network graphs — **offline, bundled, no cloud, no login.** It proves computable per-instance metadata at scale is achievable. Its gap defines the work: *a corpus of inputs with no outcomes.*

**The precedent for catastrophe is in-house.** In March 2000 CRC Press sued Wolfram Research, Stephen Wolfram personally, and Eric Weisstein; an injunction took MathWorld entirely offline from October 2000 to November 2001. Settle licensing before the first entry ships.

**Wolfram abandons repositories by neglect rather than decision, and the tell is the absence of a Stephen Wolfram essay.** Every successful Wolfram repository launched with one. Nothing substantial has been written about Demonstrations, Data Drop, or the Neural Net Repository in years — all three now stagnant. The Library Archive still solicits submissions while dead.

---

## Provenance

- Two workflows ran 8 + 5 parallel research agents with live web access, producing 230 and 186 structured entries respectively. Agents were instructed to mark confidence and to prefer "unknown" over fabrication.
- **Round-1 adversarial review completed 2026-08-02**: 12 agents, ~115 primary-source verifications including live WL 15.0 kernel checks. The fact-checker's overall read of the pre-review draft: it "would survive a hostile reader on ~80% of its specifics" — the remaining ~20% is corrected in place above. Full findings and the design-review verdicts: [REVIEW.md](REVIEW.md).
- Still unverified after round 1: Wikidata's "exactly 69 items" (needs a dated SPARQL run); Demonstrations' 13,484 (site renders no count); Papers with Code scale figures (cite as "reported at shutdown"); the exact ISO C++ complexity clauses (verify against the standard text before quoting — `std::sort` is O(N log N) worst-case since C++11; the "at most N log N comparisons" phrasing attaches to `stable_sort`/`list::sort`).
