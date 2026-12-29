---
Template: Symbol
Name: MachineProfile
Context: Wolfram`Algorithms`
Paclet: Wolfram/Algorithms
URI: Wolfram/Algorithms/ref/MachineProfile
Keywords: [hardware descriptor, machine identity, cpu topology, cache hierarchy, benchmarking]
SeeAlso: [MachineState, MachineCeilings, AlgorithmBenchmark, AlgorithmCalibrate]
RelatedGuides: [WolframAlgorithms]
RelatedTutorials: [BenchmarkingAnAlgorithm]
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
| <code>"CacheLine"</code> | cache-line size |
| <code>"Memory"</code> | installed physical memory |
| <code>"Mitigations"</code> | CPU-vulnerability mitigation status (Linux only) |
| <code>"Virtualization"</code> | detected hypervisor information, or `None` on bare metal |
| <code>"TopologyTrust"</code> | `"Trusted"` on bare metal, `"Untrusted"` under virtualization |
| <code>"DescriptorSource"</code> | the facility that supplied the fields, e.g. `"Sysctl"` |
| <code>"RawDump"</code> | compressed raw detection output, for audit |
| <code>"MachineID"</code> | stable machine identity derived from the hardware tuple |

- The descriptor also records `"SystemID"`, `"OperatingSystem"` and `"KernelVersion"` of the session that detected it, and a `"Class"` field (currently always `"CPU"`).
- `"Cores"` and `"CacheHierarchy"` are associations keyed by core type, so hybrid CPUs are described per cluster: Apple Silicon reports `"Performance"` and `"Efficiency"` levels, uniform CPUs a single `"Default"` level.
- Every size in the descriptor is a <code>[Quantity]()</code> in bytes: `"Memory"`, `"CacheLine"`, and the `"L1Data"`, `"L1Instruction"` and `"L2"` entries of the cache hierarchy. Core counts and `"CoresPerL2"` are dimensionless and stay plain numbers.
- Machine identity is two-level: `"MachineID"` hashes only the stable hardware tuple (the model, CPU family, architecture, core topology, cache hierarchy and installed memory), so it survives reboots and OS updates, while volatile state such as the OS build, frequency governor, load and process memory is reported separately by <code>[MachineState]()</code> and recorded alongside each measurement.
- The identity is hashed from the raw detected values, before any size gains a unit, so the ids of existing records are unaffected by how a size is presented.
- `"MachineID"` has the form `"WAR-M-"` followed by 16 hexadecimal digits of a SHA-256 hash of the hardware tuple.
- Detection uses `sysctl` on macOS, `lscpu`, procfs and sysfs on Linux, and kernel built-ins such as `$ProcessorCount` elsewhere; the facility used is recorded in `"DescriptorSource"`.
- Fields the platform does not expose are `Missing[…]`; Apple Silicon, for example, exposes no microcode revision.
- The descriptor is detected once per session and cached; <code>[MachineProfile]()["Refresh"]</code> re-detects.
- Measured records such as those of <code>[MachineCeilings]()</code> are keyed by `"MachineID"`.

## Basic Examples

Core topology, cache hierarchy and identity of the current machine; the values are machine-dependent:

```wl
KeyTake[MachineProfile[], {"Cores", "CacheHierarchy", "MachineID"}]
```

<!-- => <|"Cores" -> <|"Performance" -> <|"PhysicalCores" -> 12, "LogicalCores" -> 12|>, "Efficiency" -> <|"PhysicalCores" -> 4, "LogicalCores" -> 4|>|>, "CacheHierarchy" -> <|"Performance" -> <|"L1Data" -> Quantity[131072, "Bytes"], "L1Instruction" -> Quantity[196608, "Bytes"], "L2" -> Quantity[16777216, "Bytes"], "CoresPerL2" -> 6|>, "Efficiency" -> <|"L1Data" -> Quantity[65536, "Bytes"], "L1Instruction" -> Quantity[131072, "Bytes"], "L2" -> Quantity[4194304, "Bytes"], "CoresPerL2" -> 4|>|>, "MachineID" -> "WAR-M-d432d060eaab72e5"|> (on this M3 Max) -->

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

<!-- => {"SystemID", "OperatingSystem", "KernelVersion", "Class", "Model", "CPUFamily", "Architecture", "MicrocodeOrFirmware", "Cores", "CacheHierarchy", "CacheLine", "Memory", "Virtualization", "TopologyTrust", "DescriptorSource", "RawDump", "MachineID"} -->

---

The installed physical memory, as a quantity:

```wl
MachineProfile[]["Memory"]
```

<!-- => Quantity[51539607552, "Bytes"] (48 GiB on this machine) -->

---

A size in bytes converts like any other quantity:

```wl
UnitConvert[MachineProfile[]["Memory"], "Gibibytes"]
```

<!-- => Quantity[48, "Gibibytes"] -->

---

The cache-line size of the machine:

```wl
MachineProfile[]["CacheLine"]
```

<!-- => Quantity[128, "Bytes"] (machine-dependent) -->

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

<!-- => {"OSBuild", "LoadAverage", "LoadPerCore", "WolframVersion", "ProcessMemory", "Timestamp"} (on macOS) -->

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
