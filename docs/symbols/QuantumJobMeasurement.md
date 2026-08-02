---
Template: Symbol
Name: QuantumJobMeasurement
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/QuantumJobMeasurement
Keywords: [quantum job, QPU cost, quantum seconds, shots, measurement record, IBM Quantum]
SeeAlso: [QuantumAdvantageClaim, QuantumAdvantageStatus, QuantumAdvantageAssumption, QuantumCircuitProfile]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[QuantumJobMeasurement]()[*job*]</code> gives a measurement record carrying the quantum-side cost fields of the quantum hardware job *job*.

## Details & Options

- The job is an `IBMJob` from the Wolfram/QuantumFramework paclet, obtained from `IBMJobSubmit` after connecting with `ServiceConnect["IBMQuantumPlatform"]`.
- The result is an association of the quantum-side cost fields a claim ledger needs:

| key | value |
|---|---|
| <code>"SchemaVersion"</code> | `1` |
| <code>"MachineClass"</code> | `"QPU"` |
| <code>"Backend"</code> | the backend the job ran on |
| <code>"Status"</code> | the job's status |
| <code>"QuantumSeconds"</code> | billed quantum execution time |
| <code>"Cost"</code> | the job's reported cost |
| <code>"DurationSeconds"</code> | wall-clock duration |
| <code>"Timestamps"</code> | the job's lifecycle timestamps |
| <code>"Shots"</code> | number of shots executed |
| <code>"Primitive"</code> | the primitive the job ran (`"sampler"` or `"estimator"`) |
| <code>"CostBasis"</code> | `"Measured"` |
| <code>"Timestamp"</code> | the UTC time the record was taken |

- A cost field the vendor API does not return is recorded as `Missing["VendorWithheld"]`, and an unavailable primitive as `Missing["NotMeasured"]`, so absence stays queryable data.
- `"CostBasis"` is always `"Measured"`: the record describes an executed job, never an estimate or an extrapolation.
- The record is suitable as the quantum-side cost evidence of a claim registered with <code>[QuantumAdvantageClaim]()</code>.
- Input that is not an `IBMJob` is returned unevaluated.

## Basic Examples

Submit a small circuit to IBM Quantum hardware (requires an IBM Quantum account):

```wl
#| eval: false
Needs["Wolfram`Algorithms`"]
Needs["Wolfram`QuantumFramework`"]
ServiceConnect["IBMQuantumPlatform"];
job = IBMJobSubmit[QuantumCircuitOperator[{"H" -> 1, "CNOT" -> {1, 2}}], "Shots" -> 1024]
```

<!-- => an IBMJob object carrying the job ID, backend and primitive -->

The measurement record of the job:

```wl
#| eval: false
QuantumJobMeasurement[job]
```

<!-- => <|"SchemaVersion" -> 1, "MachineClass" -> "QPU", "Backend" -> "ibm_torino", "Status" -> "DONE", "QuantumSeconds" -> …, "Cost" -> …, "DurationSeconds" -> …, "Timestamps" -> …, "Shots" -> 1024, "Primitive" -> "sampler", "CostBasis" -> "Measured", "Timestamp" -> DateObject[…, UTC]|> -->

## Scope

A quantity the vendor withholds is recorded as an explicit missingness value:

```wl
#| eval: false
QuantumJobMeasurement[job]["QuantumSeconds"]
```

<!-- => the billed quantum seconds, or Missing["VendorWithheld"] when the API does not expose them -->

---

The record always carries a measured cost basis:

```wl
#| eval: false
QuantumJobMeasurement[job]["CostBasis"]
```

<!-- => "Measured" -->

## Possible Issues

Input that is not an `IBMJob` is returned unevaluated:

```wl
QuantumJobMeasurement[42]
```

<!-- => the input, unevaluated -->
