---
Template: Symbol
Name: MachineState
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/MachineState
Keywords: [machine state, os build, governor, provenance, benchmarking]
SeeAlso: [MachineProfile, MachineCeilings, AlgorithmBenchmark]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[MachineState]()[]</code> gives the volatile state of the current machine that is recorded alongside each measurement.

## Details & Options

- <code>[MachineState]()[]</code> returns an association of state that can change between measurements on the same hardware.
- The state contains the following fields:

| field | contents |
|---|---|
| <code>"OSBuild"</code> | operating-system build identifier |
| <code>"Governor"</code> | CPU frequency-scaling governor (Linux only) |
| <code>"WolframVersion"</code> | the `$Version` of the measuring kernel |
| <code>"ProcessMemoryBytes"</code> | memory in use by the kernel process, as in `MemoryInUse` |
| <code>"Timestamp"</code> | the moment of the snapshot, as a UTC `DateObject` |

- Fields that cannot be read on the current operating system are omitted rather than reported as `Missing`; macOS, for example, exposes no frequency governor.
- Machine identity is two-level: the stable hardware tuple is hashed into the `"MachineID"` of <code>[MachineProfile]()</code>, while <code>[MachineState]()</code> carries the volatile remainder, so the identity is unchanged across OS updates.
<!-- rationale: hashing patch-level state into the identity would orphan existing measurements at every OS update -->

- Measurement records such as those of <code>[MachineCeilings]()</code> embed a `"MachineState"` snapshot taken at measurement time.
- The state is re-read on every call; nothing is cached.

## Basic Examples

The volatile state of the current machine; the values are machine- and session-dependent:

```wl
Needs["Wolfram`Algorithms`"]
MachineState[]
```

<!-- => <|"OSBuild" -> "25F84", "WolframVersion" -> "15.0.0 for Mac OS X ARM (64-bit) (May 19, 2026)", "ProcessMemoryBytes" -> 148437608, "Timestamp" -> DateObject[..., "Instant", "Gregorian", 0.]|> (on this macOS machine) -->

## Scope

The operating-system build identifier:

```wl
MachineState[]["OSBuild"]
```

<!-- => "25F84" (machine-dependent) -->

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

<!-- => {"OSBuild", "WolframVersion", "ProcessMemoryBytes", "Timestamp"} -->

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
