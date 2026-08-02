(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[ComplexityBound]
PackageExported[ComplexityBoundQ]
PackageExported[ComplexityCompare]
PackageExported[ComplexityExponent]


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[complexityVariable]


(* ::Section:: *)
(*UsageMessages*)


ComplexityBound::usage = "ComplexityBound[expr] represents an asymptotic upper bound expr in formal symbols, such as ComplexityBound[\[FormalN] Log[\[FormalN]]]. It is inert and displays as O(expr)."
ComplexityBoundQ::usage = "ComplexityBoundQ[expr] gives True if expr is a ComplexityBound whose variables are all formal symbols, and False otherwise."
ComplexityCompare::usage = "ComplexityCompare[a, b] compares two single-variable ComplexityBound objects asymptotically, giving \"Less\", \"Equal\", \"Greater\" or \"Undetermined\"."
ComplexityExponent::usage = "ComplexityExponent[bound] gives the polynomial growth exponent of a single-variable ComplexityBound, the limit of Log[expr]/Log[n], or Indeterminate when no numeric exponent exists."


(* ::Section:: *)
(*Function Definitions*)


(* An inert head over formal symbols. System`O is series big-O — HoldForm[O[...]]
   throws Series::ivar on evaluation — and non-formal variables capture session
   symbols (both observed live; docs/REVIEW.md). Comparison goes through the
   Asymptotic* family on a canonical formal variable. *)

SetAttributes[ComplexityBound, HoldAll]

(* every formal character's CharacterName starts with "Formal" *)
formalSymbolQ[symbol_Symbol] := AllTrue[
	Characters[SymbolName[Unevaluated[symbol]]],
	StringStartsQ[Quiet @ Check[CharacterName[#], ""], "Formal"] &
]

(* Formal symbols carry the Protected attribute, so "unprotected symbols" is
   the wrong variable test — it never detects formals, silently disabling
   canonical renaming and multivariate detection (found by the doc-authoring
   agents). Variables ARE the formal symbols; a bound is invalid iff it
   contains a session symbol (non-formal, unprotected). *)

formalVariables[expr_] := DeleteDuplicates @ Cases[
	Unevaluated[expr],
	symbol_Symbol /; formalSymbolQ[symbol] :> Hold[symbol],
	{0, Infinity},
	Heads -> False
]

sessionSymbols[expr_] := DeleteDuplicates @ Cases[
	Unevaluated[expr],
	symbol_Symbol /; ! formalSymbolQ[symbol] && ! MemberQ[Attributes[symbol], Protected] :> Hold[symbol],
	{0, Infinity},
	Heads -> False
]

ComplexityBoundQ[ComplexityBound[expr_]] := sessionSymbols[Unevaluated[expr]] === {}

ComplexityBoundQ[Except[_ComplexityBound]] := False

ComplexityBound /: MakeBoxes[bound : ComplexityBound[expr_], form_] :=
	InterpretationBox[#, bound] & @ RowBox[{"O", "(", MakeBoxes[expr, form], ")"}]

(* the single variable of a bound, as a held symbol; constant bounds get \[FormalN];
   multivariate bounds are out of scope for comparison in this version *)
complexityVariable[ComplexityBound[expr_]] :=
	Replace[formalVariables[Unevaluated[expr]], {
		{held_Hold} :> held,
		{} :> Hold[\[FormalN]],
		_ :> Missing["Multivariate"]
	}]

canonicalBody[bound : ComplexityBound[expr_]] :=
	Replace[complexityVariable[bound], {
		Hold[variable_] :> (HoldComplete[expr] /. HoldPattern[variable] -> \[FormalN]),
		_Missing :> Missing["Multivariate"]
	}]

ComplexityCompare[a_ComplexityBound ? ComplexityBoundQ, b_ComplexityBound ? ComplexityBoundQ] :=
	Module[{bodyA = canonicalBody[a], bodyB = canonicalBody[b], f, g, lessEqual, greaterEqual},
		If[MissingQ[bodyA] || MissingQ[bodyB], Return["Undetermined"]];
		f = ReleaseHold[bodyA];
		g = ReleaseHold[bodyB];
		lessEqual = TimeConstrained[Quiet @ AsymptoticLessEqual[f, g, \[FormalN] -> Infinity], 10, Indeterminate];
		greaterEqual = TimeConstrained[Quiet @ AsymptoticLessEqual[g, f, \[FormalN] -> Infinity], 10, Indeterminate];
		Which[
			lessEqual === True && greaterEqual === True, "Equal",
			lessEqual === True && greaterEqual === False, "Less",
			greaterEqual === True && lessEqual === False, "Greater",
			True, "Undetermined"
		]
	]

ComplexityExponent[bound_ComplexityBound ? ComplexityBoundQ] :=
	Replace[canonicalBody[bound], {
		body_HoldComplete :> TimeConstrained[
			Quiet @ Replace[
				Limit[Log[ReleaseHold[body]] / Log[\[FormalN]], \[FormalN] -> Infinity],
				Except[_ ? NumericQ] :> Indeterminate
			],
			10, Indeterminate
		],
		_Missing :> Indeterminate
	}]
