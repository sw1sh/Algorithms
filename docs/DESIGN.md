# Wolfram Algorithm Repository — Design

**Status:** synthesized design, 2026-08. Derived from [PRIOR-ART.md](PRIOR-ART.md) and [QUANTUM-ADVANTAGE.md](QUANTUM-ADVANTAGE.md). Every choice below names the prior failure it defends against.

---

## 0. The three decisions that determine everything

**1. The problem is the primary key. The algorithm is a soft annotation layer.**
Blass–Dershowitz–Gurevich argue — deliberately not as a theorem, and restricted to deterministic small-step algorithms — that no equivalence relation captures "same algorithm"; the paper itself concludes identity depends on what one intends to do with it. Problems *do* have crisp identity: input relation + machine model + cost measure + precision setting. Every prior art that keyed on algorithms ossified into taxonomy disputes; GAMS, Skiena, MIT Algorithm Wiki, Springer, and Papers with Code all independently converged on problem-first.

**2. Ship the measurement layer first, alone, and let the other seven pillars accrete as optional fields.**
The proposal couples formal spec + complexity + implementations + tests + instances + performance + hardware profile + unified interface. That is Xanadu's exact shape: every requirement correct, every requirement coupled, nothing shippable for 54 years. A repository where 90% of entries have two of eight fields is alive.

The measurement layer is the right first slice because it is (a) the largest genuine whitespace — *no database keyed on problems × algorithms holds empirical performance data as curated, versioned, addressable records* (OpenBenchmarking/SPEC/MLPerf store addressable results but lack the problem/algorithm key and the complexity link); (b) already half-built — `ExampleData` ships 3,347 instances with computed structural properties and **zero outcomes**; (c) machine-generated, so it does not hit the ~10–500 entries/year human-curation ceiling; and (d) it has a mandatory self-interested consumer inside WRI.

**3. The consumer is the Wolfram kernel itself.**
Every performance database that lacked a dependent consumer accumulated nothing *while it lacked one* — cTuning's CK compounded only once MLCommons adopted it to power MLPerf automation, fifteen years in. The consumer can arrive externally, but you don't get fifteen years. Wolfram's decisive structural advantage: make superfunction algorithm selection (`Integrate`, `NDSolve`, `LinearSolve`, `FindMinimum`, `Solve`) *consume the repository*. That converts the project from a side-project into **the externalization of 38 years of algorithm-selection expertise that currently exists only as compiled procedural code** — unqueryable, uncitable, untestable, unimprovable by anyone outside WRI.

This is also the internal justification. It is not "let's build a repository." It is "let's turn our crown jewels into declarative, versioned, testable, citable data."

---

## 1. Entity model

Nine types. Primary keys are the load-bearing part.

| Entity | Primary key | Identity strategy |
|---|---|---|
| `Problem` | `WAR-P-000123` | Opaque sequential registry ID, never reused, never renumbered. Human label separate. |
| `Algorithm` | `WAR-A-000456` | Opaque sequential. **Deliberately soft** — a named method for a Problem, with a lineage/variant graph, not an identity anchor. |
| `Implementation` | content hash | `WAR-I-<SHA-256/128 over canonicalized BinarySerialize (WXF) bytes>` — WL `Hash` has no BLAKE2 (verified live); the canonicalizer (context qualification, alpha-renaming of locals, association key ordering) is a real v0 work item, ~1–2 weeks, not a given. Also carries a Software Heritage `SWHID` if ingested from outside. |
| `Instance` | generator+seed, else content hash | Generators preferred over files (Knuth's Stanford GraphBase, not DIMACS's frozen files). |
| `Machine` | structured hash | Hash over the full descriptor incl. microcode. **This does not exist in WL today and must be built first.** |
| `Measurement` | hash of (impl, instance, machine, env, methodology) | Append-only. |
| `Claim` | `WAR-C-…` | Typed assertion with qualifiers + reference + rank (Wikidata's statement model). |
| `Reduction` | `WAR-R-…` | Executable problem→problem transformation with overhead bound. |
| `Assumption` | `WAR-X-…` | LWE, SETH, GRH, XQUATH… First-class, versioned, with break history. |

### Why `Algorithm` is deliberately soft

Do not ship one boolean `sameAs`. Ship **named equivalence *claims* with typed evidence** — three-valued, never a total boolean (revised in review round 1: extensional equivalence is undecidable by Rice, so it is falsifiable-only; operational and refinement equivalence are certificate-based; only rewrite-theoretic membership is mechanical, and only when saturation succeeds, for expression-level kernels):

```wl
AlgorithmEquivalence[a, b, "Extensional"]               (* True | False | Undetermined — falsifiable by counterexample, never provable in general *)
AlgorithmEquivalence[a, b, "Operational" -> level]      (* certificate-based: requires a supplied ASM-level alignment *)
AlgorithmEquivalence[a, b, "Refinement"]                (* certificate-based: a supplied refinement proof *)
AlgorithmEquivalence[a, b, "Rewrite" -> ruleSetVersion] (* mechanical when saturation succeeds (egg); expression-level kernels only *)
```

All four traditions — ASM capture theorem, Moschovakis recursors, Yanofsky transformation groups (the explicit blueprint for a parameterized lattice of relations), e-graphs — converge on the same conclusion: *"same algorithm" is only defined relative to a chosen abstraction level or rewrite theory.* The formal apparatus lives as graded `Claim`s and is **v2**.

**What v0 ships instead is the cheap mechanism, prototype-validated in review round 1: `BehavioralFingerprint`.** Intercepted-operation count vectors (comparisons, swaps, relaxations, …) over a versioned instance battery with pinned seeds. The prototype pairwise-separated first-pivot, median-of-3, and randomized quicksort, mergesort, timsort, insertion sort, and heapsort at n ∈ {64, 256, 1024} — and exposed a lookup table instantly (0 intercepted comparisons). Under McIlroy's antiquicksort adversary, all three quicksorts fit measured exponent ≈ 2.0 while mergesort stays ≈ 1.2: **characteristic pathologies are the algorithm's behavioral signature** — the ISO-C++ normative-bounds idea made executable.

Semantics are asymmetric by design: equal fingerprints ⇒ membership in a `BehavioralClass` ("indistinguishable at battery B_vN") — never an auto-merge; distinct fingerprints ⇒ a recorded separation. Randomized implementations run under harness-injected seeds (measured spread: 11,055–14,328 comparisons across 10 seeds on one instance); floating-point *values* are never fingerprinted; CI draws fresh generator seeds **after** submission (the lookup-table defense). `implements` becomes a **graded claim** — L1 extensional (passes the predicate) / L2 trace-consistent (fingerprint within the algorithm's `TraceEnvelope`) / L3 certified — with the limit stated plainly: L2 defends against accidental mislabeling, not adversarial trace simulation; that takes L3.

`Algorithm` carries a typed lineage graph rather than identity agonies: `VariantOf` (pivot rules), `HybridOf` (introsort is one entry with edges to its parents), `PortfolioOf` (the selector stored as an Implementation in its own right), `LearnedFrom` (frozen-weights hash).

**What I rejected:** spec-as-primary-key. Fifteen years of VerifyThis competition data show independent expert teams handed the same algorithm produce *inequivalent* formalizations (differing on stability, in-placeness, comparator contracts, overflow, termination, framing). Fiat-Crypto is the one place spec-as-key genuinely works, and only because the spec space is tiny and algebraically rigid.

---

## 2. Schema

Wolfram Language associations, registered as an `EntityStore`. Fields marked **[req]** are enforced at submission by the linter; everything else accretes.

### 2.1 Problem

```wl
<|
  "ID"              -> "WAR-P-000042",                            (* [req] opaque, immutable *)
  "Label"           -> "Single-source shortest paths, nonneg. weights",
  "Signature"       -> HoldForm[{Graph[V,E], EdgeWeight -> _?NonNegative, VertexIndex} -> {Association[V -> _Real]}],
  "VerificationPredicate" -> Function[{in, out}, ...],            (* [req] executable, decides correctness *)
  "MachineModel"    -> "WordRAM",                                 (* WordRAM | PointerMachine | ExternalMemory[M,B] | PRAM[p] | Circuit | Quantum *)
  "CostMeasure"     -> "EdgeRelaxations",                         (* [req] the counted abstract operation *)
  "Parameters"      -> <|"n" -> "VertexCount", "m" -> "EdgeCount"|>,
  "InputEncoding"   -> "WAR-ENC-graph-csr-v1",                    (* [req] legislated canonical encoding *)
  "Taxonomy"        -> {"Graph", "Path", "ShortestPath"},
  "MathWorld"       -> "https://mathworld.wolfram.com/...",
  "Completeness"    -> "Stub" | "Characterized" | "Comprehensive", (* epistemic metadata, LMFDB-style *)
  "Status"          -> "Active" | "Superseded" -> "WAR-P-000099" | "Dead"
|>
```

`"InputEncoding"` is the ATLAS-of-Finite-Groups lesson, and it is the field everything empirical rests on. The ATLAS defines "standard generators" per group by element properties precisely so representations produced independently in different systems can be aligned. **Without a legislated canonical input encoding per problem, performance data contributed by different people is not comparable at all, and the whole empirical layer is meaningless.** TSPLIB's ambiguous `EDGE_WEIGHT_TYPE` rounding rules have caused decades of silent incomparability; some published "optimal" tour lengths disagree because of it.

### 2.2 Machine — build this first, it blocks everything

`$SystemID = "MacOSX-ARM64"` cannot distinguish an M1 from an M4. There is no structured hardware descriptor anywhere in Wolfram Language.

```wl
<|
  "ID"          -> "WAR-M-<hash>",
  "Class"       -> "CPU" | "GPU" | "ASIC" | "FPGA" | "QPU-superconducting" | "QPU-trapped-ion" | "annealer",
  "Model"       -> "Apple M4 Max",
  "MicrocodeOrFirmware" -> ...,   (* platform-conditional: Apple Silicon exposes NO microcode — key on (hw.cpufamily, model, iBoot version, OS build); Linux: /proc/cpuinfo microcode, the perf mapfile.csv CPUID precedent *)
  "Cores"       -> <|"Performance" -> 12, "Efficiency" -> 4|>,    (* heterogeneity is first-class *)
  "CacheHierarchy" -> <|"Performance" -> {...}, "Efficiency" -> {...}|>,
      (* PER CORE TYPE — a flat hierarchy mis-describes every hybrid CPU. Verified on M3 Max:
         P-cores L1d 128KB / L2 16MB per 6-core cluster; E-cores 64KB / 4MB per 4 *)
  "DescriptorSource" -> <|field -> "sysctl" | "CPUID" | "hwloc" | "vendor-sheet"|>,  (* per-field provenance *)
  "RawDumps"    -> {...},                                          (* attach the raw sysctl/hwloc output *)
  "TopologyTrust" -> "Trusted" | "Untrusted",                      (* VM-reported topology is systematically wrong; some clouds aren't even detectable as virtualized *)
  "SIMDWidth"   -> 128, "Memory" -> <|"Bytes"->..., "Channels"->..., "MT/s"->...|>,
  "Accelerators"-> {...},
  "MeasuredCeilings" -> "WAR-CEIL-<hash>",                        (* link to the calibration record, §2.4 *)
  "Virtualization" -> None | <|"Provider"->..., "InstanceType"->...|>,
  "Mitigations" -> {...}                                          (* Spectre/MDS status materially changes performance *)
|>
```

Two review-round rules. **Identity is two-level**: the stable hardware tuple keys the `Machine`; volatile patch state (microcode revision, mitigations, OS build) lives in each Measurement's `MachineState` — hashing everything into the machine ID orphans a fleet's measurements at every patch Tuesday. And **this is a binding problem, not a design problem**: hwloc/likwid-topology on Linux, sysctl/IORegistry on macOS — plus the bundled **WolframBenchmark paclet**, whose `CPUInformation` already scrapes hardware and whose `BenchmarkSubmit`/`BenchmarkUpload` pipeline to WRI is the obvious internal ally to enlist as co-owner of this layer.

### 2.3 Measurement

The ten mandatory fields, established independently across SPEC, Hoefler–Belli, and MLPerf. Nothing here is novel; **the novelty is enforcing all ten in one schema, which no existing system does.**

```wl
<|
  "ID"             -> "WAR-MS-<hash>",
  "Implementation" -> "WAR-I-<hash>",                 (* [req] content hash of exact code + build *)
  "Instance"       -> "WAR-N-000777" | <|"Generator"->..., "Seed"->12345|>,   (* [req] *)
  "Machine"        -> "WAR-M-<hash>",                 (* [req] *)
  "Environment"    -> <|"KernelVersion"->"15.0.0", "Compiler"->..., "Flags"->..., "OS"->..., "Libraries"-><|...|>|>,  (* [req] *)
  "MachineState"   -> <|"Governor"->"performance", "Turbo"->True, "SMT"->False, "Exclusive"->True, "ThermalOK"->True|>,
  "Methodology"    -> <|"Warmup"->3, "Repetitions"->30, "Timed"->"SolveOnly", "Clock"->"Monotonic"|>,  (* [req] *)
  "Timings"        -> QuantityArray[{...}, "Seconds"],(* [req] FULL distribution, never a mean *)
  "OperationCounts"-> <|"EdgeRelaxations" -> 1048576|>,           (* the durable half — see §3 *)
  "Counters"       -> <|"CacheMisses"->..., "Branches"->..., "Joules"->...|>,
  "Correctness"    -> <|"Verified"->True, "By"->"VerificationPredicate", "Witness"->...|>,  (* [req] *)
  "AccuracyTarget" -> ..., "AchievedAccuracy" -> ...,  (* [req for approximate/iterative methods — core schema, not quantum-only: Krylov at loose vs tight tolerance is a different task *)
  "Status"         -> "OK" | "Timeout" | "MemoryExceeded" | "Crash" | "WrongAnswer" | "NotConverged" | "NotApplicable",  (* [req] — NotConverged forced by the v0 corpus itself: Krylov hits krymit today *)
  "Phase"          -> "Cold" | "WarmFirst" | "SteadyState",  (* steady state DETECTED by changepoint, never assumed — it is often never reached *)
  "Calibration"    -> "WAR-CAL-<hash>",               (* [req] reference workload timing on THIS machine *)
  "QualityLevel"   -> 1 | 2 | 3,                      (* Green500-style grading, §5 — PLATFORM-BOUND: QL3 requires Linux cgroups-v2 isolation (BenchExec); macOS has no core pinning and caps at QL2; energy at QL1 is NVML-only — RAPL is root-gated post-PLATYPUS, powermetrics needs sudo *)
  "Timestamp"      -> DateObject[...], "Measurer" -> ...,
  "Harness"        -> "WAR-I-<hash>"                  (* executable harness that produced this — the ConstructionNotebook idea *)
|>
```

Two choices worth defending:

- **`"Timings"` is the full distribution.** Every system that stored summaries threw away its empirical history irrecoverably.
- **`"Calibration"` is required.** Cross-machine normalization tops out at a factor of ~2 (Johnson's DIMACS finding, still operative 25 years later). A repository that promises better is lying; one that publishes the calibration lets the reader do the correction honestly.

### 2.4 Machine ceilings — the cheapest high-value artifact in the whole project

No canonical, citable, versioned database of empirically measured machine ceilings exists. Every roofline plot in the literature re-derives them inconsistently — some from vendor sheets, some from ERT, some from hand-rolled STREAM variants — and papers frequently don't say which, making published roofline results mutually incomparable. Review-round narrowing: CARM Tool (IISWC'24, <1% deviation on x86/ARM/RISC-V) and RooflineBench now *measure* ceilings well — but publish **tools, not versioned public records**; and no portable tool covers the full vector (ERT dormant, likwid Linux-only, uops.info/Agner x86-only). The whitespace is the *records*. WAR-CEIL-v1: five C microkernels (fp, int, pointer-chase, branchy, per-level bandwidth), per core type, **CPU-only on exactly two named platforms in v0** — the "few weeks" estimate held only for that cut, not for a cross-platform matrix.

```wl
<| "Machine" -> "WAR-M-<hash>",
   "PeakThroughput" -> <|"fp64"->..., "fp32"->..., "int32"->...|>,
   "AchievableBandwidth" -> <|"L1"->..., "L2"->..., "L3"->..., "DRAM"->...|>,
   "Latencies" -> <|...|>, "PointerChaseRate" -> ..., "BranchMispredictCost" -> ...,
   "Method" -> "ERT" | "STREAM" | "WAR-CAL-v1", "Timestamp" -> ... |>
```

### 2.5 Claim — typed, contested, context-dependent

`"O(n log n)"` is meaningless without machine model, cost measure, case, input encoding, and hypotheses. Wikidata's statement model (value + qualifiers + reference + rank, with an explicit *deprecated* rank instead of deletion) is the only credible answer, and it is essentially unused here — exactly 69 items in 122.6 million carry a complexity property, and those 69 are uninterpreted LaTeX strings.

```wl
<|
  "ID" -> "WAR-C-001234", "Subject" -> "WAR-A-000456",
  "Predicate" -> "TimeComplexity",
  "Value" -> ComplexityBound[\[FormalM] + \[FormalN] Log[\[FormalN]]],
      (* inert head + FORMAL symbols — review round caught this: System`O is series big-O
         (HoldForm[O[...]] throws Series::ivar on evaluation), and non-formal n captured a
         session's n=100000 in live testing. Ordering/comparison via the Asymptotic* family.
         Same fix applies to Problem "Signature" and AlgorithmSearch complexity filters. *)
  "Qualifiers" -> <|
     "MachineModel"->"WordRAM", "CostMeasure"->"EdgeRelaxations",
     "Case"->"Worst", "Amortized"->False, "Randomized"->False,
     "WordSize"->"Theta[Log[n]]", "Assumes"->{"WAR-X-0007"}|>,
  "Reference" -> <|"DOI"->..., "Year"->1984|>,
  "Rank" -> "Preferred" | "Normal" | "Deprecated",
  "Evidence" -> "Citation" | "MachineCheckedProof" -> <|...|> | "EmpiricalFit" -> "WAR-FIT-…"
|>
```

### 2.6 Reduction and Assumption

The relation graph is worth more than the entity table. ISGCI derives **242,656 inclusions from 1,691 classes** — ~100× leverage on curator effort. But store relations as *typed executable objects*, not prose, and solve provenance-of-derived-facts **before** shipping inference. Complexity Zoology shipped inference first and its own site now confesses: *"following all of the robozoologist's inferences leads too many citations."*

```wl
Reduction: <| "From"->"WAR-P-000042", "To"->"WAR-P-000088",
              "InstanceMap"->Function[...], "SolutionMap"->Function[...],   (* both executable *)
              "Overhead"->HoldForm[O[n]], "Kind"->"ManyOne"|"Turing"|"FineGrained",
              "Reference"->..., "Derived"->False |>

Assumption: <| "ID"->"WAR-X-0031", "Name"->"LWE", "Status"->"Standing"|"Weakened"|"Broken",
               "History"->{...}, "Dependents"->{...} |>   (* status propagates mechanically *)
```

Distinguish `"Unknown to the repository"` from `"open in the literature"`. ISGCI conflates them and it destroys the feature's value — an inference engine's most valuable output is the list of *open cases*, i.e. the research agenda it generates.

### 2.7 Storage architecture (added in review round 1)

EntityStore is the read-only **presentation** layer, not the store. Measured live: 10⁵ in-memory records ≈ 2 GB kernel RSS with 0.34 s linear scans; an SQLite-backed EntityStore answers indexed counts over 10⁶ rows in 0.11 s. The architecture:

- **Append-only canonical server store** → **versioned SQLite artifact shipped in data paclets** → **EntityStore/EntityValue as the read layer.**
- Distributions ship as WXF blobs — 456 bytes per 30-sample `QuantityArray`; the "storing full distributions is too heavy" objection dies by arithmetic.
- Local writes are append-only WXF/JSONL (DatabaseLink crashed mid-bulk-insert when tried live; don't put it on the write path).
- Schema is versioned DDL + a validator, **add-only migration policy**, idempotent `WARDataLoad[]` — the LMFDB lesson, fully learned this time.
- Offline/sync: data paclets + WXF deltas. JSON is the *deliberately lossy* external interchange — and per the sustainability review, the lossy JSON is also the **canonical archival format**: derived verdicts embed as-of timestamps + a frontier hash, so scraped copies self-date instead of silently rotting.
- Executable fields (`VerificationPredicate`, `InstanceMap`, generators) from **unpromoted entries are an arbitrary-code-execution channel**: they run only in a sandboxed subkernel, opt-in, re-reviewed at promotion.

---

## 3. The durable/volatile split

This is AlgoWiki's Part I / Part II factorization, which is correct and validated by a decade of serious work — with the one fix that killed AlgoWiki.

| Durable (write once, stays true) | Volatile (rots in one hardware generation) |
|---|---|
| Formal problem statement, input encoding | Wall-clock timings |
| Information/dataflow structure, parallelism | Hardware-counter profiles |
| Complexity claims under stated models | Scalability curves |
| **Abstract operation counts** | Energy figures |
| Fitted growth exponents | Cache-miss rates |

**AlgoWiki's Part II was hand-authored on Lomonosov c. 2015 and was archaeology within five years.** So:

> **Everything volatile is machine-generated by an automated harness, stamped with machine/environment/date, and automatically marked stale. Never hand-authored.**

And express cost primarily as **abstract operation counts and fitted growth exponents**, with wall-clock secondary. This was independently invented three times — Knuth's MMIX, the ISO C++ standard's normative bounds ("at most N log N comparisons", checkable by instrumenting the comparator, unrotted for 30 years), and Sedgewick & Wayne's doubling-ratio method. A symbolic language can actually *evaluate* a cost model, which nobody else can.

This directly enables the field's most-wanted unbuilt fact:

```wl
ComplexityConsistency["WAR-I-abc123"]
(* <|"Claimed" -> O[n Log[n]], "MeasuredExponent" -> 1.04 ± 0.02,
     "Model" -> "WordRAM", "Consistent" -> True, "Instances" -> 240|> *)
```

"This implementation exhibits measured scaling exponent 2.3 ± 0.1 against a theoretical O(n² log n) bound under this machine model" is a stored, queryable, automatically-maintained fact **nowhere in the world**, despite being exactly what algorithm engineering says the discipline should produce, and despite being entirely mechanizable.

---

## 4. The unified interface

```wl
(* ---- discovery ---------------------------------------------------- *)
AlgorithmSearch["shortest path", "Type" -> "Problem"]
AlgorithmSearch[<|"Taxonomy" -> "Graph", "MaxComplexity" -> ComplexityBound[\[FormalN]^2]|>]

(* ---- the OEIS move: search by behavior, not by name ---------------- *)
AlgorithmIdentify[{{{1,4,2}} -> {1,2,4}, {{9,3}} -> {3,9}}]
AlgorithmIdentify[<|"GrowthExponent" -> 1.6, "Problem" -> "WAR-P-000042"|>]
(* never built for algorithms in any domain — OEIS/FindStat/Hoogle prove the pattern in adjacent
   domains; the BehavioralFingerprint index (§1) is what makes this implementable *)

(* ---- the durable layer -------------------------------------------- *)
AlgorithmData["WAR-A-000456", "TimeComplexity"]          (* symbolic, with qualifiers *)
AlgorithmData["WAR-A-000456", "Claims"]
ProblemReduction["WAR-P-000042", "WAR-P-000088"]         (* executable, both directions *)

(* ---- the volatile layer ------------------------------------------- *)
MachineProfile[]                                          (* structured descriptor of THIS machine *)
MachineCeilings[]                                         (* measured roofline, cached + versioned *)
AlgorithmBenchmark["WAR-I-abc123", instances, Method -> "Rigorous"]  (* emits Measurement records *)
AlgorithmMeasurements["WAR-A-000456", "Machine" -> MachineProfile[]]

(* ---- the killer application --------------------------------------- *)
AlgorithmSelect["WAR-P-000042", myGraph]
(* <|"Algorithm" -> "WAR-A-000456", "Implementation" -> "WAR-I-abc123",
     "Basis" -> "Measured", "Evidence" -> {"WAR-MS-…", …}, "Margin" -> 3.4,
     "Confidence" -> 0.91, "Alternatives" -> {…}, "AsOf" -> DateObject[…]|> *)

AlgorithmSelect[..., "Explain" -> True]   (* why this one, on your machine, for your instance *)

(* ---- correctness --------------------------------------------------- *)
AlgorithmVerify["WAR-I-abc123"]
(* <|"Level" -> "DifferentiallyTested", "Against" -> {…7 sibling implementations…},
     "Instances" -> 12000, "Disagreements" -> 0, "LastVerified" -> …|> *)

(* ---- contribution --------------------------------------------------- *)
AlgorithmSubmit[<|…|>]                                    (* linted, CI-gated, promoted not admitted *)

(* ---- quantum advantage ledger (§7) --------------------------------- *)
QuantumAdvantageStatus["WAR-Q-0003"]
(* <|"Status" -> "Narrowed", "Coverage" -> …lattice…, "AsOf" -> …,
     "BaselineRegistry" -> 14, "NormalizedOn" -> "SpacetimeVolume",
     "StaleAfter" -> DateObject[…]|> *)
```

**Non-negotiable, from the ecosystem survey:** every one of these must work **offline, bundled, no cloud, no login**, for a core tier. (Correction from review: `ExampleData` is login-free but *downloads on demand* — the right offline precedent is a bundled data paclet. The requirement stands; the cited mechanism changes.) There is no anonymous machine-readable index of any Wolfram repository today — human search pages load, machine endpoints 302 to OAuth — and login-gated benchmark data is unusable in exactly the HPC settings where benchmarking matters. Static JSON dumps behind a CDN cost almost nothing and fix enumeration outright. Naming, per the WL-architect review: ship in `` Wolfram`AlgorithmRepository` ``, consolidate reads into `AlgorithmData`, fold `MachineCeilings` into `MachineProfile[…, "Ceilings"]`.

**Added in review round 1 — the MCP server is a first-class v0 deliverable, and probably the primary consumption channel.** The evidence stack: the human Q&A channel is collapsing (Mathematica SE questions −81% from the 2016 peak, halved 2023→2025; Stack Overflow −76%); LLMs have absorbed exactly this query class and are measurably bad at it (ENAMEL: best of 30 models scores eff@1 = 0.470 vs pass@1 = 0.796 — correct code, inefficient algorithms; BigO(Bench): best model 4.8% at complexity-controlled generation; PERFOPT-Bench: agents fail to identify superior algorithmic alternatives); the grounding-server pattern is proven at scale (Context7: ~890k weekly downloads, 104k+ libraries); and targeted search finds **no algorithm-knowledge MCP source anywhere**. The slot is empty. Query logs then become the measured demand distribution that chooses v1 problems — the Skiena move, 25 years on.

**Cross-language rule: never time across a bridge** (~0.8 ms per ExternalEvaluate round-trip, measured). External-language baselines self-time in-process and emit Measurement-schema JSON. Comparisons need plain Linux CI runners — Wolfram Compute Services is WL-kernel-only and cannot host them.

---

## 5. Ingestion

**Harvest; do not wait for submissions.** swMATH built ~40,000 entries by mining the zbMATH corpus (>258,000 linked publications) and got a citation-weighted importance signal for free. Every hand-curation pipeline in this domain hit a headcount-bounded ceiling — GAMS hand-classified 9,000 modules; MIT's Algorithm Wiki hand-extracted 113 families with research assistants; AlgoWiki hand-authored 17 sections per article and finished 26.

Four seeded sources, in order of cost:

1. **`ExampleData`** — 3,347 instances already carrying computed structural properties. Attach outcomes. This is v0's corpus and it requires no negotiation with anyone.
2. **Wolfram's own superfunction test suites and Method options** — the empirical basis for algorithm selection that has never been published.
3. **Literature/code mining** — MIT Algorithm Wiki's 1,907 algorithms, SuiteSparse, Netlib, TPTP/SMT-LIB/MIPLIB metadata, arXiv complexity claims. LLM-assisted extraction, human review of the residue.
4. **Wolfram Community's fifteen years of posts** — the largest existing corpus of WL algorithm implementations, comparisons, and timings, with no extraction path today.

**Curation is promotion, not admission control.** Nupedia's pre-publication gate produced 24 articles in three years while its unreviewed side-project became Wikipedia. The Function Repository gates visibility on review; the Paclet Repository removed review entirely and got 260 distinct paclets against 3,200+ (live counts, 2026-08 — a ~12× curation win). Resolution: open unreviewed ingestion, clearly flagged, with curators *promoting* entries to canonical status — Wolfram Community's Staff Picks pattern, Citizendium's two-tier design, Metamath's Mathboxes.

**CI is the curator.** Machine-check as much of the rubric as possible at submission: does it build, do tests pass, does it agree with sibling implementations on 10⁴ instances, is the complexity claim consistent with measured scaling, is the input encoding canonical. Reserve humans for the residue. Publish the rubric. The Function Repository's automated `Check` linter — which offers immediate auto-fixes before a human looks — is the right precedent and is what makes curated review affordable at all.

**Grade quality, don't gate on it.** The Green500 / EE HPC WG L1/L2/L3 system is the field's best answer to coverage-versus-rigor: accept low-rigor data, *label* it, publish the label with the datum, let consumers filter. OpenBenchmarking has coverage without grading (1.6M results, scientifically unusable in bulk); SPEC has rigor without coverage (vendor-submitted, flattering-only). Combining frictionless ingestion with Green500-style grading and a SPEC-grade top tier is a design **nobody has built**.

**Mark provenance of machine-generated entries.** `Provenance ∈ {hand-written, imported, LLM-generated, synthesized, superoptimized}`. No repository records whether an implementation was model-generated, from which model, under what prompt, or with what license-contamination risk. For a repository launching in 2026 that will receive AI-authored implementations at scale, this is immediate and unsolved everywhere.

---

## 6. Governance

The single largest risk to this project is not technical. **Contributors will price a Wolfram-owned universal repository as a Meta-shaped risk** — Papers with Code (the *exact* schema, for ML) was deleted by Meta on 24 July 2025 with no notice. Freebase, MAG (twice), DMOZ, Google Code, ProgrammableWeb: every corporate-owned public knowledge resource on the list died on the owner's schedule.

The current Wolfram Resource System publisher agreement makes this *worse*: contributors grant WRI a perpetual, irrevocable, sublicensable license; WRI owns the compilation copyright; WRI may sublicense without compensation; the agreement is silent on withdrawal and on bulk export or forking. **Academic and open-source algorithm authors read these terms.**

**Review round 1 found the two anchors, as originally stated, contradict each other**: §0.3 sells WRI on externalizing its crown jewels; this section demanded an open license on everything from day one. WRI will not sign both. The resolution is a **dual-layer split**: CC0 on the schema, machine descriptors, ceilings records, and all external contributions; **embargo-then-release** (e.g., 24 months) on superfunction-derived measurement corpora. Sign the dumps commitment (3) *first* — it is cheap, self-enforcing, and buys the most credibility per unit of political capital. A scoped promise WRI will sign beats a grand one it won't.

Six commitments, cheap to make and enormously expensive to skip. All six have precedent, and three have precedent *inside Wolfram*:

1. **Open license on the public layer, day one** (dual-layer split above). Irreversible decision; DMOZ's 2011 switch to CC-BY is the only reason Curlie could fork after AOL's two-week shutdown notice.
2. **Nonprofit stewardship of the canonical layer — with eyes open.** The Wolfram Foundation is a real 501(c)(3) with ~$587k in assets, essentially no staff, and Stephen Wolfram as President & Treasurer: it mitigates *acquirer* risk, not the documented in-house failure mode (abandonment by neglect). So the structure needs teeth: at least one external board seat or a binding MOU with an external backstop (Software Heritage / Zenodo / NumFOCUS); a neutral name with the domain on auto-renew; quarterly dumps to Zenodo + SWH; a **written dead-man's switch** with objective fork triggers and a named external successor trustee; and a named editor plus two deputies (≥1 non-Wolfram) from month 1. OEIS transferred its IP to a 501(c)(3) in 2009 *while Sloane was still active*; the presidency changed hands in 2021 without disruption.
3. **Scheduled complete machine-readable dumps to infrastructure Wolfram does not control**, plus an annually-frozen fully-offline citable snapshot as a paclet with its own DOI and SWHID. That single artifact makes every citation verifiable forever, independent of Wolfram Cloud uptime, and is probably the cheapest credibility purchase available.
4. **Published open interchange format**, separate from the implementation. Formats outlive projects: DIMACS CNF, TSPLIB, MPS, Matrix Market, SMT-LIB 2, and TPTP syntax are all in daily use decades after their originating projects froze. GAMS's taxonomy is still cited fifteen years after the service died. **The schema outlives the corpus.** Corollary: WDF's symbolic typing is what makes Wolfram data compose, and exporting to JSON destroys it — so design the *lossy-but-honest* export deliberately rather than pretending it isn't lossy.
5. **Citable entries — via channels that actually exist.** Review correction: dblp does not index repositories. The working channel is DataCite DOIs + OpenAlex/Google Scholar indexing + **surfacing entry citations inside built-in WL documentation pages** + attribution in agent/MCP responses. And temper expectations: DOIs are not yet tenure-legible (84–89% of software citations still point at papers; <28% of UK institutional repositories hold any software). ACM CALGO ran 66 years on unpaid expert labour because an entry is a refereed publication with a permanent number; ASCL's IDs are indexed by NASA ADS — the incentive works only when the index is one practitioners (or their agents) actually consult.
6. **Written EOL policy with a generous runway, and a named list of things that will never be monetized.**

Settle licensing before the first entry ships. In March 2000 CRC Press sued Wolfram Research, Stephen Wolfram personally, and Eric Weisstein; an injunction took MathWorld — the web's largest mathematics reference — entirely offline for thirteen months. **Wolfram has already paid this bill once.**

**Contributor-funnel honesty (added in review):** plan on **3–10 external contributors in year 1** (base rates: ASCL 150–300/yr *with* ADS indexing; OpenML 3.3% write-back; Function Repository ~530/yr with a paid team). Budget the project as **staff + automation for at least three years** — the one genuine community exception is the quantum refuter funnel (§7). 500 legislated encodings ≈ 2–5 person-years: stage them, never promise them. And declare **demand-driven re-measurement** as the operating mode (~$15–30k/yr, vs $85–140k/yr for full freshness across the v1 matrix) — with staleness-plus-correction as a *feature*: "measured 2026-11 on M3-class, calibration-corrected to your M4, ±2×."

One more, from the ecosystem survey and slightly uncomfortable: **secure a Stephen Wolfram launch essay.** Every successful Wolfram repository launched with one; nothing substantial has been written about Demonstrations, Data Drop, or the Neural Net Repository in years, and all three are stagnant. Then make the roadmap and its unfulfilled commitments *first-class versioned entries in the repository itself* — the 2019 Function Repository essay promised richer versioning access, surfacing FR functions in built-in docs, and possible Git-style forking; seven years later none visibly shipped and nothing records that.

---

## 7. The quantum advantage ledger as a specialization

**Restructured in review round 1.** Three reviewers independently converged on the same verdict: a *Wolfram-owned adjudication service* fails —

- **on governance**: a vendor-neutral advantage referee cannot live inside a commercial classical-software vendor; authority comes from owning a chokepoint (QUANTUM-ADVANTAGE §4), and Wolfram owns none here — not the hardware, the claims, the baselines, or the community;
- **on ingestion**: dry-runs showed every 2024–26 flagship claim fails a mandatory-field linter — Willow fails the artifact gate outright, Zuchongzhi's `Verified` is unfillable, Quantum Echoes lacks the energy fields (fixed via tiered admission + missingness vocabulary, QUANTUM-ADVANTAGE §6.2, but the lesson stands);
- **on freshness**: IBM's tracker already has ~30 submissions, external reviewers (Flatiron, Caltech, LANL), and — as of 2026-07-30 — three "advantage achieved" filings with a public-challenge process. The whitespace partially closed *while these documents were being written*.

**What survives, moved up to v1** because the DARPA QBI / NQCC evaluation window closes ~2028: the **harvested ledger + executable classical-baseline registry + preregistered refutation workflow**. The one thing arXiv cannot give a refuter is a timestamped, tuning-rebuttal-proof priority claim — and refutation-hunters are the ledger's *demonstrated* consumers (arXiv:2603.28648 attacked the Fe₄S₄ CAS(54,36) problem *because* IBM posted it on the tracker), alongside government IV&V teams. The survival-analysis paper is the launch publication. The **canonical adjudication registry happens only under neutral or multi-org governance** — the realistic path is merging with Metriq v2 (which already pivoted to first-party re-execution) and/or QED-C, with Wolfram as reference implementation and execution engine. **Never promise frontier-baseline re-execution**: refutations have used 512–1,432 GPUs, and nobody is funded to re-run them. The ledger carries its own kill criterion (§8).

Not a separate system. A mapping onto the same nine types:

| Ledger concept | Repository type |
|---|---|
| Task (frozen instance distribution + verification predicate) | `Problem` + `Instance` |
| Classical baseline | `Algorithm` + `Implementation` + `Measurement` |
| Quantum run | `Measurement` on a `Machine` of class `QPU-*` |
| Advantage claim | `Claim`, **derived at query time**, never stored |
| Refutation | `Claim` edge: `contests` / `narrows` / `supersedes` / `dequantizes` |
| Hardness assumption | `Assumption` |

Three specializations the general schema needs anyway:

- **`Machine` gains QPU fields** — physical/logical qubits, code distance, `[[n,k,d]]`, cycle time, connectivity, per-operation error rates, calibration ID and date.
- **`Measurement` gains `AccuracyTarget`** paired with runtime. A runtime without the accuracy it achieved is the single most common apples-to-oranges failure — 0.29 kWh at XEB 0.002 is not the same task as full-fidelity sampling. **This generalizes: every approximate/anytime/heuristic algorithm in the repository needs it**, and Johnson diagnosed its absence in 2001 with nothing built since.
- **`Claim` gains `CostBasis ∈ {Measured, Extrapolated, ResourceEstimate, AnalyticBound}`**, required on both sides. Also generalizes.

Everything else in [QUANTUM-ADVANTAGE.md §6](QUANTUM-ADVANTAGE.md) — the three portable currencies, coverage lattices, auto-staleness, assumption propagation, preregistration — falls out of the general design.

**Why this is the right anchor application:** it is the one domain where the absence of the repository is *provably* causing the field to be wrong. Two expert surveys three months apart in 2026, both materially wrong on the central fact of their own subject, because there was nowhere to look it up.

---

## 8. Phasing

*Rewritten in review round 1. Three independent estimates of the original v0 (fact-checker: 6–9 months as written; WL architect: 22–29 person-weeks; measurement deep-dive: ~11 person-weeks descoped) converge once scope is fixed: the cut below at 4 months nominal. The original month-3 kill criterion gated on a speech act ("team has agreed") — inside an organization whose documented pattern is enthusiastic launch then neglect, that is the wrong gate. The new criteria gate on verifiable artifacts, with thresholds pre-registered in writing before v0 starts.*

### Pre-v0 gate — 2 weeks
Written asks to WRI: the dual-layer license (§6), a named kernel-side contact, and the no-login static + MCP endpoint. **If license or endpoint is refused → build only the three severable artifacts** (Machine-descriptor + ceilings paclet; measurement harness; survival-analysis paper + open dataset) **and stop.**

### v0 — 4 months nominal, one person + LLM
**Ship the measurement layer — descoped to what is actually 4 months:**

- `Machine` descriptor **without hardware counters** (bind hwloc/sysctl; per-core-type caches; per-field provenance; enlist the WolframBenchmark paclet team).
- **WAR-CEIL-v1, CPU-only, exactly two named platforms** (QL2 laptop + QL3 Linux box).
- `Measurement` schema + distribution harness with phase detection. QL3 rigor is Linux-runner-only; energy is NVML-only. Counters, RAPL, and BenchExec-grade isolation are **v1**.
- **A ~20-problem two-domain mini-registry with legislated encodings** (sparse linear algebra + the sorting battery). Review round caught this: measurement-only v0 secretly depends on the deferred encodings — grading labels rigor, only encodings buy semantic comparability. Ship the mini-registry rather than defer it.
- Seed: **300–500 matrices from ExampleData + synthetic generator ladders.** (ExampleData's size quartiles are {7, 430, 1,813, 21,982} — heavily small, so timing-floor discipline and generator ladders are mandatory, and `ComplexityConsistency` runs on generator ladders *only*; frozen heterogeneous matrices give statistically meaningless exponents.)
- `BehavioralFingerprint` + `BehavioralClass` index (§1) — a pure consumer of the harness.
- **WXF + lossy-JSON dump spec as a v0 blocker**; MCP/static no-login endpoint **with query logging**.
- First findings, ranked by publishability: the platform×method availability matrix (`Method->"Pardiso"` fails on macOS-ARM64 *today* with `LinearSolve::nolib`; Krylov hits `krymit`); the **`Method->Automatic` vs measured-winner disagreement rate** (feeds the kill criterion directly); Multifrontal exponent vs O(fill); the Krylov/direct crossover.

**Month-3 checkpoint (not a kill):** demo the harness + first disagreement-rate numbers to the kernel team.

**v0 kill (month 6, thresholds pre-registered):** stop unless at least one of —
(a) an opt-in `Method -> "Repository"` path **merged behind a flag** with a named kernel-side owner;
(b) third-party agent consumption of the MCP endpoint above the pre-declared query threshold;
(c) the **Wolfram quantum framework** (a consumer Nikolay controls) consuming Measurement records.

### v1 — year one
- ~500 problems with legislated input encodings, from the head of the demand distribution — **staged: this is 2–5 person-years of encoding work**, so v1 realistically lands 100–200 with the rest scheduled. *Not "all algorithms."*
- Harvested substrate layer (uncurated, content-addressed) beneath the curated head.
- Multi-implementation + differential testing. **N independent implementations of one spec is a free correctness oracle** — and there is precedent it finds real bugs in deployed software (KeY's failed TimSort proof yielded a concrete crash input present in Java, Android, and Python for a decade).
- `AlgorithmSelect` shipping, consumed by at least one superfunction; the MCP endpoint promoted to a supported product surface.
- The reduction graph, with derived-fact provenance solved *before* inference ships.
- Governance instrumented: dual-layer license signed, external board seat/MOU, dead-man's switch, named deputies.
- **The quantum ledger slice (moved up from v2): harvested claims + executable classical-baseline registry + preregistration workflow + the survival-analysis paper** — under the §7 governance constraints.

**v1 kill (month 12):** `AlgorithmSelect` must match `Automatic` within a stated aggregate margin **and** beat it on ≥1 problem class with attached evidence, **and** ≥1 external artifact (paper, bug report, method change) must cite repository measurements. Losing a single head-to-head is not death; zero consumption in any form is.

**Ledger kill (18 months from the v1 ledger slice):** if no non-Wolfram organization has submitted or contested a claim, the ledger folds into a `Claim` subtype of the general repository.

**Standing walk-away:** any two of {no written open-license commitment for the public layer; no consumption artifact by month 6; no funding source for re-measurement beyond year one} → ship the severable artifacts and stop.

### v2 — the maximalist vision
Formal/machine-checked tier for high-traffic entries. Cross-language implementations at scale. The formal algorithm-identity equivalence relations (§1) as certificate-bearing Claims. Machine-generated entry admission by Pareto-frontier improvement. Canonical advantage adjudication **only if** the neutral-governance path (Metriq v2 / QED-C merge) materializes.

---

## 9. The killer demo

> You have a 40-million-edge road network on your laptop. You call `AlgorithmSelect`. It reports that on *your* M4 Max — not on a 2015 Xeon, not in the abstract — contraction hierarchies beat bidirectional Dijkstra by 3.4× for your instance's degree distribution, cites the 240 measurements it derived that from, shows the measured scaling exponent alongside the claimed asymptotic bound, and tells you the last time it re-verified this on your hardware class.
>
> Then you improve the implementation, submit it, CI differentially tests it against seven siblings on 12,000 instances, and **`Method -> Automatic` inside `GraphDistance` changes its mind** — for everyone, in the next release, with the evidence attached.

Nobody can do this. GAMS tried to answer "which one should I use" in 1985 and answered only "which exist." GSL has ~1,000 documented functions and cannot answer it. It is the query the field has had for 41 years.

The quantum variant: `QuantumAdvantageStatus` returns a *derived, timestamped* verdict over the current baseline registry — and a new tensor-network method landing on arXiv becomes a submission that mechanically demotes every claim it beats, with provenance, instead of a paper someone might eventually cite.

**The agent variant may matter more than the human one** (review round 1): a coding agent calls the repository over MCP before writing performance-sensitive code and gets the recommendation with stable evidence IDs — the grounding call that ENAMEL and BigO(Bench) show current models need and fail without. And freshness honesty is the feature, not the bug: *"measured 2026-11 on M3-class, calibration-corrected to your M4, ±2×"* is a statement no other source can make at all.

---

## 10. Open questions — your judgment, not analysis

1. **Nonprofit stewardship, or not?** This is the single highest-leverage governance decision and it is not mine to make. Without it, expect academic contributors to stay away and to say why. With it, WRI gives up unilateral control of the canonical layer.
2. **Is the first consumer internal or external?** Internal (superfunction selection) is the stronger flywheel and the stronger internal justification, but it makes the project's fate dependent on another team's roadmap. External (quantum advantage ledger) is more visible, more citable, and more independent — but has no mandatory consumer. *(Review round 1's demand evidence reorders this: coding agents via MCP first — the only mass channel that exists in 2026 — the kernel second, quantum refuters third, the human portal a distant fourth. The v0 kill criterion now accepts any of the three.)*
3. **500 problems or 50,000?** The survey's answer is unambiguous — 500–2,000 deeply-covered problems is fundable and finite; "all algorithms" is not — but the maximalist framing may be doing motivational work worth keeping even if the execution is bounded.
4. **Who pays for continuous re-measurement, permanently?** This is the highest-recurring-cost, least-solved component of the entire proposal. Wolfram Compute Services is the right backend but is credit-metered, retains results for two weeks, and is Wolfram-kernel-only — so it cannot host the C/Julia/Python comparison implementations at all.
5. **How much does the repository depend on WL's backward-compatibility policy?** The survey's judgment is that a dependency-free single-file WL expression has a materially higher probability of still evaluating in 2045 than any pip/conda/npm artifact — which is a real and underrated advantage. The corollary is uncomfortable: **Wolfram Language's backward-compatibility policy *is* the repository's preservation policy**, and must be treated with that gravity.

---

## Provenance

Synthesized from the raw survey output, then **adversarially reviewed 2026-08-02** (round 1: 12 agents — 3 fact-checkers with live WL 15.0 kernel verification, 4 deep-dives including a prototype fingerprinting experiment, 4 design reviewers — full report in [REVIEW.md](REVIEW.md)). All four reviewers endorsed the three §0 decisions; the round's major restructurings are applied above: `AlgorithmEquivalence` three-valued with the formal relations demoted to v2 and `BehavioralFingerprint` promoted to v0; storage architecture named (§2.7); the Wolfram-owned adjudication ledger killed and replaced by the harvested-ledger/refuter-registry slice under neutral-governance constraints (§7); v0 re-scoped to 4 months with artifact-gated kill criteria (§8); the dual-layer license split (§6).

The WL architect's verdict: "buildable, and the three §0 decisions are right." The sustainability reviewer's: "the best-reasoned survival plan I have reviewed in this genre — but [the license contradiction and the Foundation's independence] had to change," and they did. Still open, and checkable only from inside WRI: whether the dual-layer license and the no-login endpoint get signed (the pre-v0 gate exists precisely to find out), whether Community's TOS permits ingestion source 4, and whether the kernel can expose `Method->Automatic`'s actual dispatch choice.
