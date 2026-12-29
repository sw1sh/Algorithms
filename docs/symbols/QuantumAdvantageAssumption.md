---
Template: Symbol
Name: QuantumAdvantageAssumption
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/QuantumAdvantageAssumption
Keywords: [hardness assumption, quantum advantage, attack model, adversary bound, assumption break]
SeeAlso: [QuantumAdvantageClaim, QuantumAdvantageStatus, QuantumCircuitProfile, QuantumJobMeasurement]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [TheQuantumAdvantageLedger]
---

## Usage

<code>[QuantumAdvantageAssumption]()[*fields*]</code> registers a hardness assumption as a versioned record and returns the stored record with its store ID.

<code>[QuantumAdvantageAssumption]()[*field* -> *value*, …]</code> accepts the fields as a plain option sequence or a list of rules; the available fields are listed by <code>Options[QuantumAdvantageAssumption]</code>.

## Details & Options

- An assumption is a first-class object with its own status: when it weakens or breaks, every claim referencing it re-derives against the new state rather than standing on a silently invalidated premise.
- The result is the stored record: the given fields together with `"Type" -> "Assumption"`, defaults for the unspecified fields, a UTC `"Registered"` timestamp and a content-derived `"ID"` beginning with `"WAR-QX-"`.
- `"Kind"` places the assumption in the four-way taxonomy of verifiable-advantage senses, which differ in how their guarantees decay:

| kind | meaning |
|---|---|
| <code>"B1"</code> | information-theoretic soundness, typically with an inefficient verifier |
| <code>"B2"</code> | standard-assumption interactive protocol; decays only if the assumption breaks |
| <code>"B3"</code> | nonstandard assumption bounding the adversary's compute; decays continuously with the classical frontier |
| <code>"B4"</code> | planted secret with no security reduction |

- `"AttackModel"` records the axis along which the assumption can fall (`"KeyExtraction"`, `"Simulation"` or `"Spoofing"`) independently of the hardness assumption itself.
- `"AdversaryBound"` records an explicit bound on the adversary, such as a compute budget or a time window; it defaults to `Missing["NotApplicableToModality"]`.
- `"Status"` is one of `"Standing"`, `"Weakened"` or `"Broken"` and defaults to `"Standing"`.
- `"Kind"` and `"AttackModel"` default to `Missing["NotMeasured"]`, recording that the classification was not made rather than silently omitting it.
- A claim registered with <code>[QuantumAdvantageClaim]()</code> references assumptions through its `"Assumes"` field, a list of assumption IDs; <code>[QuantumAdvantageStatus]()</code> reports referenced assumptions with `"Status" -> "Broken"` under `"AssumptionHealth"`.

## Basic Examples

Register a standard cryptographic hardness assumption:

```wl
QuantumAdvantageAssumption[<|
  "Name" -> "LWE hardness",
  "Kind" -> "B2",
  "AttackModel" -> "KeyExtraction",
  "Statement" -> "no polynomial-time classical algorithm solves learning with errors"|>]
```

<!-- => the stored record, with "Status" -> "Standing", "AdversaryBound" -> Missing["NotApplicableToModality"] and an "ID" of the form "WAR-QX-…" -->

---

A time-bounded assumption carries its adversary bound explicitly:

```wl
QuantumAdvantageAssumption[<|
  "Name" -> "RCS simulation hardness, time-bounded",
  "Kind" -> "B3",
  "AttackModel" -> "Spoofing",
  "AdversaryBound" -> "4 Frontier-class machines running best-known attacks",
  "Statement" -> "no classical adversary within the bound spoofs the sampling test"|>]
```

<!-- => the stored record with the explicit "AdversaryBound" -->

## Scope

### Status propagation

Register a broken planted-secret assumption:

```wl
iqp = QuantumAdvantageAssumption[<|
  "Name" -> "IQP planted-secret hardness",
  "Kind" -> "B4",
  "AttackModel" -> "KeyExtraction",
  "Status" -> "Broken",
  "BreakEvidence" -> "secret vector extracted while simulation hardness stood"|>]
```

<!-- => the stored record with "Status" -> "Broken" -->

A claim resting on it reports the break in its derived status:

```wl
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

### Defaults

Unclassified fields are recorded as missing rather than dropped:

```wl
minimal = QuantumAdvantageAssumption[<|"Name" -> "anti-concentration conjecture"|>];
KeyTake[minimal, {"Kind", "AttackModel", "Status"}]
```

<!-- => <|"Kind" -> Missing["NotMeasured"], "AttackModel" -> Missing["NotMeasured"], "Status" -> "Standing"|> -->

## Possible Issues

No field is required, so an assumption without a name or a statement is stored too:

```wl
QuantumAdvantageAssumption[{"Kind" -> "B2"}]
```

<!-- => the stored record: "Kind" -> "B2" and the defaults, with no "Name" -->

---

Input that is not a set of fields is returned unevaluated:

```wl
QuantumAdvantageAssumption["LWE hardness"]
```

<!-- => QuantumAdvantageAssumption["LWE hardness"] -->
