---
Template: Symbol
Name: QuantumAdvantageClaim
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/QuantumAdvantageClaim
Keywords: [quantum advantage, claim registration, admission tier, missingness, verification sense, refutation edge]
SeeAlso: [QuantumAdvantageStatus, QuantumAdvantageAssumption, QuantumCircuitProfile, QuantumJobMeasurement]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [TheQuantumAdvantageLedger]
---

## Usage

<code>[QuantumAdvantageClaim]()[*fields*]</code> registers a quantum-advantage claim record from the association *fields* and returns the stored record with its admission tier and store ID.

<code>[QuantumAdvantageClaim]()[*field* -> *value*, …]</code> accepts the fields as a plain option sequence or a list of rules; the available fields are listed by <code>Options[QuantumAdvantageClaim]</code>.

<code>[QuantumAdvantageClaim]()[<|"Edge" -> *kind*, …|>]</code> registers a relation of the given kind between claims.

## Details & Options

- <code>[QuantumAdvantageClaim]()</code> validates the enum fields of a claim, grades it into an admission tier, freezes its coverage axes and appends the record to the append-only local claim store under `$AlgorithmsDataDirectory`.
- The result is the stored record: the given fields together with `"Type"`, `"AdmissionTier"`, `"CoverageAxes"`, a UTC `"Registered"` timestamp and a content-derived `"ID"` beginning with `"WAR-Q-"` for claims and `"WAR-QE-"` for edges.
- The mandatory fields for admission are `"Task"`, `"Claimant"`, `"Date"`, `"ClaimedTerminology"`, `"VerificationSense"` and `"CostBasis"`; a claim missing any of them returns `Failure["MissingRequiredFields", …]` listing the absent fields.
- `"ClaimedTerminology"` carries the claimant's own words, verbatim; `"VerificationSense"` is the sense in which the claim is mechanically verified, so the divergence between marketing and semantics is queryable data rather than an argument.
- `"VerificationSense"` is a mandatory enum with no default:

| verification sense | meaning |
|---|---|
| <code>"ClassicallyCheckableWitness"</code> | the result carries a witness a classical verifier checks directly |
| <code>"ClassicalSimulationAgreement"</code> | agreement with a classical simulation of the same instance |
| <code>"CrossDeviceConsistency"</code> | the same observable agrees on architecturally unrelated hardware |
| <code>"VariationalUpperBound"</code> | comparison against a variational classical upper bound |
| <code>"ErrorMitigatedEstimate"</code> | error bars derived from error mitigation |
| <code>"CryptographicProofOfQuantumness"</code> | a cryptographic protocol sound against classical provers |
| <code>"None"</code> | no verification claimed |

- `"CostBasis"` must be an association assigning both `"Quantum"` and `"Classical"` one of `"Measured"`, `"Extrapolated"`, `"ResourceEstimate"` or `"AnalyticBound"`, so a measured quantum run and an extrapolated classical estimate are never conflated in one field.
- Admission is tiered, not gating: the evidence fields `"ArtifactsDeposited"`, `"AccuracyTarget"`, `"QuantumCost"`, `"ClassicalBaseline"` and `"CoverageAxes"` grade the tier rather than reject the claim.

| admission tier | condition |
|---|---|
| <code>"Registered"</code> | all mandatory fields present; some evidence field absent or carrying a missingness value |
| <code>"EvidenceComplete"</code> | every evidence field present with a concrete value |
| <code>"AuditGrade"</code> | evidence-complete with an `"Attestation"` field |

- An evidence field may be given as an explicit missingness value, so absence is recorded as queryable data:

| missingness value | meaning |
|---|---|
| <code>Missing["NotMeasured"]</code> | the quantity was never measured |
| <code>Missing["VendorWithheld"]</code> | the vendor does not expose the quantity |
| <code>Missing["PhysicallyUnobtainable"]</code> | the quantity cannot be obtained at the claimed scale |
| <code>Missing["NotApplicableToModality"]</code> | the quantity is meaningless for the hardware modality |

- `"CoverageAxes"`, the region of instance space the claim covers, freeze at registration and default to `Missing["NotMeasured"]`; post-hoc axes are registered as a new claim linked by a `"Narrows"` edge.
- An association containing an `"Edge"` key registers a relation record instead of a claim; `"From"` and `"To"` carry the related claim IDs, and a `"Contests"` edge may carry a `"Strength"` field.

| edge kind | meaning |
|---|---|
| <code>"Contests"</code> | a classical challenge; `"Strength" -> "Strong"` refutes |
| <code>"Narrows"</code> | restricts the claim's covered region |
| <code>"Supersedes"</code> | the claim is replaced by a newer one |
| <code>"Dequantizes"</code> | a classical algorithm removes the claimed speedup retroactively |
| <code>"Attempted"</code> | a registered refutation attempt that failed |
| <code>"Corroborates"</code> | an independent reproduction |

- An invalid `"VerificationSense"`, `"CostBasis"` or `"Edge"` value issues a message and returns a `Failure` object.
- The current status of a registered claim is never stored; it is derived from the stored claims, edges and assumptions by <code>[QuantumAdvantageStatus]()</code>.

## Basic Examples

Register a claim from its mandatory fields:

```wl
claim = QuantumAdvantageClaim[<|
  "Task" -> "RandomCircuitSampling[70, 24]",
  "Claimant" -> "Example Lab",
  "Date" -> DateObject[{2026, 7, 1}],
  "ClaimedTerminology" -> "verified quantum advantage",
  "VerificationSense" -> "ClassicalSimulationAgreement",
  "CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "Extrapolated"|>|>]
```

<!-- => the stored record, with "AdmissionTier" -> "Registered", "CoverageAxes" -> Missing["NotMeasured"], a UTC "Registered" timestamp and an "ID" of the form "WAR-Q-…" -->

With every evidence field absent, the claim admits at the lowest tier:

```wl
claim["AdmissionTier"]
```

<!-- => "Registered" -->

The store ID is derived from the record's content:

```wl
claim["ID"]
```

<!-- => "WAR-Q-…" (a 32-hex-digit content hash) -->

## Scope

### Missingness vocabulary

A withheld quantity is recorded as an explicit missingness value rather than omitted:

```wl
gbs = QuantumAdvantageClaim[<|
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
  "CoverageAxes" -> <|"Modes" -> 216|>|>]
```

<!-- => the stored record; "QuantumCost" -> Missing["VendorWithheld"] is kept as data -->

The missingness value keeps the claim at the `"Registered"` tier without rejecting it:

```wl
gbs["AdmissionTier"]
```

<!-- => "Registered" -->

### Relation edges

Register the claim the edges point at:

```wl
gbs = QuantumAdvantageClaim[<|
  "Task" -> "GaussianBosonSampling[216]",
  "Claimant" -> "Photon Works",
  "Date" -> DateObject[{2026, 3, 2}],
  "ClaimedTerminology" -> "quantum computational advantage",
  "VerificationSense" -> "None",
  "CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "AnalyticBound"|>|>];
gbs["ID"]
```

<!-- => "WAR-Q-…" (a 32-hex-digit content hash) -->

Register a challenge against the stored claim as a `"Contests"` edge:

```wl
QuantumAdvantageClaim[<|"Edge" -> "Contests",
  "From" -> "WAR-Q-external-challenge",
  "To" -> gbs["ID"],
  "Strength" -> "Weak",
  "Method" -> "positive-P phase-space simulation"|>]
```

<!-- => the stored edge record, with "Type" -> "Edge", "Kind" -> "Contests" and an "ID" of the form "WAR-QE-…" -->

A failed refutation attempt is itself a first-class record:

```wl
QuantumAdvantageClaim[<|"Edge" -> "Attempted",
  "From" -> "WAR-Q-external-attempt",
  "To" -> gbs["ID"],
  "Method" -> "belief-propagation tensor networks",
  "Outcome" -> "did not reach the claimed instance"|>]
```

<!-- => the stored edge record with "Kind" -> "Attempted" -->

### Coverage axes

Axes not declared at registration are frozen as missing:

```wl
frozen = QuantumAdvantageClaim[<|
  "Task" -> "KickedIsingDynamics[127]",
  "Claimant" -> "Utility Example",
  "Date" -> DateObject[{2023, 6, 14}],
  "ClaimedTerminology" -> "evidence for the utility of quantum computing",
  "VerificationSense" -> "VariationalUpperBound",
  "CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "Extrapolated"|>|>];
frozen["CoverageAxes"]
```

<!-- => Missing["NotMeasured"] -->

## Applications

Record a claim whose own terminology and mechanical verification sense diverge:

```wl
trusted = QuantumAdvantageClaim[<|
  "Task" -> "ObservableEstimation[136]",
  "Claimant" -> "Cross-Platform Example",
  "Date" -> DateObject[{2026, 7, 15}],
  "ClaimedTerminology" -> "trusted quantum advantage",
  "VerificationSense" -> "CrossDeviceConsistency",
  "CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "Extrapolated"|>|>];
trusted["AdmissionTier"]
```

<!-- => "Registered" -->

The claimed terminology and the mechanically verified sense are separate queryable fields of the stored record:

```wl
KeyTake[trusted, {"ClaimedTerminology", "VerificationSense"}]
```

<!-- => <|"ClaimedTerminology" -> "trusted quantum advantage", "VerificationSense" -> "CrossDeviceConsistency"|> -->

---

Fields may be given as a plain option sequence, with rule lists for suboptions:

```wl
QuantumAdvantageClaim[
  "Task" -> "RCS-70q-d24", "Claimant" -> "vendor X", "Date" -> DateObject[{2026, 3, 1}],
  "ClaimedTerminology" -> "quantum supremacy",
  "VerificationSense" -> "ClassicalSimulationAgreement",
  "CostBasis" -> {"Quantum" -> "Measured", "Classical" -> "Extrapolated"}]["AdmissionTier"]
```

<!-- => "Registered" -->

## Possible Issues

A verification sense outside the enum is rejected with a message; the claimant's own words belong in `"ClaimedTerminology"`:

```wl
QuantumAdvantageClaim[<|
  "Task" -> "RandomCircuitSampling[70, 24]",
  "Claimant" -> "Example Lab",
  "Date" -> DateObject[{2026, 7, 1}],
  "ClaimedTerminology" -> "verified quantum advantage",
  "VerificationSense" -> "Verified",
  "CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "Measured"|>|>]
```

<!-- => Failure["InvalidVerificationSense", <|"Value" -> "Verified"|>], after the message QuantumAdvantageClaim::sense -->

---

A claim below the `"Registered"` tier fails admission, naming the absent mandatory fields:

```wl
QuantumAdvantageClaim[<|
  "Task" -> "RandomCircuitSampling[70, 24]",
  "Claimant" -> "Example Lab",
  "VerificationSense" -> "None",
  "CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "Measured"|>|>]
```

<!-- => Failure["MissingRequiredFields", <|"Fields" -> {"Date", "ClaimedTerminology"}|>] -->

---

A scalar cost basis is rejected; both sides must be graded separately:

```wl
QuantumAdvantageClaim[<|
  "Task" -> "RandomCircuitSampling[70, 24]",
  "Claimant" -> "Example Lab",
  "Date" -> DateObject[{2026, 7, 1}],
  "ClaimedTerminology" -> "verified quantum advantage",
  "VerificationSense" -> "None",
  "CostBasis" -> "Measured"|>]
```

<!-- => Failure["InvalidCostBasis", <|"Value" -> "Measured"|>], after the message QuantumAdvantageClaim::basis -->

---

An edge kind outside the six-kind vocabulary is rejected:

```wl
QuantumAdvantageClaim[<|"Edge" -> "refutes", "From" -> "WAR-Q-a", "To" -> "WAR-Q-b"|>]
```

<!-- => Failure["InvalidEdgeKind", <|"Value" -> "refutes"|>], after the message QuantumAdvantageClaim::edge -->

---

Input that is not an association of fields is returned unevaluated:

```wl
QuantumAdvantageClaim["a prose claim"]
```

<!-- => the input, unevaluated -->
