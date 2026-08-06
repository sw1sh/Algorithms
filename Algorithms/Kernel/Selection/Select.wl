(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[AlgorithmSelect]


(* ::Section:: *)
(*PackageScoped*)


(* none at the moment *)


(* ::Section:: *)
(*UsageMessages*)


AlgorithmSelect::usage = "AlgorithmSelect[\"WAR-P-000002\", {matrix, rhs}] races the applicable LinearSolve methods on the given instance and gives the measured winner with its evidence. AlgorithmSelect[problem, instance, \"Explain\" -> True] includes per-method timings and the machine identity. The verdict is derived at query time from measurements and is never stored as a fact."


(* ::Section:: *)
(*Function Definitions*)


(* v0 selection: an honest race with full evidence, stored as measurements so
   the corpus accumulates. The interesting derived fact this immediately
   enables is the platform x method availability matrix and the
   Method -> Automatic disagreement rate (docs/DESIGN.md 8, first findings):
   Pardiso fails on macOS-ARM64 today, Krylov hits krymit; both are data,
   not errors.

   Units follow docs/dev/units.md: a median of the recorded Timings is a time
   quantity, so the reported per-method median is one, while the sort key and
   MarginOverNext are ratios and stay plain numbers. *)

$linearSolveMethods = {"Multifrontal", "Krylov", "Cholesky", "Pardiso"}

(* Median of the recorded Timings is a time quantity; the race is ordered and
   the margin is taken on the magnitude in seconds, so the comparison and the
   ratio are plain arithmetic whatever unit a median comes back in
   (docs/dev/units.md rule 9) *)
medianTime[record_Association] := Median[record["Timings"]]

medianSeconds[record_Association] := medianTime[record] / Quantity[1, "Seconds"]

Options[AlgorithmSelect] = {
	"Explain" -> False,
	TimeConstraint -> 30
}

AlgorithmSelect["WAR-P-000002", {matrix_ ? MatrixQ, rhs_ ? VectorQ}, OptionsPattern[]] :=
	Module[{verifier, races, viable, ordered, winner, explanation},
		verifier = AlgorithmData["WAR-P-000002", "VerificationPredicate"];
		races = Association @ Map[
			Function[method,
				method -> AlgorithmBenchmark[
					Function[input, LinearSolve[input[[1]], input[[2]], Method -> method]],
					{matrix, rhs},
					MaxIterations -> 10, "Warmup" -> 1,
					TimeConstraint -> OptionValue[TimeConstraint],
					"Verify" -> Function[{solution, input}, verifier[input, solution]],
					"Metadata" -> <|"Problem" -> "WAR-P-000002", "Method" -> method|>,
					"Store" -> True
				]
			],
			$linearSolveMethods
		];
		viable = Select[races, #Status === "OK" &];
		If[viable === <||>,
			Return @ <|
				"Problem" -> "WAR-P-000002",
				"Recommendation" -> Missing["NoViableMethod"],
				"Statuses" -> Map[#Status &, races],
				"Machine" -> Lookup[MachineProfile[], "MachineID"],
				"AsOf" -> DateObject[TimeZone -> "UTC"]
			|>
		];
		ordered = SortBy[viable, medianSeconds];
		winner = First @ Keys @ ordered;
		explanation = <|
			"Problem" -> "WAR-P-000002",
			"Recommendation" -> <|"Method" -> winner|>,
			"Basis" -> "Race",
			(* a ratio of two times: dimensionless, so a plain number *)
			"MarginOverNext" -> If[Length[ordered] > 1,
				Round[medianSeconds[ordered[[2]]] / medianSeconds[ordered[[1]]], 0.01],
				Missing["SingleViableMethod"]
			],
			"Statuses" -> Map[#Status &, races],
			"Evidence" -> DeleteMissing @ Map[Lookup[#, "ID", Missing[]] &, races],
			"Machine" -> Lookup[MachineProfile[], "MachineID"],
			"AsOf" -> DateObject[TimeZone -> "UTC"]
		|>;
		If[TrueQ[OptionValue["Explain"]],
			Append[explanation, "Timings" -> Map[<|"MedianTime" -> If[#Timings === {}, Missing[], medianTime[#]], "Status" -> #Status|> &, races]],
			explanation
		]
	]
