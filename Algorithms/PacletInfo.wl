(* ::Package:: *)

PacletObject[<|
    "Name" -> "Wolfram/Algorithms",
    "Description" -> "A computable repository of algorithms: problems, implementations, fingerprints, measurements, and a quantum-advantage ledger",
    "Creator" -> "Nikolay Murzin",
    "PublisherID" -> "Wolfram",
    "Version" -> "0.1.0",
    "WolframVersion" -> "14.3+",
    "License" -> "MIT",
    "Keywords" -> {
        "algorithms", "benchmarking", "complexity", "performance",
        "hardware profiling", "quantum advantage", "algorithm selection"
    },
    "PrimaryContext" -> "Wolfram`Algorithms`",
    "Extensions" -> {
        {
            "Kernel",
            "Root" -> "Kernel",
            "Context" -> {{"Wolfram`Algorithms`", "Algorithms.wl"}},
            "Symbols" -> {
                "Wolfram`Algorithms`ComplexityBound",
                "Wolfram`Algorithms`ComplexityBoundQ",
                "Wolfram`Algorithms`ComplexityCompare",
                "Wolfram`Algorithms`ComplexityExponent",
                "Wolfram`Algorithms`MachineProfile",
                "Wolfram`Algorithms`MachineState",
                "Wolfram`Algorithms`MachineCeilings",
                "Wolfram`Algorithms`AlgorithmBenchmark",
                "Wolfram`Algorithms`AlgorithmCalibrate",
                "Wolfram`Algorithms`MeasurementStore",
                "Wolfram`Algorithms`BehavioralFingerprint",
                "Wolfram`Algorithms`BehavioralClassify",
                "Wolfram`Algorithms`AlgorithmData",
                "Wolfram`Algorithms`AlgorithmEntityStore",
                "Wolfram`Algorithms`AlgorithmProblem",
                "Wolfram`Algorithms`AlgorithmSearch",
                "Wolfram`Algorithms`AlgorithmSelect",
                "Wolfram`Algorithms`AlgorithmEquivalence",
                "Wolfram`Algorithms`ImplementationHash",
                "Wolfram`Algorithms`ComplexityConsistency",
                "Wolfram`Algorithms`AlgorithmBenchmarkRemote",
                "Wolfram`Algorithms`ExternalBenchmark",
                "Wolfram`Algorithms`QuantumAdvantageClaim",
                "Wolfram`Algorithms`QuantumAdvantageStatus",
                "Wolfram`Algorithms`QuantumAdvantageAssumption",
                "Wolfram`Algorithms`QuantumCircuitProfile",
                "Wolfram`Algorithms`QuantumJobMeasurement"
            }
        },
        {"Documentation", "Language" -> "English"},
        {"Asset", "Root" -> "Data", "Assets" -> {{"PriorArt", "PriorArt.wxf"}}},
        {
            "Test",
            "Root" -> "Tests",
            "Method" -> "Experimental-v1"
        }
    }
|>]
