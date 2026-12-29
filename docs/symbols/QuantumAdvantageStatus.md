---
Template: Symbol
Name: QuantumAdvantageStatus
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/QuantumAdvantageStatus
Keywords: [quantum advantage, derived status, refutation, claim ledger, assumption health]
SeeAlso: [QuantumAdvantageClaim, QuantumAdvantageAssumption, QuantumCircuitProfile, QuantumJobMeasurement]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [TheQuantumAdvantageLedger]
---

## Usage

<code>[QuantumAdvantageStatus]()[*id*]</code> derives the current status of the claim with store ID *id* from the stored claim, edge and assumption records.

## Details & Options

- The status is computed at query time against the local store; it is never stored as a fact, and the result carries an `"AsOf"` UTC timestamp recording when it was derived.
- Claims, edges and assumptions are registered with <code>[QuantumAdvantageClaim]()</code> and <code>[QuantumAdvantageAssumption]()</code>.
- The result is an association with the keys `"Claim"`, `"Status"`, `"AssumptionHealth"`, `"AdmissionTier"`, `"Edges"`, `"AsOf"` and `"Note"`.
- The edges considered are the stored edge records whose `"To"` field is the claim ID; each is reported under `"Edges"` as its ID and kind.
- `"Status"` is the first matching entry of a fixed precedence ladder:

| status | derived when |
|---|---|
| <code>"Dequantized"</code> | a `"Dequantizes"` edge points at the claim |
| <code>"Superseded"</code> | a `"Supersedes"` edge points at the claim |
| <code>"Refuted"</code> | a `"Contests"` edge with `"Strength" -> "Strong"` points at the claim |
| <code>"Narrowed"</code> | a `"Narrows"` or any `"Contests"` edge points at the claim |
| <code>"Unattackable"</code> | the claim's `"ArtifactsDeposited"` field is missing or `False` |
| <code>"Stale"</code> | no `"Attempted"` or `"Corroborates"` edge within 24 months of registration |
| <code>"Standing"</code> | none of the above |

- A claim without deposited artifacts is `"Unattackable"` rather than `"Standing"`: with nothing to attack, it can be neither reproduced nor refuted.
- Only registered `"Attempted"` and `"Corroborates"` edges reset the staleness clock.
- `"AssumptionHealth"` is `"Standing"` unless an assumption referenced by the claim's `"Assumes"` field has `"Status" -> "Broken"`, in which case the broken assumption IDs are listed.
- For an ID with no stored claim record, <code>[QuantumAdvantageStatus]()</code> returns `Missing["NotFound", id]`.

## Basic Examples

Register a claim with deposited artifacts and query its derived status:

```wl
claim = QuantumAdvantageClaim[<|
  "Task" -> "GaussianBosonSampling[216]",
  "Claimant" -> "Photon Works",
  "Date" -> DateObject[{2026, 3, 2}],
  "ClaimedTerminology" -> "quantum computational advantage",
  "VerificationSense" -> "None",
  "CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "AnalyticBound"|>,
  "ArtifactsDeposited" -> True,
  "AccuracyTarget" -> 0.5,
  "QuantumCost" -> Missing["VendorWithheld"],
  "ClassicalBaseline" -> "MPS at bond dimension 10000",
  "CoverageAxes" -> <|"Modes" -> 216|>|>];
QuantumAdvantageStatus[claim["ID"]]
```

<!-- => <|"Claim" -> "WAR-Q-…", "Status" -> "Standing", "AssumptionHealth" -> "Standing", "AdmissionTier" -> "Registered", "Edges" -> {}, "AsOf" -> DateObject[…, UTC], "Note" -> "derived at query time from the local store; never a stored fact"|> -->

---

A claim with no deposited artifacts derives as unattackable rather than standing:

```wl
willow = QuantumAdvantageClaim[<|
  "Task" -> "RandomCircuitSampling[105, 40]",
  "Claimant" -> "Artifact-Free Example",
  "Date" -> DateObject[{2024, 12, 9}],
  "ClaimedTerminology" -> "beyond-classical computation",
  "VerificationSense" -> "ErrorMitigatedEstimate",
  "CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "Extrapolated"|>|>];
QuantumAdvantageStatus[willow["ID"]]["Status"]
```

<!-- => "Unattackable" -->

## Scope

### Refutation by a Contests edge

Register an attackable claim:

```wl
claim = QuantumAdvantageClaim[<|
  "Task" -> "PeakedCircuitSampling[2000]",
  "Claimant" -> "Peaked Example",
  "Date" -> DateObject[{2025, 10, 20}],
  "ClaimedTerminology" -> "verifiable quantum advantage",
  "VerificationSense" -> "ClassicallyCheckableWitness",
  "CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "ResourceEstimate"|>,
  "ArtifactsDeposited" -> True,
  "AccuracyTarget" -> 0.9,
  "QuantumCost" -> Quantity[100, "Seconds"],
  "ClassicalBaseline" -> Missing["NotMeasured"],
  "CoverageAxes" -> <|"TwoQubitGates" -> 2000|>|>];
QuantumAdvantageStatus[claim["ID"]]["Status"]
```

<!-- => "Standing" -->

A strong Contests edge, a classical run beating the claimed instance, flips the derived status:

```wl
QuantumAdvantageClaim[<|"Edge" -> "Contests",
  "From" -> "WAR-Q-mpo-simulation",
  "To" -> claim["ID"],
  "Strength" -> "Strong",
  "Method" -> "MPO contraction exploiting the construction's symmetry"|>];
QuantumAdvantageStatus[claim["ID"]]["Status"]
```

<!-- => "Refuted" -->

The edge evidence is carried in the derived record:

```wl
QuantumAdvantageStatus[claim["ID"]]["Edges"]
```

<!-- => {<|"ID" -> "WAR-QE-…", "Kind" -> "Contests"|>} -->

### Narrowing

A Contests edge without strong strength only narrows the claim:

```wl
claim = QuantumAdvantageClaim[<|
  "Task" -> "QuantumAnnealingDynamics[567]",
  "Claimant" -> "Annealing Example",
  "Date" -> DateObject[{2025, 3, 12}],
  "ClaimedTerminology" -> "computational supremacy",
  "VerificationSense" -> "CrossDeviceConsistency",
  "CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "Extrapolated"|>,
  "ArtifactsDeposited" -> True,
  "AccuracyTarget" -> 0.05,
  "QuantumCost" -> Quantity[1, "Seconds"],
  "ClassicalBaseline" -> Missing["NotMeasured"],
  "CoverageAxes" -> <|"Lattices" -> {"square-cylindrical", "diamond-3D", "biclique"}|>|>];
QuantumAdvantageClaim[<|"Edge" -> "Contests",
  "From" -> "WAR-Q-tensor-network-challenge",
  "To" -> claim["ID"],
  "Strength" -> "Weak",
  "Cells" -> "square-cylindrical and diamond lattices only"|>];
QuantumAdvantageStatus[claim["ID"]]["Status"]
```

<!-- => "Narrowed" -->

### Assumption health

A broken hardness assumption surfaces in the derived record of every claim resting on it:

```wl
iqp = QuantumAdvantageAssumption[<|
  "Name" -> "IQP planted-secret hardness",
  "Kind" -> "B4",
  "AttackModel" -> "KeyExtraction",
  "Status" -> "Broken"|>];
claim = QuantumAdvantageClaim[<|
  "Task" -> "IQPSampling[300]",
  "Claimant" -> "Planted-Secret Example",
  "Date" -> DateObject[{2025, 5, 5}],
  "ClaimedTerminology" -> "cryptographically verified quantumness",
  "VerificationSense" -> "CryptographicProofOfQuantumness",
  "CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "AnalyticBound"|>,
  "ArtifactsDeposited" -> True,
  "AccuracyTarget" -> 0.9,
  "QuantumCost" -> Quantity[30, "Seconds"],
  "ClassicalBaseline" -> Missing["NotMeasured"],
  "CoverageAxes" -> <|"Qubits" -> 300|>,
  "Assumes" -> {iqp["ID"]}|>];
QuantumAdvantageStatus[claim["ID"]]["AssumptionHealth"]
```

<!-- => <|"Broken" -> {"WAR-QX-…"}|> -->

## Properties and Relations

The derived record states its own epistemic standing:

```wl
claim = QuantumAdvantageClaim[<|
  "Task" -> "RandomCircuitSampling[53, 20]",
  "Claimant" -> "Sycamore-Class Example",
  "Date" -> DateObject[{2019, 10, 23}],
  "ClaimedTerminology" -> "quantum supremacy",
  "VerificationSense" -> "ClassicalSimulationAgreement",
  "CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "Extrapolated"|>|>];
QuantumAdvantageStatus[claim["ID"]]["Note"]
```

<!-- => "derived at query time from the local store; never a stored fact" -->

## Possible Issues

An ID with no stored claim record gives a missing value:

```wl
QuantumAdvantageStatus["WAR-Q-0000"]
```

<!-- => Missing["NotFound", "WAR-Q-0000"] -->

---

Input that is not a claim-ID string is returned unevaluated:

```wl
QuantumAdvantageStatus[42]
```

<!-- => the input, unevaluated -->
