---
Template: Symbol
Name: MachineProfile
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/MachineProfile
Keywords: [hardware descriptor, machine identity, cpu topology, cache hierarchy, benchmarking]
SeeAlso: [MachineState, MachineCeilings, AlgorithmBenchmark, AlgorithmCalibrate]
RelatedGuides: [WolframAlgorithms]
---

## Usage

<code>[MachineProfile]()[]</code> gives a structured hardware descriptor of the current machine, including a stable machine identity `"MachineID"`.

<code>[MachineProfile]()["Refresh"]</code> discards the session cache and re-detects the hardware.

## Details & Options

- <code>[MachineProfile]()[]</code> returns an association describing the CPU, core topology, cache hierarchy and memory of the machine the kernel is running on.
- The descriptor contains the following fields:

| field | contents |
|---|---|
| <code>"Model"</code> | CPU brand string, e.g. `"Apple M3 Max"` |
| <code>"CPUFamily"</code> | vendor CPU-family identifier, where exposed |
| <code>"Architecture"</code> | processor type, as in `$ProcessorType` |
| <code>"MicrocodeOrFirmware"</code> | microcode revision, where the platform exposes one |
| <code>"Cores"</code> | physical and logical core counts, per core type |
| <code>"CacheHierarchy"</code> | cache sizes and sharing, per core type |
| <code>"CacheLineBytes"</code> | cache-line size in bytes |
| <code>"MemoryBytes"</code> | installed physical memory in bytes |
| <code>"Mitigations"</code> | CPU-vulnerability mitigation status (Linux only) |
| <code>"Virtualization"</code> | detected hypervisor information, or `None` on bare metal |
| <code>"TopologyTrust"</code> | `"Trusted"` on bare metal, `"Untrusted"` under virtualization |
| <code>"DescriptorSource"</code> | the facility that supplied the fields, e.g. `"Sysctl"` |
| <code>"RawDump"</code> | compressed raw detection output, for audit |
| <code>"MachineID"</code> | stable machine identity derived from the hardware tuple |

- The descriptor also records `"SystemID"`, `"OperatingSystem"` and `"KernelVersion"` of the session that detected it, and a `"Class"` field (currently always `"CPU"`).
- `"Cores"` and `"CacheHierarchy"` are associations keyed by core type, so hybrid CPUs are described per cluster: Apple Silicon reports `"Performance"` and `"Efficiency"` levels, uniform CPUs a single `"Default"` level.
- Machine identity is two-level: `"MachineID"` hashes only the stable hardware tuple (`"Model"`, `"CPUFamily"`, `"Architecture"`, `"Cores"`, `"CacheHierarchy"`, `"MemoryBytes"`), so it survives reboots and OS updates, while volatile state such as the OS build, frequency governor and process memory is reported separately by <code>[MachineState]()</code> and recorded alongside each measurement.
- `"MachineID"` has the form `"WAR-M-"` followed by 16 hexadecimal digits of a SHA-256 hash of the hardware tuple.
- Detection uses `sysctl` on macOS, `lscpu`, procfs and sysfs on Linux, and kernel built-ins such as `$ProcessorCount` elsewhere; the facility used is recorded in `"DescriptorSource"`.
- Fields the platform does not expose are `Missing[…]`; Apple Silicon, for example, exposes no microcode revision.
- The descriptor is detected once per session and cached; <code>[MachineProfile]()["Refresh"]</code> re-detects.
- Measured records such as those of <code>[MachineCeilings]()</code> are keyed by `"MachineID"`.

## Basic Examples

Core topology, cache hierarchy and identity of the current machine; the values are machine-dependent:

```wl
Needs["Wolfram`Algorithms`"]
KeyTake[MachineProfile[], {"Cores", "CacheHierarchy", "MachineID"}]
```

<!-- => <|"Cores" -> <|"Performance" -> <|"PhysicalCores" -> 12, "LogicalCores" -> 12|>, "Efficiency" -> <|"PhysicalCores" -> 4, "LogicalCores" -> 4|>|>, "CacheHierarchy" -> <|"Performance" -> <|"L1DataBytes" -> 131072, "L1InstructionBytes" -> 196608, "L2Bytes" -> 16777216, "CoresPerL2" -> 6|>, "Efficiency" -> <|"L1DataBytes" -> 65536, "L1InstructionBytes" -> 131072, "L2Bytes" -> 4194304, "CoresPerL2" -> 4|>|>, "MachineID" -> "WAR-M-d432d060eaab72e5"|> (on this M3 Max) -->

---

The CPU model of the current machine:

```wl
MachineProfile[]["Model"]
```

<!-- => "Apple M3 Max" (machine-dependent) -->

## Scope

The full set of descriptor fields:

```wl
Keys[MachineProfile[]]
```

<!-- => {"SystemID", "OperatingSystem", "KernelVersion", "Class", "Model", "CPUFamily", "Architecture", "MicrocodeOrFirmware", "Cores", "CacheHierarchy", "CacheLineBytes", "MemoryBytes", "Virtualization", "TopologyTrust", "DescriptorSource", "RawDump", "MachineID"} -->

---

The installed physical memory in bytes:

```wl
MachineProfile[]["MemoryBytes"]
```

<!-- => 51539607552 (48 GiB on this machine) -->

---

Provenance fields record how the descriptor was obtained and whether the reported topology can be trusted:

```wl
KeyTake[MachineProfile[], {"DescriptorSource", "TopologyTrust"}]
```

<!-- => <|"DescriptorSource" -> "Sysctl", "TopologyTrust" -> "Trusted"|> -->

---

Re-detecting on unchanged hardware reproduces the same machine identity:

```wl
MachineProfile["Refresh"]["MachineID"] === MachineProfile[]["MachineID"]
```

<!-- => True -->

## Properties and Relations

Ceilings records measured by <code>[MachineCeilings]()</code> are keyed by the machine identity:

```wl
MachineCeilings[]["Machine"] === MachineProfile[]["MachineID"]
```

<!-- => True -->

---

Volatile state that is deliberately not hashed into the identity is reported by <code>[MachineState]()</code>:

```wl
Keys[MachineState[]]
```

<!-- => {"OSBuild", "WolframVersion", "ProcessMemoryBytes", "Timestamp"} (on macOS) -->

## Possible Issues

Fields the platform does not expose are `Missing`; Apple Silicon exposes no microcode revision:

```wl
MachineProfile[]["MicrocodeOrFirmware"]
```

<!-- => Missing["NotExposed", "AppleSilicon"] (machine-dependent) -->

---

Anything other than the documented argument forms is returned unevaluated:

```wl
MachineProfile["All"]
```

<!-- => MachineProfile["All"], unevaluated -->
