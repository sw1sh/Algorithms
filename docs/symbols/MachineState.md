---
Template: Symbol
Name: MachineState
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/MachineState
Keywords: [machine state, os build, governor, provenance, benchmarking]
SeeAlso: [MachineProfile, MachineCeilings, AlgorithmBenchmark]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BenchmarkingAnAlgorithm]
---

## Usage

<code>[MachineState]()[]</code> gives the volatile state of the current machine that is recorded alongside each measurement.

## Details & Options

- <code>[MachineState]()[]</code> returns an association of state that can change between measurements on the same hardware.
- The state contains the following fields:

| field | contents |
|---|---|
| <code>"OSBuild"</code> | operating-system build identifier |
| <code>"LoadAverage"</code> | one-minute system load average |
| <code>"LoadPerCore"</code> | that load average divided by the logical core count |
| <code>"Governor"</code> | CPU frequency-scaling governor (Linux only) |
| <code>"WolframVersion"</code> | the `$Version` of the measuring kernel |
| <code>"ProcessMemory"</code> | memory in use by the kernel process, as in <code>[MemoryInUse]()</code> |
| <code>"Timestamp"</code> | the moment of the snapshot, as a UTC `DateObject` |

- `"ProcessMemory"` is a <code>[Quantity]()</code> in bytes. The two load figures are dimensionless and stay plain numbers, `"LoadPerCore"` being a fraction of the logical core count.
- Fields that cannot be read on the current operating system are omitted rather than reported as `Missing`; macOS, for example, exposes no frequency governor.
- Machine identity is two-level: the stable hardware tuple is hashed into the `"MachineID"` of <code>[MachineProfile]()</code>, while <code>[MachineState]()</code> carries the volatile remainder, so the identity is unchanged across OS updates.
<!-- rationale: hashing patch-level state into the identity would orphan existing measurements at every OS update -->

- Measurement records such as those of <code>[MachineCeilings]()</code> embed a `"MachineState"` snapshot taken at measurement time.
- The state is re-read on every call; nothing is cached.

## Basic Examples

The volatile state of the current machine; the values are machine- and session-dependent:

```wl
MachineState[]
```

<!-- => <|"OSBuild" -> "25F84", "LoadAverage" -> 4.44, "LoadPerCore" -> 0.28, "WolframVersion" -> "15.0.1 for Mac OS X ARM (64-bit) (July 2, 2026)", "ProcessMemory" -> Quantity[165766784, "Bytes"], "Timestamp" -> DateObject[{2026, 8, 6, 15, 12, 44.43}, "Instant", "Gregorian", 0.]|> (on this macOS machine) -->

## Scope

The operating-system build identifier:

```wl
MachineState[]["OSBuild"]
```

<!-- => "25F84" (machine-dependent) -->

---

The memory the kernel process is using, as a quantity in bytes:

```wl
MachineState[]["ProcessMemory"]
```

<!-- => Quantity[165771240, "Bytes"] (session-dependent) -->

---

The load per logical core is a fraction, so it carries no unit:

```wl
MachineState[]["LoadPerCore"]
```

<!-- => 0.28 (machine- and moment-dependent) -->

---

The snapshot timestamp is a `DateObject` in the UTC time zone:

```wl
MachineState[]["Timestamp"]["TimeZone"]
```

<!-- => 0. -->

## Properties and Relations

Every ceilings record of <code>[MachineCeilings]()</code> embeds the machine state at measurement time:

```wl
Keys[MachineCeilings[]["MachineState"]]
```

<!-- => {"OSBuild", "WolframVersion", "ProcessMemory", "Timestamp"} (the keys of the snapshot the stored record was taken with) -->

## Possible Issues

Fields the current operating system does not expose are omitted; macOS reports no frequency governor:

```wl
KeyExistsQ[MachineState[], "Governor"]
```

<!-- => False (True on Linux) -->

---

<code>[MachineState]()</code> takes no arguments; a property name is not extracted and the call is returned unevaluated:

```wl
MachineState["OSBuild"]
```

<!-- => MachineState["OSBuild"], unevaluated -->
