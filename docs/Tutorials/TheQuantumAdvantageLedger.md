---
Template: TechNote
Name: TheQuantumAdvantageLedger
Title: The Quantum Advantage Ledger
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/tutorial/TheQuantumAdvantageLedger
Keywords: [quantum advantage, advantage claims, refutation, hardness assumptions, verification, claim lifecycle]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BenchmarkingAnAlgorithm, BehavioralFingerprints]
---

Every quantum-advantage claim is an assertion about the current state of the classical frontier: no known classical algorithm does the same task better. There is no theorem behind such a claim, and the record shows it expires without announcement: across the verified dated claims, the median time to a first substantive classical challenge is roughly four months, while the tail to actual resolution runs to years, with several claims standing unresolved after more than three. A claim is an open position, not a result.

The ledger therefore observes one non-negotiable rule: advantage is never stored as a fact. <code>[QuantumAdvantageClaim]()</code> stores claims and the relations between them, <code>[QuantumAdvantageAssumption]()</code> stores the hardness assumptions they rest on, and <code>[QuantumAdvantageStatus]()</code> derives a status from those records at query time, stamped with the moment of derivation. Records are immutable and append-only, written to the local store under <code>[$AlgorithmsDataDirectory]()</code>, so every example in this note runs locally.

This note walks one claim through its full lifecycle (registration, a failed refutation attempt, a strong refutation), following the cleanest arc in the public record: a peaked-circuit sampling demonstration claimed to take years classically, simulated six months later in about an hour on a single GPU while the quantum runtime never changed. The entries below are stylized reconstructions of that public arc, entered the way a third party would enter them.

## Registering a Claim

Admission is tiered rather than gated. A claim admits at the `"Registered"` tier once it carries the six identifying fields (`"Task"`, `"Claimant"`, `"Date"`, `"ClaimedTerminology"`, `"VerificationSense"` and `"CostBasis"`) and rises to `"EvidenceComplete"` when the five evidence fields (`"ArtifactsDeposited"`, `"AccuracyTarget"`, `"QuantumCost"`, `"ClassicalBaseline"`, `"CoverageAxes"`) are all present with concrete values, or to `"AuditGrade"` when a third-party `"Attestation"` is attached as well. `"CostBasis"` must state one of `"Measured"`, `"Extrapolated"`, `"ResourceEstimate"` or `"AnalyticBound"` for both the quantum and the classical side; it is the field that separates a measurement from a press release.

An evidence field that cannot be filled is not omitted; it is recorded as a `Missing` value carrying one of four reasons, so absence becomes queryable data rather than a rejection:

| Missingness value | Meaning |
| --- | --- |
| `Missing["NotMeasured"]` | nobody measured it |
| `Missing["VendorWithheld"]` | it exists but was not released |
| `Missing["PhysicallyUnobtainable"]` | it cannot be measured at this scale |
| `Missing["NotApplicableToModality"]` | the field does not apply to this hardware class |

Register the quantum side of the peaked-circuits arc, a trapped-ion sampling demonstration with its circuits deposited and its classical baseline an extrapolation:

```wl
Needs["Wolfram`Algorithms`"]
peaked = QuantumAdvantageClaim[<|
	"Task" -> "peaked-circuit sampling, 2,000 two-qubit gates",
	"Claimant" -> "trapped-ion demonstration (Oct 2025)",
	"Date" -> DateObject[{2025, 10, 7}],
	"ClaimedTerminology" -> "verifiable quantum advantage",
	"VerificationSense" -> "ClassicallyCheckableWitness",
	"CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "Extrapolated"|>,
	"ArtifactsDeposited" -> True,
	"AccuracyTarget" -> "peak weight above detection threshold",
	"QuantumCost" -> Missing["NotMeasured"],
	"ClassicalBaseline" -> <|"Method" -> "state-vector simulation", "Estimate" -> "years on a leading supercomputer"|>,
	"CoverageAxes" -> <|"Qubits" -> 56, "TwoQubitGates" -> 2000|>
|>]
```

<!-- => <|"Task" -> "peaked-circuit sampling, 2,000 two-qubit gates", …, "Type" -> "Claim", "AdmissionTier" -> "Registered", "Registered" -> DateObject[…], "ID" -> "WAR-Q-82efb0c1feb6d33efa6fa2d2337b17fa"|> (the ID is content-derived and varies per session) -->

---

The per-shot cost fields were never published, so the claim admits at the `"Registered"` tier; the missingness value is stored, and the tier records exactly how much evidence the entry carries:

```wl
peaked["AdmissionTier"]
```

<!-- => "Registered" -->

---

The coverage axes freeze at registration: here they are qubit count and gate count, in general the full region of (geometry, size, time, observable, accuracy) the claimant asserts. A claim cannot later redraw the region it claimed.

A submission missing any of the six identifying fields is not admitted at all:

```wl
QuantumAdvantageClaim[<|
	"Task" -> "Gaussian boson sampling",
	"VerificationSense" -> "None",
	"CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "Extrapolated"|>
|>]
```

<!-- => Failure["MissingRequiredFields", <|"Fields" -> {"Claimant", "Date", "ClaimedTerminology"}|>] -->

## Verbatim Words, Normalized Sense

The word "verified" is used in the field for at least four inequivalent things: a cryptographic soundness argument, agreement with a classical simulation, agreement between two unrelated devices, and an error-mitigated fidelity proxy. The ledger keeps the two layers separate by design: `"ClaimedTerminology"` stores the claimant's own words verbatim, and `"VerificationSense"` is a mandatory enum with no default, stating what the verification mechanically is:

| Verification sense | Reading |
| --- | --- |
| `"ClassicallyCheckableWitness"` | the output contains a witness a classical verifier checks efficiently |
| `"ClassicalSimulationAgreement"` | agreement with a classical simulation of the same instance |
| `"CrossDeviceConsistency"` | the same observable agrees on architecturally unrelated hardware |
| `"VariationalUpperBound"` | the baseline is a variational method with no convergence knob |
| `"ErrorMitigatedEstimate"` | an error-mitigated estimate or fidelity proxy such as XEB |
| `"CryptographicProofOfQuantumness"` | soundness against all classical provers under a stated hardness assumption |
| `"None"` | no verification mechanism is claimed |

The divergence between the marketing vocabulary and the normalized sense is then a query over stored fields, not an argument:

```wl
KeyTake[peaked, {"ClaimedTerminology", "VerificationSense"}]
```

<!-- => <|"ClaimedTerminology" -> "verifiable quantum advantage", "VerificationSense" -> "ClassicallyCheckableWitness"|> -->

## Status Is Derived, Never Stored

<code>[QuantumAdvantageStatus]()</code> reads the claim, every edge pointing at it and every assumption it references, and derives a status by the first matching rule, in precedence order: `"Dequantized"`, `"Superseded"`, `"Refuted"`, `"Narrowed"`, `"Unattackable"`, `"Stale"`, `"Standing"`. The result carries the as-of timestamp of the derivation, the admission tier, the edge evidence and the health of the referenced assumptions; asking again after the store changes gives a different answer, which is the point.

A freshly registered claim with deposited artifacts and no challenges is `"Standing"`:

```wl
QuantumAdvantageStatus[peaked["ID"]]
```

<!-- => <|"Claim" -> "WAR-Q-82ef…", "Status" -> "Standing", "AssumptionHealth" -> "Standing", "AdmissionTier" -> "Registered", "Edges" -> {}, "AsOf" -> DateObject[…], "Note" -> "derived at query time from the local store; never a stored fact"|> -->

An unknown claim ID gives `Missing["NotFound", id]`.

## The Edge Vocabulary

Relations between claims are records too, registered through the same function with an `"Edge"` field naming one of six kinds:

| Edge kind | Records |
| --- | --- |
| `"Contests"` | a classical challenge; `"Strength" -> "Strong"` means demonstrably faster at the same task and fidelity |
| `"Narrows"` | a challenge covering a subset of the claim's coverage axes |
| `"Supersedes"` | a newer claim replacing this one |
| `"Dequantizes"` | a classical algorithm removing the speedup at its root, retroactively |
| `"Attempted"` | a registered executable refutation attempt that failed |
| `"Corroborates"` | independent replication of the claimed observable |

Failed refutation attempts are the field's most informative negative results, and the only events that reset a claim's staleness clock. Register one, a tensor-network attack that did not converge:

```wl
QuantumAdvantageClaim[<|
	"Edge" -> "Attempted",
	"To" -> peaked["ID"],
	"Method" -> "belief-propagation tensor network",
	"Budget" -> "single workstation, 48 hours",
	"Outcome" -> "failed to converge on the peak"
|>]
```

<!-- => <|"To" -> "WAR-Q-82ef…", "Method" -> "belief-propagation tensor network", …, "Type" -> "Edge", "Kind" -> "Attempted", "Registered" -> DateObject[…], "ID" -> "WAR-QE-63a6…"|> -->

---

An attempt does not change the verdict; the claim survived an attack, and the status now carries that as evidence:

```wl
QuantumAdvantageStatus[peaked["ID"]]
```

<!-- => <|"Claim" -> "WAR-Q-82ef…", "Status" -> "Standing", …, "Edges" -> {<|"ID" -> "WAR-QE-63a6…", "Kind" -> "Attempted"|>}, "AsOf" -> DateObject[…], …|> -->

---

Six months after the demonstration, a matrix-product-operator contraction exploiting the construction's own planted-peak symmetry simulated the same instances in about an hour on a single GPU. That is a strong contest, with the same task, the same accuracy target and a demonstrably lower cost:

```wl
QuantumAdvantageClaim[<|
	"Edge" -> "Contests",
	"To" -> peaked["ID"],
	"Strength" -> "Strong",
	"Method" -> "MPO contraction exploiting the planted-peak symmetry",
	"Cost" -> "about one hour on a single GPU",
	"Date" -> DateObject[{2026, 4, 15}]
|>]
```

<!-- => <|"To" -> "WAR-Q-82ef…", "Strength" -> "Strong", …, "Type" -> "Edge", "Kind" -> "Contests", "Registered" -> DateObject[…], "ID" -> "WAR-QE-83a3…"|> -->

---

Nothing was edited and nothing was deleted; the original claim record is untouched in the store, but the derived status is now `"Refuted"`, with the full edge history attached:

```wl
QuantumAdvantageStatus[peaked["ID"]]
```

<!-- => <|"Claim" -> "WAR-Q-82ef…", "Status" -> "Refuted", "AssumptionHealth" -> "Standing", "AdmissionTier" -> "Registered", "Edges" -> {<|…, "Kind" -> "Attempted"|>, <|…, "Kind" -> "Contests"|>}, "AsOf" -> DateObject[…], …|> -->

A `"Contests"` edge without `"Strength" -> "Strong"` derives `"Narrowed"` instead: the claim was challenged on part of its frozen coverage region but not beaten outright, which is the honest state of several live disputes that a boolean refuted flag cannot represent.

## Unattackable and Stale

Two derived statuses describe claims that nobody has touched, for opposite reasons. A claim whose artifacts were never deposited cannot be attacked at all: there are no circuits to simulate and no samples to spoof, so its lack of refutation is evidence of nothing. Register such a claim, a headline sampling announcement with no released circuits, no released samples and its cost fields withheld:

```wl
willow = QuantumAdvantageClaim[<|
	"Task" -> "random circuit sampling",
	"Claimant" -> "superconducting-chip announcement (Dec 2024)",
	"Date" -> DateObject[{2024, 12, 9}],
	"ClaimedTerminology" -> "beyond-classical computation",
	"VerificationSense" -> "ErrorMitigatedEstimate",
	"CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "Extrapolated"|>,
	"ArtifactsDeposited" -> False,
	"AccuracyTarget" -> Missing["VendorWithheld"],
	"QuantumCost" -> Missing["VendorWithheld"],
	"ClassicalBaseline" -> <|"Method" -> "FLOP-model extrapolation", "Estimate" -> "10^25 years"|>,
	"CoverageAxes" -> Missing["NotMeasured"]
|>];
QuantumAdvantageStatus[willow["ID"]]
```

<!-- => <|"Claim" -> "WAR-Q-f747…", "Status" -> "Unattackable", "AssumptionHealth" -> "Standing", "AdmissionTier" -> "Registered", "Edges" -> {}, "AsOf" -> DateObject[…], …|> -->

`"Unattackable"` is deliberately not `"Standing"`: standing means having survived the possibility of attack, and an artifact-free claim never offered one.

`"Stale"` is the complementary case: a claim that is attackable but that nobody has tried. A claim with no registered `"Attempted"` or `"Corroborates"` edge within the staleness window (a two-year default, until the ledger derives per-class windows from its own survival curves) derives `"Stale"` rather than `"Standing"`. Only registered executable attempts reset the clock; a claim cannot stay standing merely because everyone stopped looking. Since registration timestamps are stamped by the store itself, a freshly entered claim cannot demonstrate this state; it appears as records age in place.

## Assumptions as First-Class Objects

Cryptographic and hardness assumptions decay on their own schedule, independently of any claim. When a hardness conjecture is refuted, nothing in a prose literature re-scores the claims resting on it; in the ledger the dependency is explicit. <code>[QuantumAdvantageAssumption]()</code> registers an assumption with its own `"Status"` (`"Standing"`, `"Weakened"` or `"Broken"`), a `"Kind"` classifying its decay behavior, an `"AttackModel"` naming what actually breaks it (an axis independent of the hardness itself) and an `"AdversaryBound"` where the security argument is only against a bounded adversary:

| Kind | Character |
| --- | --- |
| `"B1"` | information-theoretic soundness, but an exponential-time verifier |
| `"B2"` | standard-assumption interactive protocol; breaks discontinuously if the assumption falls |
| `"B3"` | nonstandard, time-bounded adversary; erodes continuously as the classical frontier moves |
| `"B4"` | planted secret with no security reduction |

The `"B4"` class has an empirical break record of three for three: every publicly posted planted-secret verification challenge to date has been broken, and every break was by key extraction (recovering the planted secret classically) while the simulation-hardness of the underlying circuits stood untouched. Register the paradigm case:

```wl
iqpAssumption = QuantumAdvantageAssumption[<|
	"Name" -> "IQP planted-secret hardness (X-program key recovery)",
	"Kind" -> "B4",
	"AttackModel" -> "KeyExtraction",
	"Status" -> "Broken",
	"BreakHistory" -> {"secret vector of the public challenge extracted classically, Dec 2019"}
|>]
```

<!-- => <|"Name" -> "IQP planted-secret hardness (X-program key recovery)", "Kind" -> "B4", "AttackModel" -> "KeyExtraction", "Status" -> "Broken", …, "Type" -> "Assumption", "AdversaryBound" -> Missing["NotApplicableToModality"], "Registered" -> DateObject[…], "ID" -> "WAR-QX-b66b…"|> -->

---

A claim references the assumptions it rests on through an `"Assumes"` field of assumption IDs:

```wl
iqpClaim = QuantumAdvantageClaim[<|
	"Task" -> "IQP planted-secret verification",
	"Claimant" -> "public 25-dollar challenge",
	"Date" -> DateObject[{2017, 1, 1}],
	"ClaimedTerminology" -> "efficiently verifiable quantum supremacy test",
	"VerificationSense" -> "CryptographicProofOfQuantumness",
	"CostBasis" -> <|"Quantum" -> "ResourceEstimate", "Classical" -> "AnalyticBound"|>,
	"ArtifactsDeposited" -> True,
	"AccuracyTarget" -> "acceptance above the classical bias bound",
	"QuantumCost" -> Missing["NotMeasured"],
	"ClassicalBaseline" -> Missing["NotMeasured"],
	"CoverageAxes" -> <|"Qubits" -> 25|>,
	"Assumes" -> {iqpAssumption["ID"]}
|>];
QuantumAdvantageStatus[iqpClaim["ID"]]
```

<!-- => <|"Claim" -> "WAR-Q-d36b…", "Status" -> "Standing", "AssumptionHealth" -> <|"Broken" -> {"WAR-QX-b66b…"}|>, "AdmissionTier" -> "Registered", "Edges" -> {}, "AsOf" -> DateObject[…], …|> -->

The derived status shows exactly the situation the break record describes: no edge contests the claim (nobody ever simulated the circuits, and the simulation-hardness may well be true), yet the assumption its verification rests on is broken, and `"AssumptionHealth"` says so next to the otherwise standing verdict. The two facts are independent axes, and collapsing them into one status is precisely the category error the ledger exists to prevent.

## What the Ledger Can Certify

The ledger can never certify advantage. What it can certify is the weaker, dated statement: unrefuted as of the derivation timestamp, against the edges and assumptions in the store, at a stated admission tier; that is what every claim in the field actually is, reported precisely for once. On the measurement side, <code>[QuantumCircuitProfile]()</code> computes the structural statics of a circuit that predict which classical attack applies, and <code>[QuantumJobMeasurement]()</code> captures the quantum-side cost fields of a hardware job with the same missingness vocabulary used here, so both halves of a future comparison enter the store as typed records rather than prose.
