(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[ComplexityConsistency]


(* ::Section:: *)
(*PackageScoped*)


(* none at the moment *)


(* ::Section:: *)
(*UsageMessages*)


ComplexityConsistency::usage = "ComplexityConsistency[f, generator, sizes, claim] measures f on generator[n] over the given sizes, fits the growth exponent of the timing curve, and compares it with the claimed ComplexityBound, giving the measured exponent with its uncertainty and a consistency verdict. Runs on generator ladders only; frozen heterogeneous instances give statistically meaningless exponents."


(* ::Section:: *)
(*Function Definitions*)


(* The field's most-wanted unbuilt fact (docs/PRIOR-ART.md section 4): a stored,
   queryable link between an implementation's measured scaling and its claimed
   asymptotic bound. Entirely mechanizable; built nowhere before. *)

Options[ComplexityConsistency] = {
	"Tolerance" -> 0.35,   (* |measured - claimed| exponent slack; Log factors blur ~0.15 at these sizes *)
	TimeConstraint -> 30
}

ComplexityConsistency[f_, generator_, sizes : {__Integer}, claim_ComplexityBound ? ComplexityBoundQ, OptionsPattern[]] :=
	Module[{timings, logSizes, logTimes, design, fit, residuals, slope, slopeError, claimed, consistent},
		timings = Map[
			Function[n,
				With[{instance = generator[n]},
					Median @ Lookup[
						AlgorithmBenchmark[f, instance,
							MaxIterations -> 12, "Warmup" -> 1,
							TimeConstraint -> OptionValue[TimeConstraint]],
						"Timings", {Missing["NotMeasured"]}
					]
				]
			],
			sizes
		];
		If[AnyTrue[timings, MissingQ], Return @ <|"Consistent" -> Indeterminate, "Reason" -> "MeasurementFailed"|>];
		logSizes = N @ Log[sizes];
		logTimes = N @ Log[timings];
		design = Transpose[{ConstantArray[1., Length[logSizes]], logSizes}];
		fit = LeastSquares[design, logTimes];
		slope = Last[fit];
		residuals = logTimes - design . fit;
		slopeError = If[Length[sizes] > 2,
			Sqrt[Total[residuals^2] / (Length[sizes] - 2) / Total[(logSizes - Mean[logSizes])^2]],
			Missing["TooFewSizes"]
		];
		claimed = ComplexityExponent[claim];
		consistent = If[NumericQ[claimed],
			Abs[slope - claimed] <= OptionValue["Tolerance"] + If[NumericQ[slopeError], 2 slopeError, 0],
			Indeterminate
		];
		<|
			"MeasuredExponent" -> Round[slope, 0.01],
			"ExponentStandardError" -> If[NumericQ[slopeError], Round[slopeError, 0.01], slopeError],
			"ClaimedExponent" -> claimed,
			"Claim" -> claim,
			"Consistent" -> consistent,
			"Sizes" -> sizes,
			"MedianSeconds" -> AssociationThread[sizes, timings],
			"Basis" -> "GeneratorLadder",
			"Machine" -> Lookup[MachineProfile[], "MachineID"]
		|>
	]
