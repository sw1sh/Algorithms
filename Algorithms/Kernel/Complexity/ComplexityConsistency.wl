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
   asymptotic bound. Entirely mechanizable; built nowhere before.

   Units follow docs/dev/units.md: the per-size medians are time quantities, and
   the log-log fit divides them by the unit first, so the regression, the fitted
   exponent, its standard error and the tolerance are all unit-free numbers. *)

Options[ComplexityConsistency] = {
	"Tolerance" -> 0.35,   (* |measured - claimed| exponent slack; Log factors blur ~0.15 at these sizes *)
	TimeConstraint -> 30
}

ComplexityConsistency[f_, generator_, sizes : {__Integer}, claim_ComplexityBound ? ComplexityBoundQ, OptionsPattern[]] :=
	Module[{timings, logSizes, logTimes, design, fit, residuals, slope, slopeError, claimed, consistent},
		(* a record whose status is not OK carries the empty distribution, which
		   has no median: that size counts as not measured *)
		timings = Map[
			Function[n,
				With[{instance = generator[n]},
					Replace[
						Lookup[
							AlgorithmBenchmark[f, instance,
								MaxIterations -> 12, "Warmup" -> 1,
								TimeConstraint -> OptionValue[TimeConstraint]],
							"Timings", {}
						],
						{samples_QuantityArray :> Median[samples], _ :> Missing["NotMeasured"]}
					]
				]
			],
			sizes
		];
		If[AnyTrue[timings, MissingQ], Return @ <|"Consistent" -> Indeterminate, "Reason" -> "MeasurementFailed"|>];
		logSizes = N @ Log[sizes];
		(* the fit is unit-free arithmetic: divide the medians by the second
		   before taking logarithms (docs/dev/units.md rule 9) *)
		logTimes = N @ Log[timings / Quantity[1, "Seconds"]];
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
			(* exponents and their errors are dimensionless: never a quantity *)
			"MeasuredExponent" -> Round[slope, 0.01],
			"ExponentStandardError" -> If[NumericQ[slopeError], Round[slopeError, 0.01], slopeError],
			"ClaimedExponent" -> claimed,
			"Claim" -> claim,
			"Consistent" -> consistent,
			"Sizes" -> sizes,
			"MedianTime" -> AssociationThread[sizes, timings],
			"Basis" -> "GeneratorLadder",
			"Machine" -> Lookup[MachineProfile[], "MachineID"]
		|>
	]
