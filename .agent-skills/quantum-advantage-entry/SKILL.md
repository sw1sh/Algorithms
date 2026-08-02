---
name: quantum-advantage-entry
description: Register a quantum-advantage claim, refutation edge, or hardness assumption in the Wolfram/Algorithms ledger, with tiered admission, the missingness vocabulary, and verification-sense discipline. Use when ingesting an advantage claim from the literature or recording a classical challenge.
---

# Register a quantum-advantage ledger entry

Ground rules (docs/QUANTUM-ADVANTAGE.md §6, binding):

- **Advantage is never stored.** You register claims, edges and assumptions;
  `QuantumAdvantageStatus` derives the verdict at query time with an `AsOf`.
- **Harvest mode**: third parties enter claims from the public record;
  claimants correct entries in self-defense. You do not need permission to
  register someone's published claim.
- **The claimant's words go in verbatim.** `ClaimedTerminology` holds what they
  said ("quantum supremacy", "trusted quantum advantage");
  `VerificationSense` holds what it mechanically was
  (`CrossDeviceConsistency`, `ClassicalSimulationAgreement`, …). The divergence
  is queryable data, not an editorial.

## Claims

`QuantumAdvantageClaim[<|...|>]`. Registered tier requires: `Task`, `Claimant`,
`Date`, `ClaimedTerminology`, `VerificationSense`, and `CostBasis` with
**both** `"Quantum"` and `"Classical"` from
`{Measured, Extrapolated, ResourceEstimate, AnalyticBound}` — a measured
quantum run against an extrapolated classical estimate must say so.

For every field you cannot fill, use the missingness vocabulary — never omit
silently, never invent:
`Missing["NotMeasured"] | Missing["VendorWithheld"] | Missing["PhysicallyUnobtainable"] | Missing["NotApplicableToModality"]`.

Evidence-complete tier adds `ArtifactsDeposited`, `AccuracyTarget` (the hidden
primary key — fidelity target determines classical cost as much as size does),
`QuantumCost`, `ClassicalBaseline`, `CoverageAxes`. **Coverage axes freeze at
registration**; a post-hoc axis is a new claim linked by `Narrows`.

## Edges

`QuantumAdvantageClaim[<|"Edge" -> kind, "From" -> ..., "To" -> claimID, ...|>]`
with kind ∈ `Contests | Narrows | Supersedes | Dequantizes | Attempted | Corroborates`.

- A `Contests` edge with `"Strength" -> "Strong"` means classical demonstrably
  faster on the same task at the same accuracy target — cite the artifact.
- **Failed refutation attempts are the field's most informative negative
  results**: register them as `Attempted` with (method, cells covered, declared
  budget, outcome). They also reset the staleness clock.

## Assumptions

`QuantumAdvantageAssumption[<|"Name" -> ..., "Kind" -> "B1"|"B2"|"B3"|"B4",
"AttackModel" -> "KeyExtraction"|"Simulation"|"Spoofing", "AdversaryBound" -> ...|>]`.
Kinds: B1 information-theoretic, B2 standard-assumption interactive (the only
kind that decays discontinuously), B3 time-bounded compute, B4 planted-secret
(3-for-3 broken historically, all by key extraction while simulation-hardness
stood). Claims reference assumptions via `"Assumes" -> {ids}`; a `Broken`
assumption surfaces in every dependent claim's status.

## Quantum-side records

For hardware runs through Wolfram/QuantumFramework:
`QuantumJobMeasurement[ibmJob]` captures `QuantumSeconds`, `Cost`, `Duration`,
`Timestamps`, `Shots` — the vendor cost fields. `QuantumCircuitProfile[qco]`
captures gate count, depth, width, arity census and the circuit hash for
artifact identity. Missing vendor telemetry becomes `Missing["VendorWithheld"]`
automatically — leave it that way.
