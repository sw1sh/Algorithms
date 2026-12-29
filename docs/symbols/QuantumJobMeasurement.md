---
Template: Symbol
Name: QuantumJobMeasurement
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/QuantumJobMeasurement
Keywords: [quantum job, QPU cost, quantum time, shots, measurement record, IBM Quantum]
SeeAlso: [QuantumAdvantageClaim, QuantumAdvantageStatus, QuantumAdvantageAssumption, QuantumCircuitProfile]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [TheQuantumAdvantageLedger]
---

## Usage

<code>[QuantumJobMeasurement]()[*job*]</code> gives a measurement record carrying the quantum-side cost fields of the quantum hardware job *job*.

## Details & Options

- The job is an `IBMJob` from the Wolfram/QuantumFramework paclet, obtained from `IBMJobSubmit` after connecting with `ServiceConnect["IBMQuantumPlatform"]`.
- The result is an association of the quantum-side cost fields a claim ledger needs:

| key | value |
|---|---|
| <code>"SchemaVersion"</code> | `2` |
| <code>"MachineClass"</code> | `"QPU"` |
| <code>"Backend"</code> | the backend the job ran on |
| <code>"Status"</code> | the job's status |
| <code>"QuantumTime"</code> | billed quantum execution time |
| <code>"Cost"</code> | the processor time the vendor bills the job at |
| <code>"Duration"</code> | wall-clock duration |
| <code>"Timestamps"</code> | the job's lifecycle timestamps |
| <code>"Shots"</code> | number of shots executed |
| <code>"Primitive"</code> | the primitive the job ran (`"sampler"` or `"estimator"`) |
| <code>"CostBasis"</code> | `"Measured"` |
| <code>"Timestamp"</code> | the UTC time the record was taken |

- `"QuantumTime"`, `"Cost"` and `"Duration"` are times and are recorded as <code>[Quantity]()</code> objects in seconds, whether the vendor reported a quantity or a bare number. `"Shots"` is a count and stays a plain number.
- A cost field the vendor API does not return is recorded as `Missing["VendorWithheld"]`, and an unavailable primitive as `Missing["NotMeasured"]`, so absence stays queryable data. A withheld field keeps its `Missing` and is never given a unit: there is no quantity of a measurement that was not taken.
- `"CostBasis"` is always `"Measured"`: the record describes an executed job, never an estimate or an extrapolation.
- The record is suitable as the quantum-side cost evidence of a claim registered with <code>[QuantumAdvantageClaim]()</code>.
- Input that is not an `IBMJob` is returned unevaluated.

## Basic Examples

Submit a small circuit to IBM Quantum hardware (requires an IBM Quantum account):

```wl
#| eval: false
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

<!-- => <|"SchemaVersion" -> 2, "MachineClass" -> "QPU", "Backend" -> "ibm_torino", "Status" -> "DONE", "QuantumTime" -> Quantity[…, "Seconds"], "Cost" -> Quantity[…, "Seconds"], "Duration" -> Quantity[…, "Seconds"], "Timestamps" -> …, "Shots" -> 1024, "Primitive" -> "sampler", "CostBasis" -> "Measured", "Timestamp" -> DateObject[…, UTC]|> -->

## Scope

The billed quantum execution time carries its unit; a value the vendor withholds is recorded as an explicit missingness value instead:

```wl
#| eval: false
QuantumJobMeasurement[job]["QuantumTime"]
```

<!-- => Quantity[…, "Seconds"], or Missing["VendorWithheld"] when the API does not expose it -->

---

The number of shots is a count, so it carries no unit:

```wl
#| eval: false
QuantumJobMeasurement[job]["Shots"]
```

<!-- => 1024 -->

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
