(* ::Package:: *)

PacletObject[<|
    "Name" -> "Wolfram/Algorithms",
    "Description" -> "A computable repository of algorithms: problems, implementations, fingerprints, measurements, and a quantum-advantage ledger",
    "Creator" -> "Nikolay Murzin",
    "PublisherID" -> "Wolfram",
    "Version" -> "0.1.1",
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
                "Wolfram`Algorithms`AlgorithmStudy",
                "Wolfram`Algorithms`AlgorithmEntityStore",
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
                "Wolfram`Algorithms`QuantumJobMeasurement",
                "Wolfram`Algorithms`$WolframAlgorithmsComponents",
                "Wolfram`Algorithms`$AlgorithmsDataDirectory"
            }
        },
        {"Documentation", "Language" -> "English"},
        (* Both assets exist in Data/ before being declared here: a declared
           asset with nothing behind it breaks the resource scrape. PriorArt is
           written by scripts/build_prior_art.wls, MatrixProductStudy by
           scripts/build_study.wls from the per-machine snapshots
           scripts/studies/matmul.wls left in studies/out/. *)
        {"Asset", "Root" -> "Data", "Assets" -> {
            {"PriorArt", "PriorArt.wxf"},
            {"MatrixProductStudy", "MatrixProductStudy.wxf"}
        }},
        {
            "Test",
            "Root" -> "Tests",
            "Method" -> "Experimental-v1"
        }
    }
|>]
