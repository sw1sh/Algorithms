---
Template: Symbol
Name: QuantumCircuitProfile
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/QuantumCircuitProfile
Keywords: [quantum circuit, gate count, circuit depth, circuit hash, claim screening]
SeeAlso: [QuantumAdvantageClaim, QuantumAdvantageStatus, QuantumAdvantageAssumption, QuantumJobMeasurement]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [TheQuantumAdvantageLedger]
---

## Usage

<code>[QuantumCircuitProfile]()[*circuit*]</code> gives the structural statics of the quantum circuit *circuit* used for screening quantum-advantage claims.

## Details & Options

- The circuit is a `QuantumCircuitOperator` from the Wolfram/QuantumFramework paclet, which must be installed; the paclet is a dependency of this function only and is loaded on demand.
- The result is an association of the structural quantities that govern classical simulability and therefore claim screening:

| key | value |
|---|---|
| <code>"GateCount"</code> | number of elementary gates after decomposition |
| <code>"Depth"</code> | circuit depth |
| <code>"Width"</code> | number of qubits |
| <code>"ArityCensus"</code> | count of declared operators per arity |
| <code>"CircuitHash"</code> | content-derived circuit identity of the form `"WAR-QC-…"` |

- `"CircuitHash"` is the SHA-256 hash of the circuit's QASM form (falling back to its serialized operator), so the same circuit yields the same identity across sessions; it ties a claim's declared circuit to a checkable artifact.
- If the Wolfram/QuantumFramework paclet is not available, the message `QuantumCircuitProfile::noqf` is issued and `Failure["QuantumFrameworkUnavailable", …]` is returned.
- Input that is not a `QuantumCircuitOperator` is returned unevaluated.

## Basic Examples

Load the ledger together with the quantum framework it profiles:

```wl
Needs["Wolfram`QuantumFramework`"]
```

A Bell-pair circuit from the Wolfram/QuantumFramework paclet:

```wl
circuit = QuantumCircuitOperator[{"H" -> 1, "CNOT" -> {1, 2}}]
```

<!-- => the circuit operator, displayed as a circuit diagram -->

Its structural profile:

```wl
QuantumCircuitProfile[circuit]
```

<!-- => <|"GateCount" -> 2, "Depth" -> 2, "Width" -> 2, "ArityCensus" -> <|1 -> 1, 2 -> 1|>, "CircuitHash" -> "WAR-QC-9ebeea499dab05ae"|> -->

## Scope

A three-qubit GHZ-preparation circuit:

```wl
QuantumCircuitProfile[
 QuantumCircuitOperator[{"H" -> 1, "CNOT" -> {1, 2}, "CNOT" -> {2, 3}}]]
```

<!-- => <|"GateCount" -> 3, "Depth" -> 3, "Width" -> 3, "ArityCensus" -> <|1 -> 1, 2 -> 2|>, "CircuitHash" -> "WAR-QC-3508a01fe2c03c1a"|> -->

---

The arity census counts the operators as declared, while the gate count reflects the decomposition into elementary gates:

```wl
QuantumCircuitProfile[
 QuantumCircuitOperator[{"H" -> 1, "T" -> 1, "Toffoli" -> {1, 2, 3}}]]
```

<!-- => <|"GateCount" -> 17, "Depth" -> 3, "Width" -> 3, "ArityCensus" -> <|1 -> 2, 3 -> 1|>, "CircuitHash" -> "WAR-QC-…"|>; the Toffoli decomposes into 15 elementary gates -->

## Properties and Relations

The circuit hash is a stable content identity; two independent constructions of the same circuit agree:

```wl
QuantumCircuitProfile[QuantumCircuitOperator[{"H" -> 1, "CNOT" -> {1, 2}}]]["CircuitHash"] ===
 QuantumCircuitProfile[QuantumCircuitOperator[{"H" -> 1, "CNOT" -> {1, 2}}]]["CircuitHash"]
```

<!-- => True -->

## Possible Issues

Input that is not a `QuantumCircuitOperator` is returned unevaluated:

```wl
QuantumCircuitProfile[{"H" -> 1, "CNOT" -> {1, 2}}]
```

<!-- => the input, unevaluated -->
