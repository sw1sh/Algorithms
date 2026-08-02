BeginTestSection["ComplexityBound"]

VerificationTest[
	ComplexityBoundQ[ComplexityBound[\[FormalN] Log[\[FormalN]]]],
	True,
	TestID -> "BoundQ-Accepts-Formal-Symbols"
]

VerificationTest[
	ComplexityBoundQ[ComplexityBound[Global`n^2]],
	False,
	TestID -> "BoundQ-Rejects-Session-Symbols"
]

VerificationTest[
	ComplexityCompare[ComplexityBound[\[FormalN] Log[\[FormalN]]], ComplexityBound[\[FormalN]^2]],
	"Less",
	TestID -> "Compare-NLogN-Less-Than-N-Squared"
]

VerificationTest[
	ComplexityCompare[ComplexityBound[2^\[FormalN]], ComplexityBound[\[FormalN]^10]],
	"Greater",
	TestID -> "Compare-Exponential-Greater-Than-Polynomial"
]

VerificationTest[
	ComplexityCompare[ComplexityBound[3 \[FormalN]], ComplexityBound[\[FormalN]]],
	"Equal",
	TestID -> "Compare-Constant-Factors-Equal"
]

VerificationTest[
	ComplexityCompare[ComplexityBound[\[FormalM] \[FormalN]], ComplexityBound[\[FormalN]]],
	"Undetermined",
	TestID -> "Compare-Multivariate-Undetermined"
]

(* regression: formal symbols are Protected, so variable detection must not
   key on the Protected attribute — cross-variable rename and multivariate
   exponent detection both broke silently before *)
VerificationTest[
	ComplexityCompare[ComplexityBound[\[FormalM]^2], ComplexityBound[\[FormalN]^2]],
	"Equal",
	TestID -> "Compare-Cross-Variable-Canonical-Rename"
]

VerificationTest[
	ComplexityExponent[ComplexityBound[\[FormalM] \[FormalN]]],
	Indeterminate,
	TestID -> "Exponent-Multivariate-Indeterminate"
]

VerificationTest[
	ComplexityExponent[ComplexityBound[\[FormalN]^2 Log[\[FormalN]]]],
	2,
	TestID -> "Exponent-Ignores-Log-Factors"
]

(* scope boundary: out-of-scope input returns unevaluated *)
VerificationTest[
	MatchQ[ComplexityCompare[1, 2], _ComplexityCompare],
	True,
	TestID -> "Compare-Out-Of-Scope-Unevaluated"
]

VerificationTest[
	MatchQ[ComplexityExponent["n^2"], _ComplexityExponent],
	True,
	TestID -> "Exponent-Out-Of-Scope-Unevaluated"
]

EndTestSection[]
