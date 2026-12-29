# Verified Quantum Advantage as a Repository Problem

**Status:** research synthesis, 2026-08. Sources: 5 parallel web-verified research agents, 186 structured entries. The adversarial fact-check pass did not complete — see [Provenance](#provenance).

---

## 1. Two different problems wearing one name

Keep these permanently separate. A schema that collapses them produces category errors on ingest, and the conflation is the field's dominant rhetorical failure.

**Sense A — empirical advantage adjudication.** *"No known classical algorithm does better."* This is a claim about the state of the classical frontier. It is revisable, it expires silently, and it has no theorem. It is what every RCS, GBS, annealing, and utility claim actually asserts.

**Sense B — cryptographic verifiability.** *"A classical verifier accepts, and its acceptance is sound against all classical provers under a stated hardness assumption."* Mahadev-style CVQC, trapdoor claw-free proofs of quantumness, certified randomness.

**Sense B is not monolithic** — the review round falsified the clean "erodes only on assumption break" dichotomy. Four sub-senses with different decay behavior:

- **B1 — information-theoretic / QROM** (Bassirian et al., arXiv:2111.14846): unconditional soundness, but an exponential-time verifier.
- **B2 — standard-assumption interactive** (Mahadev, BCMVV, KCVY, compiled nonlocal games): decays only if the assumption (LWE) breaks — and then discontinuously and completely.
- **B3 — nonstandard assumption + time-bounded compute** (Aaronson–Hung certified randomness with its "~4 Frontiers" adversary bound; the Helios follow-up's literal time-of-flight bound): decays **continuously** as the classical frontier moves — Sense A decay wearing Sense B clothing.
- **B4 — planted-secret, no security reduction** (Shepherd–Bremner IQP, the BCJ stabilizer fix, peaked circuits): empirical break rate to date is **3-for-3**, every break by key extraction while simulation-hardness stood.

Only B2 has the strong decay property. Sense A erodes as classical algorithms improve; B3 and B4 erode with it. The schema needs `Kind ∈ {B1..B4}` on every Sense-B entry, plus a `trust_model ∈ {untrusted-server, trusted-experimenter, trusted-verifier}` axis *distinct from* `verification_sense` — symmetry-verified protocols (Bell sampling, graph states) are efficient and implementable but only in a trusted-experimenter model, which is not Sense B at all.

Two further senses are in active circulation and need their own enum values, because both Google ("verifiable quantum advantage", Oct 2025) and IBM ("trusted quantum advantage", Jul 2026) use the word "verified" to mean the third one:

**Sense C — cross-platform corroboration.** The same observable agrees on architecturally unrelated hardware (superconducting vs trapped-ion). An argument from independent error modes. Scientifically respectable, formally unsound, and **it has no soundness analysis at all** — nobody has characterized which correlated error modes survive across modalities (shared compiler, shared mitigation software, shared theoretical ansatz).

**Sense D — empirical fidelity proxy.** XEB, error bars from error mitigation, code syndromes. Assumption-heavy and demonstrably spoofable.

> **`verification_sense` must be a mandatory enum with no default, stored alongside `claimed_terminology` — the claimant's own words, verbatim.** The divergence between marketing and semantics then becomes queryable data rather than an argument.

---

## 2. The incident log

### 2.1 The headline statistic

Computed from 17 verified dated claims:

| Statistic | Value |
|---|---|
| Median time to first substantive classical challenge | **121 days (4.0 months)** |
| Median time to weak-or-stronger refutation | **328 days (10.8 months)** |
| Claims ever **strongly** refuted (classical demonstrably faster, same task, same fidelity) | **2–3 of 17** (the peaked-circuits arc in §2.4 meets the definition; the review round could not reproduce the original count of 2) |
| Claims currently standing | **7** (three of them for over 3 years) |

*(Review-round caveat: the 17-claim enumeration behind these medians was never published per-claim; treat the statistics as approximate until the incident table is enumerated claim-by-claim. Doing that enumeration — with proper survival analysis over the censored standing claims — is the ledger's natural first publication.)*

**This corrects a common framing, including my own initial one.** The honest summary is *not* "advantage claims collapse quickly," and it is *not* "advantage has been achieved." It is:

> Advantage claims are **open positions with a ~4-month challenge half-life and a very long, uncertain tail to resolution.**

That is definitionally a database problem. It is also why no survivorship-corrected estimator exists — every published interval conditions on refutation having occurred, and the seven standing claims are censored observations. Proper survival analysis of the advantage record has never been done and is a natural first publication *from* the ledger.

### 2.2 The Sycamore chain — six orders of magnitude on fixed hardware

| Date | Actor | Classical cost for the same task | Δ from claim |
|---|---|---|---|
| 2019-10-23 | Google (claim) | ~10,000 years (est. on Summit) | — |
| 2019-10-21 | IBM (Pednault et al.) | ~2.5 days — *never executed* | −2 days |
| 2020-02-05 | Gray & Kourtis | ~195 days on Summit, hyper-optimized contraction | +105 d |
| 2021-03-04 | Pan & Zhang | 5 days, 48×V100 + 12×A100, correlated bitstrings | +498 d |
| 2021-11-04 | Pan, Chen & Zhang | **15 hours**, 512 GPUs, fidelity 0.0037 — *weak refutation* | +743 d |
| 2024-06-27 | Zhao et al., "Leapfrogging Sycamore" | **86.4 s**, 1,432 GPUs, XEB ≈ 0.002 — *strong refutation* | +1,709 d |
| 2024-06-30 | Fu et al. (SC24) | **17.18 s at 0.29 kWh** — beats the device on time *and* energy | +1,712 d |

Sycamore itself: 200 s runtime, 600 s wall-clock, 4.3 kWh (cooling only).

**Essentially all of this came from classical algorithms, not classical hardware** — hypergraph contraction-path search, dynamic slicing, big-head open-qubit batching, approximate contraction by edge removal, importance sampling. Any ledger keyed to hardware generations rather than algorithm versions is structurally wrong.

**And the current frontier is a rumour.** A comment on arXiv:2406.18889 states the work completed in August 2023 and that a further ~50× improvement exists but is unpublished. The best-known classical cost for the single most-studied advantage instance in history is not in the literature.

### 2.3 The causal mechanism of the entire correction record

Google published Sycamore's **exact circuits and sampled bitstrings**. That one decision produced five years of classical progress, a documented lineage of six reusable techniques, and eventually its own refutation.

Contrast: **Google's Willow RCS claim (Dec 2024, 10²⁵ years) has no standalone paper, no released circuits, and no released samples.** 600 days on, it has been neither reproduced nor refuted — only asymptotically constrained by noisy-RCS simulability theorems. Whether it is reproducible is simply unknown, because the artifacts to try do not exist.

> **Artifact deposition must be a hard precondition for ledger admission.** `provenance_tier ∈ {peer-reviewed, preprint, blog, press-release, spec-sheet}`, mandatory, no default.

### 2.4 Other live cases

- **IBM "utility" (Kim et al., Nature 2023-06-14, 127-qubit kicked Ising)** — challenged within **12 days** (Tindall et al., BP-TN — more accurate *and* faster than the device) and **14 days** (Begušić–Chan, sparse Pauli dynamics), with a converged full simulation at **+56 days** (Begušić–Gray–Chan): the fastest fall in the record. Died on `baseline_algorithm_class`: it had been benchmarked against brute force. Its weight-17 observables had *effective* circuit volume ~100 gates despite 2,880 executed gates.
- **D-Wave (Science, Mar 2025)** — **genuinely unresolved as of Aug 2026, with both parties technically defensible.** Tindall et al. beat the annealer on square-cylindrical and 3D diamond lattices at linear-in-N cost; Mauron & Carleo reach 128 spins with polynomial t-VMC; D-Wave correctly notes the hardest lattice geometry, largest 3D instances, longest annealing times, and full-state observables were never attempted classically. **This is the case that proves a boolean `refuted` field is the wrong data type.**
- **Jiuzhang GBS (2020–)** — narrowed repeatedly (collision exploitation, partial distinguishability, non-uniform marginals). **Jiuzhang 4.0's >10⁴²-years figure is quoted against MPS, which is no longer the frontier.** The best classical GBS method (positive-P phase space, quadratic scaling, 1,152 modes in 26 min on 50 CPU cores) has *not* been run against it — the authors found the larger scale "inconvenient to work with." An unfilled cell in a table, not a settled question.
- **Peaked circuits** — the cleanest arc in the record, and the worked example the ledger should ship: Aaronson–Zhang propose verifiable advantage (Apr 2024) → Gharibyan et al. demonstrate on Quantinuum H2, 2,000 two-qubit gates, "years on Frontier" (Oct 2025) → Kremer & Dupuis (IBM) simulate the same instances in **~1 hour on a single GPU** via an MPO contraction exploiting the construction's own symmetry (Apr 2026). **Six months. The quantum runtime never changed.**
- **Q-CTRL's 3000× on 1D Fermi–Hubbard** became **~36×** once someone exploited the Hamiltonian's U(1)×SU(2) symmetry and ran on GPUs. An 83× error from one unexploited symmetry and the wrong hardware class — with the original baseline not even converged in the hardest time window.

### 2.5 The two 2026 expert surveys are both wrong, in opposite directions

- Hagar (arXiv:2607.07530, Jul 2026) claims every flagship was reproduced, *or* shown to rest on classically tractable structure, *or* closed by theorem "within eighteen months" — with a stated single exception. Under those elastic disjuncts Sycamore arguably closes at +17 months (Pan–Zhang); under reproduction proper it took 24 months to weak and 56 to strong refutation, and several claims stand unresolved at 2–5 years. The criteria do all the work, and nothing lets a reader check which disjunct fired for which claim.
- LaRose (arXiv:2412.14703), revised May 2026, still lists the D-Wave claim as "Unrefuted" with "no literature directly challenging" it — *in the same month* Tindall et al.'s challenge appeared in Science.

One careful survey is materially out of date on the central table of its own subject; the other's headline holds only under criteria too elastic to audit. Either way: **there is nowhere to look it up.**

This is the strongest argument for the ledger and should be its opening exhibit. Note the deeper point: LaRose's catalogue — the best hand-curated one, by a motivated expert — has a v2 dated 23 May 2026 whose latest table entry is March 2024. This is not negligence. **It is the medium.**

---

## 3. The classical frontier is a portfolio, not a number

The eating-algorithms, with disjoint failure domains:

| Method | Kills | Fails on | Convergence knob |
|---|---|---|---|
| Belief-propagation tensor networks | heavy-hex (IBM), some annealing lattices | dense 2D, incompressible states; **fails systematically near criticality** | loop order ℓ |
| Hyper-optimized contraction + slicing (cotengra) | RCS | high treewidth | contraction budget |
| MPS / TEBD | 1D, integrable, lossy GBS | area-law violation | bond dimension χ |
| Sparse Pauli dynamics / Pauli propagation | noisy expectation values | Pauli-string proliferation | truncation δ |
| Stabilizer rank / extent | low-magic circuits | high T-count | — (α = 0.3963 upper bound) |
| positive-P phase space | GBS (quadratic scaling) | — | SNR budget |
| t-VMC / neural quantum states | annealing dynamics beyond TN reach | — | **none — ansatz-limited** |
| Dequantization (Tang et al.) | QRAM-assumption algorithms | — | — |

Four consequences for the schema:

1. **"Best-known classical cost" must be a dispatch over a registry with domain predicates**, returning the minimum with provenance — never a scalar copied from a paper. For IBM's Eagle experiment, MPS at χ=3072 *failed* while PEPO at χ=2 succeeded in three seconds on one CPU: a factor of ~10¹³ in required bond dimension between two methods on the same instance.
2. **Classical cost is governed by structural resources, not qubit count**: interaction-graph girth, entanglement, magic/T-count, noise rate, photon loss, anti-concentration depth. Minimum viable axes: qubits, depth, coupling graph, T-count, noise rate *and model*, target accuracy, observable class.
3. **Convergibility is an evidentiary distinction, not a footnote.** A 7% error from a method with a convergence knob (χ, δ, ℓ) and a 7% error from a variational ansatz are not the same evidence.
4. **Stochastic estimators never "finish."** Their cost metric is SNR-per-unit-compute or (budget, bias, variance), not time-to-solution. Google's Quantum Echoes comparison is literally SNR 5.4 vs 5.3 — a margin thin enough that a modest variance reduction flips the verdict.

**Structure is destiny.** The features that let noisy hardware run a circuit are the features that let classical methods compress it. Quantinuum's fermionic inputs were paired states — the canonical fermionic-linear-optics magic resource — and fell to Pfaffian compression. IBM's Heisenberg chains are 1D and integrable (Bethe, 1931). Peakedness required a heuristic construction whose symmetry *was* the attack surface.

This is encodable. A **structural-vulnerability index** computed from a claim's declared metadata (observable weight, effective volume, input-state class, Hamiltonian integrability, connectivity graph, effective depth) predicts which classical attack to run, and should be computed automatically at submission.

**And theorems retire whole regions of claim-space without any simulation** — a distinct refutation modality the ledger must model. Mele et al. (Nature Physics 2026): noise truncates most circuits to logarithmic effective depth for expectation-value estimation. Lee et al.: exponential conditional-mutual-information decay is the right simulability criterion, not anticoncentration. Schuster–Yin–Gao–Yao: **at constant noise, any circuit on which error mitigation works efficiently is also classically simulable on those inputs** — which bites directly on the July 2026 mitigation-dependent claims. These are machine-checkable predicates over a claim's declared parameters. Implement them as admissibility functions and every new claim auto-screens against every registered theorem at submission. Nothing today does this.

---

## 4. Why every quantum benchmark authority has failed

1. **They built a claims database instead of an execution system.** Metriq v1 forked Papers with Code, collected self-reported numbers, archived by 2025–26. The Quantum Advantage Tracker's verification step is a GitHub Actions workflow that fires on a comment containing the string `I verified the submission`. Metriq v2 (2026) pivoted to first-party re-execution — the correct move, made late.
2. **Rules without a submission gate are decoration.** QED-C has 250 members, a statutory basis under the National Quantum Initiative Act, NIST support, and the best application benchmark suite in the field — and a member company violated its explicit no-error-mitigation, no-benchmark-specific-compilation rules for years with no consequence. MLPerf has authority because a valid number can *only* be produced by MLCommons' own load generator. **Authority comes from owning the chokepoint, not from convening the right people.**
3. **A benchmark whose scoring requires classically simulating the benchmarked circuit has a hard ceiling.** This killed Quantum Volume (saturates ~30 qubits) and forced XEB into fidelity extrapolation — which is where its epistemic weight actually sits. Test every candidate metric with one question: *does scoring require simulating the thing being scored?* The escape is self-verifying-by-construction protocols: mirror circuits, peaked circuits, Q-score, and at the cryptographic extreme, Mahadev.
4. **Cost is universally recorded as free text.** The Quantum Advantage Tracker stores `computeResourcesClassical` as strings like `"Intel Xeon Platinum 8168"` and runtime as a bare integer of seconds. Its Fugaku entry records `36000` seconds on 76,032 nodes in the same field as 36,000 seconds on one QPU — **a 7.6×10⁵ accounting error hiding in one scalar.** Metriq v2's schema has no energy field, no cost field, no calibration snapshot, no compiler version, and no classical baseline field at all.
5. **Vendor-defined metrics are capturable invisibly.** The **IonQ Algorithmic Qubits incident** is the field's Volkswagen moment and is fully documented: Quantinuum showed AQ is gamed by benchmark-specific compilation (phase estimation 992 → 141 entangling gates; amplitude estimation 868 → 72) and plurality voting (25 variants × 100 shots), producing IonQ Forte AQ-9 vs Quantinuum H2-1 AQ-26 once stripped. IonQ never conceded; it quietly retired the metric in April 2026.
6. **The most-quoted number in the industry may not be a physical observable.** Proctor et al. showed average gate infidelity is *gauge-dependent* — under some gauge transformations the inferred fidelity differs by orders of magnitude while gauge-invariant RB decay rates stay fixed. A repository field named `fidelity` with no protocol tag is a bug.
7. **Peer review is slower than refutation, so journals cannot be the system of record.** The Tindall preprint appeared **five days before** the D-Wave claim's Science publication and took 14 months to reach Science itself. Under the arXiv-date convention D-Wave's first challenge is +371 days; under the journal convention it is −5 days. **A sign flip from a metadata choice.** Date convention must be explicit, stored, and switchable.
8. **Nobody has won.** Measured 2026-08-01: metriq-gym 31 stars; Quantum Advantage Tracker 100 stars / 24 open issues; QED-C app benchmarks 181 (the leader); MQT Bench 125; QUARK 72 with no push in a year. The Metriq v2 corpus is 240 result files, 175 of them IBM, 112 of them a single benchmark. **No platform has network effects yet.** The winner will be whoever makes submitting cheaper than not submitting.

**IBM already built a rough version of the proposed system** — the Quantum Advantage Tracker (Nov 2025, ~30 submissions, 20+ organizations). Copy: required error bars, published circuits so attacks are possible, an explicit `superseded` state. Fix: vendor governance, prose entries, no formal problem-specification language, and no automatic re-evaluation of historical entries when a baseline improves.

---

## 5. The four hard problems

### 5.1 There are no classical lower bounds

**No machine-checked complexity lower bound exists, in any proof assistant, for any nontrivial problem.** Mechanized complexity theory tops out at Cook–Levin (an upper-bound/reduction result). **BQP has never been formalized in any proof assistant** — no machine-checked definition of a uniform quantum circuit family with a cost measure, no formalized query model, no BQP-vs-BPP statement. Classical P and NP have been formalized twice.

So "no classical algorithm beats C(n)" is permanently outside the machine-checkable fragment. **This is the fundamental reason advantage must be a ledger-derived quantity rather than a theorem.**

One genuine separation *is* already a machine-checked Lean theorem: `Mathlib/Algebra/Star/CHSH.lean` proves both `CHSH_inequality_of_comm` (classical bound 2) and `tsirelson_inequality` (quantum bound 2√2). But note what makes it possible — **the classical side is a proved bound over all local strategies, not a best-known-algorithm measurement.** Computational advantage has no analogue of the LHV bound. That absence is precisely why it needs a ledger.

**Best available attack:** store upper and lower bounds in *separate fields* and expose the gap as a derived quantity. An upper bound on classical cost is a specific runnable algorithm; a lower bound is a conjecture or a hardness assumption. Steal Lean-QIT's achievability/converse architecture — never store them in the same field. Dequantization delivers real lower bounds worth recording (Mande–Shao prove a quadratic separation survives for linear regression, PCA, clustering, recommendation, and Hamiltonian simulation).

### 5.2 The frontier is unfalsifiable

"Best known classical" is partly a measure of who tried hardest. Contraction-path quality is a function of hyper-optimization budget; annealer baselines are a function of tuning effort; even cotengra leaves 15–116 bits of cost on the table from a missing local-refinement stage. **There is no convention for reporting the search/tuning budget spent on a baseline**, and no rule for how hard a baseline must be tuned.

Worse, claims are now **explicitly engineered against named classical algorithms** — Jiuzhang 4.0 targeted the loss-exploiting MPS attack specifically by raising transmission. A narrowly-hardened claim reads as broadly robust unless `designed_against_baseline` is recorded.

**Best available attack:** `baseline_effort_provenance ∈ {self-reported, third-party, open-challenge}` plus a mandatory `open_classical_baseline {repo, commit, container_digest}`; rank claims higher when the baseline is released and attackable. **Preregistration** — `{target_instance_id, target_quality, predicted_cost, algorithm_id, implementation_commit, registered_at}` — is trivial in a versioned executable repository and impossible in a PDF. This is the clearest thing the Wolfram ledger can offer that nobody else can.

### 5.3 Hardware access is captured by the claimants

The March 2025 European consensus paper (Lorenz, Monz, Eisert + 14) names this **"fundamental opacity in the quantum computing stack"**: even with open-source SDKs, hardware-level error mitigation, compilation optimizations, and background enhancements are invisible below the provider's API. *"No one can truly guarantee the absence of error mitigation."*

**A ledger can make declared transformations comparable. It cannot see below the API.** State this honestly rather than pretending the residue is zero. Only two things reduce it: cross-platform corroboration on architecturally unrelated hardware, and cryptographic proof of quantumness. Model both as explicit residue-reduction mechanisms.

**Exploitable structural asymmetry:** the *classical* half of every advantage comparison is deterministically reproducible from committed seeds; the quantum half is not (the calibration state is gone forever). So run a **two-tier trust model**: hold the classical side to cryptographic evidentiary standards (hash-linked evidence graphs, offline device-free linear-time auditability) and the quantum side to cross-platform-corroboration standards. No existing platform has this, and a symbolic language has a specific edge — a symbolic reduction is literally a hashable, executable expression.

Corollary: **reproducibility must be redefined** for the quantum side as *statistical agreement within stated bounds on a re-calibrated device*. Nobody has proposed what standard should replace exact reproducibility, nor what calibration metadata must be captured at run time.

### 5.4 Verification can cost more than the computation

Zuchongzhi 3.0 and Willow-scale RCS are approaching the regime where nobody can classically *verify* the result even if nobody can spoof it. **"Unspoofed but unverifiable" is a real and growing status that no current taxonomy represents.**

Verification cost is universally excluded from headline runtimes. If verifying requires classical work comparable to solving, the advantage evaporates.

And the cryptographic escape hatch is not ready: **no advantage-scale demonstration has used an interactive cryptographic protocol** — though toy-scale runs exist (Zhu et al., Nat. Phys. 19, 2023: BCMVV-LWE and KCVY protocols on a trapped-ion machine, ≤11 qubits, ≤145 gates, N=21, thresholds beaten at 4–6σ, with post-selection; also Lewis et al.). The verifier-cost frontier has moved — O(poly·|C|³) (Mahadev, FOCS 2018) → verifier-efficient with long CRS (Chia–Chung–Yamakawa, TCC 2020) → O(poly·|C|) (Zhang, FOCS 2022) → succinct with and without LWE (Bartusek et al., CRYPTO 2022; Bartusek–Liu–Malavolta, EUROCRYPT 2026) — but **there is still no published security-parameter→qubit-count mapping for any of these at usable security levels.** Computing one is a publishable artifact the repository itself could produce. **The sense of "verified" with the strongest guarantees has the weakest cost accounting.**

**Best available attack:** `verification_cost_seconds` and `verification_cost_energy_j` as mandatory fields; metrics ship with **domain-of-validity predicates** (linear XEB is a faithful fidelity proxy only below the weak/strong-noise phase transition, ε < c_A/n; above it XEB stays high while fidelity decays exponentially, and spoofers reach 2–12% of Google's experimental XEB within 2 seconds on one GPU — Gao et al., PRX Quantum); and a **versioned adversarial spoofer suite** that runs automatically against submitted samples.

---

## 6. The ledger design

### 6.1 The one non-negotiable

> **Never store "has advantage" as a value.** Store the parts; derive the verdict at query time, with a timestamp and the frontier state it was computed against.

Cost is a **dependency graph over versioned records**, not flat numbers:

```
logical_counts                        ← the invariant
  ↓
physical_estimate = f(logical_counts, architecture_model,
                      estimator_version, magic_state_protocol)
  ↓
energy = f(spacetime_volume, power_per_qubit_record, amortization_policy)
dollars = f(pricing_model_record, circuit_counts, shots)
```

When any upstream record is revised — a new magic-state cultivation protocol, a new measured power-per-qubit, a new price list — every downstream claim recomputes and every affected claim auto-flags. **This is a database design decision, not a physics one.**

### 6.2 Status is coverage over a lattice, not a boolean

The D-Wave dispute is unresolvable in prose because the claim is a **region** in (lattice geometry × dimension × system size × annealing time × observable order × accuracy target), and the challengers executed a *subset* of it. Both sides are honestly claiming victory in 2026.

- Nodes: claims scored on the Huang–Choi–McClean–Preskill five properties (predictability, typicality, robustness, verifiability, usefulness) as **orthogonal graded fields**, not one boolean. A large fraction of the field's apparent disagreement is parties asserting different properties about the same experiment.
- Edges: `contests`, `narrows`, `supersedes`, `dequantizes` — the last is qualitatively different, since it retroactively invalidates rather than merely superseding — **plus `attempted` and `corroborates`** (added in review): failed refutation attempts are the field's most informative negative results, and the four-edge vocabulary cannot represent them. Live example: arXiv:2604.15427 proving BP-TN *cannot* feasibly attack Quantum Echoes is currently unrepresentable. `attempted` edges carry (method, cells covered, declared budget, outcome), reset the staleness clock, and feed the §6.9 latency priors.
- `status ∈ {standing, narrowed, refuted, superseded, withdrawn, open}` attached to **(claim, instance) pairs**, never to papers — plus an orthogonal `unspoofed-but-unverifiable` flag (§5.4) and a distinct `unattackable` status for artifact-free claims (Willow's actual state).
- **Axes are frozen at claim registration.** Post-hoc axes mint a *new* claim linked by `narrows` — otherwise claimants gerrymander the lattice retroactively, which is precisely what the D-Wave dispute is. `contested-cell` is a storable value carrying both parties' evidence.
- **Staleness windows are per-claim-class, derived from the ledger's own survival curves** — measured challenge latencies span 12 days to 56 months, so a flat 24-month rule is gameable in both directions (trivial "attempts" reset it; hard claims rot under it). Only *registered executable attempts* reset the clock.
- **Tiered admission — `registered` / `evidence-complete` / `audit-grade` — with a per-field missingness enum `{not-measured, vendor-withheld, physically-unobtainable, not-applicable-to-modality}`.** The review's dry-runs showed every 2024–26 flagship fails a mandatory-field linter (Quantum Echoes: no energy fields, no per-shot timings; Zuchongzhi 3.0: `Verified` unfillable because XEB at that scale is classically unverifiable — this document's own §5.4 point; Willow: fails the artifact gate outright). A ledger that can't ingest its own anchor cases launches empty. Absence becomes queryable data — the same grade-don't-gate move used everywhere else in the design.
- **Launch in harvest mode**: third parties enter claims from the public record; claimants correct entries in self-defense (the CVE/Wikipedia dynamic). An explicit adjudication write path — proposed-state edges, machine-checked auto-validation where possible, published rubric — replaces the editorial judgment the lattice was wrongly assumed to eliminate.

### 6.3 The hidden primary key: fidelity target

The 15-hour and 86.4-second Sycamore simulations exist **only** because the target was XEB ≈ 0.002 — the classical simulator is licensed to be 99.8% wrong because the device was.

> The task is *"finite-fidelity RCS at fidelity δ on architecture A with n qubits and depth d."* **δ determines classical cost as much as n does.** Any ledger keyed on (n, depth) alone will systematically misrank every entry.

### 6.4 The three portable currencies

What actually makes a quantum and a classical claim comparable:

**Spacetime volume.** Quantum = physical-qubit-seconds, human unit *megaqubitdays* (physical qubits × days / 10⁶). Classical = core-seconds and byte-seconds. This is the **only** quantity invariant under the space-time tradeoff that both estimators and press releases exploit.

> Worked example of why this matters: Gidney–Ekerå 2019 = 20M qubits × 8 hours ≈ **6.7 megaqubitdays**. Gidney 2025 ≈ **4.5 megaqubitdays** (derived; the per-run internals circulating as 897,864 qubits × 4.96 days are not in the paper's abstract and remain unverified). Qubit count fell ~20×; spacetime volume fell only ~30%. Both papers are honest. **A ledger storing only "qubits" ranks this as a 20× cost reduction.** Store the invariant, derive the headline.

**Energy.** `energy_joules_total` **plus** `energy_scope ∈ {qpu-only, qpu+control, wall-plug, wall-plug+facility-PUE}` — these differ by >100× and are never labeled — plus `energy_measurement_method`, `energy_amortization ∈ {per-job-exclusive, utilization-weighted, marginal}`, `idle_power_w`, `utilization_fraction`, `pue`.

Cryogenic power is fixed and idle-dominated, so J/solution is a function of utilization, **which nobody reports**. Energy is also the axis with a *physical* lower bound: Meier & Yamasaki (PRX Energy 4, 023008, 2025) prove an exponential energy advantage for Simon's problem using Landauer's principle to lower-bound the classical side — something impossible for wall-clock, which is trivially bought with more parallel hardware.

**Dollars.** Never a scalar. Store `pricing_model_id → {provider, rate formula, effective_date, currency, source_url}` and *derive* `cost_usd`. Quantinuum's HQC formula `HQC = 5 + C(N_1q + 10·N_2q + 5·N_m)/5000` proves this is mechanizable. Add `price_kind ∈ {list, negotiated, allocation-credit, amortized-capex-opex, subsidized-research-access}` so subsidy asymmetry is visible rather than baked into a ratio.

> **Schema constraint, enforced, not advisory: the amortization and scope conventions must be identical on both sides before any ratio is computed.**

### 6.5 Cost basis — the field that separates measurement from marketing

`cost_basis ∈ {measured, extrapolated, resource-estimate, analytic-bound}` — **required on both sides.** The live Quantum Advantage Tracker records a measured 7,200 s quantum run and an extrapolated 10¹⁴ s classical run in the same field, distinguished only by free-text notes.

If extrapolated: `{largest_measured_point, fit_form, extrapolation_factor_in_orders_of_magnitude}`. Almost every headline classical cost is an extrapolation from a FLOP model assuming perfect strong scaling and ignoring the memory wall — which is why Google's own Willow estimate has two variants, ~300 million years without memory constraints and ~10²⁵ years with.

Two disjoint record types are needed, and they are constantly conflated: **complexity-theoretic bound** (regime predicate, no runtime) versus **executable baseline** (code, hardware, wall-clock, energy, accuracy). Aharonov–Gao–Landau–Liu–Vazirani give a polynomial-time algorithm for noisy RCS that the authors *explicitly state* is not practical and does not address finite-size experiments — yet it is routinely cited as if it refutes Sycamore.

### 6.6 Time accounting

Itemize, don't total: `t_setup` (compile/transpile/calibrate), `t_solve`, `t_verify`, `t_classical_pre`, `t_classical_post` — with an explicit inclusion policy on the derived total. Hybrid claims routinely have classical postprocessing dominating: the live tracker shows `runtimeQuantum` 3,600 s against `runtimeClassical` 345,600 s for one submission, and there is **no rule** for whether classical postprocessing counts against the quantum side.

Also: query complexity and wall-clock are different currencies. A published Simon's-problem implementation has provably valid quantum scaling in *oracle calls* while running ~two orders of magnitude slower than a tuned classical baseline.

### 6.7 Assumptions as first-class versioned objects

When XQUATH was refuted for sublinear-depth circuits (Barak–Chou–Gao 2020), and when sXQUATH-based sXES was shown spoofable (Tanggara–Gu–Bharti), **nothing automatically re-scored the claims resting on them.**

Model `Assumption` as an entity with its own status, break history, and dependency edges. Then a break propagates mechanically. The paradigm incident chain, now fully verified in review round 1: Shepherd–Bremner's IQP test (Proc. R. Soc. A 465, 2008/09; $25 challenge ~2017) was broken by **Kahanamoku-Meyer** (arXiv:1912.05547, Dec 2019; Quantum 7, 1107, 2023) via classical *secret extraction* — he published the challenge's secret vector while simulation-hardness stood. The fix, Bremner–Cheng–Ji's stabilizer scheme (arXiv:2308.07152, Aug 2023), fell to **Gross–Hangleiter** (arXiv:2312.10156, attack code public) in **~124 days** — strikingly close to the 121-day median challenge latency of §2.1. Counting the peaked-circuits break (§2.4), posted verifiable-advantage challenges are **3-for-3 broken, all by key extraction**. So the `Assumption` schema needs three fields beyond status: `Kind ∈ {B1..B4}` (§1), `AttackModel ∈ {key-extraction, simulation, spoofing}` — an axis *independent of* the hardness assumption — and `AdversaryBound` (FLOPS budget / time window / light-cone km; the Helios certified-randomness follow-up, arXiv:2511.03686, introduces a literal 30 ms / 4,500 km time-of-flight bound as its assumption type).

**Security argument, not scorekeeping argument:** the 2025 certified-randomness deployment (Quantinuum H2, 71,313 bits, verification requiring 1.1 exaFLOPS over ~18h) derives its security from a *time-bounded* assumption about classical RCS simulation. If the classical frontier advances, **previously issued randomness certificates retroactively weaken.** That makes the frontier registry a security dependency requiring commit-level citation and timestamping — structurally a CVE database or certificate-transparency log, not a review article. The full caveat set, much of it from the protocol's own inventor: Aaronson is on record that the experiment's parameters **do not meet his formal security reduction**; security holds only against restricted adversaries (~4 Frontier-equivalents running best-known attacks); soundness rests on the "strong and highly nonstandard" LLQSV conjecture (Bassirian et al.), machine-checked nowhere; and **verification cost ≈ spoofing cost** — the protocol's unsolved economics. Mandatory ledger field: the verify-vs-spoof cost ratio.

### 6.8 The formal layer — what can actually be certified today

Deployable in August 2026, ranked:

1. **Semantic equivalence of two implementations** — MQT QCEC today; VOQC-grade if you want kernel-checked.
2. **Combinatorial cost parameters via SAT/SMT with kernel-rechecked certificates.** This is the big one. Demonstrated at real scale by Lean-QEC on `[[90,8,10]]` and `[[70,6,9]]` bivariate bicycle codes (note: the 144-qubit `[[144,12,12]]` result is certified *outside* the kernel — by this document's own trust-base standard, say so). Gate count, T-count, depth, code distance, contraction treewidth, and stabilizer rank are all combinatorial and SMT-expressible. A field like `T_count: 468, certified: lean-qec-style, checker: <commit>` is real and strictly better than a number in a table. **A certified treewidth bound for a contraction schedule would be a genuinely new and immediately useful primitive.**
3. **Algorithm correctness against a formal spec, with success probability** — SQIR/certified-Shor tier, expensive.
4. **QEC layer correctness given a decoder** — Veri-QEC. Note decoders are trusted oracles in essentially all QEC verification.

**Must remain empirical:** wall-clock, energy, hardware fidelity, and "best known classical."

Record the **trust base**, not a verified flag. "Formally verified" currently spans Coq kernel-checked (VOQC), Isabelle plus a large delegated ambient logic (qrhl-tool), Why3 plus SMT solvers with no certificates (Qbricks), and *Z3-said-unsat with no certificate at all* (Quartz). These differ by orders of magnitude in what a skeptic must trust. Store `(assistant, version, certificates-independently-rechecked?, what-remains-axiomatized)`.

ZX equivalence checking has an asymmetric epistemic status: completeness theorems guarantee a rewrite path *exists*, not that heuristic search finds it. So results need three values — `proved-equivalent`, `refuted-by-counterexample`, `search-inconclusive`.

**Certificates rot without CI.** Rocq 9.0 renamed Coq and split the stdlib (Mar 2025); SQIR/VOQC still pins Coq 8.16–8.20 in Aug 2026. Store `(assistant, exact version, library commit, build recipe)` and **actually re-run the checker.** An unre-runnable certificate is a citation, not a proof — the same failure mode as an unreproducible benchmark.

Note on Lean specifically, measured against a local Mathlib checkout (commit c5ea0035, 26 May 2026, 8,094 files): Mathlib has `CompletelyPositiveMap` and CHSH/Tsirelson, but **no Stinespring, no partial trace, no von Neumann or Rényi entropy, no trace class, no Pauli group, no stabilizer codes, no POVMs, no density-matrix type.** All quantum content lives in downstream libraries fragmented three ways (Physlib, Lean-QIT, Lean-Quantum — the latter two posted four days apart with overlapping scope and no shared foundation). Isabelle remains deeper on the analytic side and is the only assistant with proper infinite-dimensional support.

**Post-survey entrant (scouted 2026-09-18):** **AxQM** (Axiomatic AI, released 2026-09-03, Apache-2.0, [github.com/Axiomatic-AI/AxQM](https://github.com/Axiomatic-AI/AxQM)) is a Lean 4 *proof-synthesis benchmark* over Nielsen & Chuang: **1,019 theorem-statement tasks covering 479 of 505 indexed textbook items**, each stated with its proof left as `sorry`, distributed across chapters 2 (158), 4 (126), 5 (58), 6 (24), 7 (130), 8 (68), 9 (47), 10 (196), 11 (113) and 12 (106). It ships its own finite-dimensional quantum library (~240 API modules covering Pauli and stabilizer machinery, CSS codes, von Neumann entropy, Holevo bounds, fidelity, POVMs, partial trace, Kraus and Choi forms, teleportation, Deutsch, Grover, Shor and the QFT) on a **fork** of Mathlib (at `e560e3ad`, with one change to the mathematics: `MultilinearMap`/`PiTensorProduct` generalized to semilinear, needed for the inner product on tensor powers of Hilbert spaces), plus 164 `ToMathlib` files of pure-math prerequisites in which 192 of the tasks live. Three consequences for this section:

- The gaps list above is now partly stale for Lean *as an ecosystem* but not for *Mathlib*. Read from the Lean source of AxQM's `dependency-order` branch (`233d411`, checked 2026-12-30): stabilizers, von Neumann entropy, POVMs, partial trace and Kraus maps have declarations there, and so do two finite-dimensional cases of notions the list calls missing, the collision entropy of a probability distribution (Rényi entropy of order 2) and the trace norm (the Schatten 1-norm). Stinespring dilations appear only in the comments of statements that use that form, general Rényi entropies and Schatten classes do not appear, and neither does the trace class of infinite dimensions. Mathlib at `b19a33db33` (2026-12-15) still has none of these. The other Lean libraries were not re-read for this check. The fragmentation got worse, not better: **four** quantum foundations for Lean (Physlib, Lean-QIT, Lean-Quantum, AxQM), and the fourth cannot share a kernel checkout with the other three because it patches Mathlib itself.
- AxQM's grading contract is the strongest published instance of the trust-base discipline this section asks for: a task passes only if it compiles, its dependency closure is `sorry`-free, its closure rests on exactly `propext`, `Classical.choice` and `Quot.sound` and no other axiom, and its *statement is untouched*, enforced by a Merkle fingerprint of every task's elaborated type and the definitions beneath it (`bench/TASK-FINGERPRINTS.tsv`). That last check is the formal-statement analogue of a legislated problem encoding: the claim being proved is content-addressed, so a solver cannot quietly prove a weaker theorem.
- It is a benchmark for *provers*, not a verification of any advantage claim, and none of its tasks state a computational separation; the CHSH/Tsirelson pair remains the only machine-checked separation-shaped statement. What it does supply is a corpus of **fingerprinted formal statements for the named algorithms this repository already holds as entities** (Shor, Grover, Deutsch, QFT, teleportation, CSS codes), under a license that additionally grants sui generis database rights over its task index, dependency graph, difficulty bands and fingerprints, which is exactly the grant an aggregator needs. Cross-linking those statements to the `NamedAlgorithm` entities is queued in `PROMPT.md`.

Two cautions travel with it. It states plainly that **no CI is configured** and that the reference solutions proving all 1,019 tasks are held **private** (to guarantee provability and prevent leakage), so the difficulty bands, which are derived from the private solutions' proof lengths (158 very-small, 324 small, 280 moderate, 190 large, 67 very-large), are asserted by the maintainers rather than independently recomputable, and the whole corpus carries the rot risk this section already names: certificates on a patched Mathlib fork with no CI will not re-run unattended. Both are recorded in the entry rather than held against it; the design is otherwise the closest thing in the wild to a fingerprinted formal registry.

**The single most valuable unclaimed formalization target:** machine-check Mahadev's CVQC soundness proof. qrhl-tool is the most plausible vehicle (EasyPQC is a second, added in review). An easier second target sits adjacent to Mathlib's existing CHSH work: the compiled-nonlocal-games soundness bound (KLVY via Kulpe et al., STOC 2025). Nobody has done either, and B2 protocols are the one route to a genuinely time-invariant certificate of quantumness.

### 6.9 Derived outputs that justify the whole thing

- **Refutation latency, conditioned on `claim_class`, `verification_sense`, and `baseline_algorithm_class`.** Publishing an empirical prior on how long an unrefuted claim should be trusted converts the ledger from a catalogue into an inference tool. No tracker computes this; every field it needs is already in the schema.
- **Refutation-cost ratio** = `claimed_classical_cost / actual_refutation_cost`. IBM 2023 claimed an infeasible baseline; the refutations ran on workstations in hours. D-Wave claimed ~10⁶ years and more than global annual electricity; the challenge ran on a laptop for the easier regimes. **A ratio of 10¹² is not a close call**, and surfacing it automatically is worth more than any amount of prose commentary.
- **Coverage gaps in problem-feature space.** SupermarQ's feature-vector idea — characterizing each instance by structural features — turns "is this suite representative?" from an assertion into a geometric measurement, and turns the D-Wave "you only tested some lattices" argument from rhetoric into a measurable coverage gap.
- **Auto-screening against registered simulability theorems** at submission time.

### 6.10 Do not invent a competing vocabulary

Take Azure QRE's input/output field names **verbatim** for the fault-tolerant estimate layer (the only widely-used names, and the tool is now open source): `numQubits`, `tCount`, `rotationCount`, `rotationDepth`, `cczCount`, `measurementCount`, `logicalDepth`, plus the full `{qubitParams, qecScheme, errorBudget, constraints, distillationUnitSpecifications}` blob stored so the estimate is re-derivable. Take the Quantum Advantage Tracker's instance model verbatim for empirical claims. Align energy field names to IEEE P3329 when it publishes.

**The contribution is the join across these** — structured hardware, cost basis, accuracy-paired-with-runtime, energy, dollars, claim lifecycle, preregistration — not a new ontology.

And: **do not wait for, and do not try to be, a standards body.** IEEE P7131 has been in development for years with no publication; CEN-CENELEC JTC22 WG3's *minimum* deliverable is a pre-normative Technical Report; the field's own consensus paper argues standardization is premature at TRL 4-6. Authority will not arrive by ratification. Ship the registry, make the schemas boringly exportable, let standardization catch up.

---

## 7. Honest bounds on what this can claim

The ledger can never certify advantage. It can certify:

> **"Unrefuted as of date D, against a registry of N executable baselines, at normalized cost basis C, over instance-lattice coverage K."**

That is weaker than "verified quantum advantage." It is also the only honest claim available — and stating it precisely is more valuable than the stronger one, because **right now nobody states it at all.** Every claim in the field is implicitly of this form while being reported as if it were of the stronger form.

And the crypto escape hatch, stated as a set intersection (review round 1, verified): **as of August 2026, no protocol is simultaneously (a) efficiently classically verifiable, (b) implementable on current hardware, and (c) cryptographically standing at secure parameters.** TCF proofs of quantumness: (a)+(c), toy-scale only. Certified randomness: (b)+(~c), fails (a) — verify ≈ spoof. Mahadev / compiled games: (a)+(c), not implementable. Planted-secret schemes: (a)+(b), fails (c) — 3-for-3 broken. Hangleiter's Feb 2026 roadmap names closing this intersection as *the* open theory milestone. The empty intersection is not a footnote; it is why the ledger's Sense A machinery cannot be replaced by cryptography for the foreseeable future.

One live validation of the schema, dated the day before this review: IBM's July 2026 "trusted quantum advantage" announcement (press-tier, three unpublished papers) uses Sense-B vocabulary for what is mechanically Sense C/D — cross-platform corroboration plus mitigation-derived error bars. `verification_sense` + `claimed_terminology` makes that divergence a query, not an argument.

Two things the field's leadership has already said the missing layer is:
- Eisert & Preskill, *"Mind the Gaps"* (2025): "from early heuristics to mature, verifiable algorithms" is one of four hurdles.
- Babbush et al. (Google), *"The Grand Challenge of Quantum Applications"* (2025): identifying concrete advantage-exhibiting problem *instances* and connecting them to real use cases are the two essential and under-resourced stages.

Position the ledger as the instance-and-baseline layer these papers request.

---

## Provenance

5 research agents with live web access produced 186 structured entries (the cryptographic-PoQ domain researcher initially failed on a usage limit).

**Round-1 adversarial review completed 2026-08-02** ([REVIEW.md](REVIEW.md)): a dedicated crypto-PoQ deep-dive re-verified and replaced the Sense B material (now the best-verified section of this document); the fact-checker's read of the rest: "survives hostile fact-checking remarkably well." The entire Sycamore chain, the tracker pathologies, the Lean/Mathlib claims, and the LaRose staleness case were confirmed against primary sources; corrections (Sense B split, IBM ladder, Hagar framing, Gidney arithmetic, XEB spoofing numbers, Zhu et al.) are applied in place.

Still unverified after round 1 — do not cite externally without checking: the §2.1 per-claim enumeration (medians approximate; strong-refutation count 2–3); Sycamore's 4.3 kWh scope ("cooling only" unconfirmed); the positive-P authors' "inconvenient to work with" quote (could not be located — treat as unverified attribution); Zhu et al.'s exact GPU split; Gidney 2025's per-run internals; the IBM tracker's "20+ organizations."
