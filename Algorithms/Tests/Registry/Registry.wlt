BeginTestSection["Registry"]

VerificationTest[
	AlgorithmData["WAR-P-000001", "CostMeasure"],
	"Comparisons",
	TestID -> "Problem-Record-Field-Access"
]

VerificationTest[
	With[{results = AlgorithmSearch["quicksort", "Type" -> "Algorithm"]},
		{Head[results], Length[Normal[results]] >= 1,
			MemberQ[Normal[results[All, "ID"]], "quicksort"]}
	],
	{Dataset, True, True},
	TestID -> "Search-By-Query-Finds-Canonical-Entity"
]

VerificationTest[
	Union @ Normal @ AlgorithmSearch["sort", "Type" -> "Problem", MaxItems -> 10][All, "Type"],
	{"Problem"},
	TestID -> "Search-Type-Option-Restricts"
]

VerificationTest[
	Length @ Normal @ AlgorithmSearch[<|"Language" -> "Rust"|>, "Type" -> "Implementation", MaxItems -> 3],
	3,
	TestID -> "Search-By-Criteria-With-MaxItems"
]

VerificationTest[
	MemberQ[
		Normal @ AlgorithmSearch["sort", <|"Problem" -> "comparison-sorting"|>, "Type" -> "Algorithm"][All, "ID"],
		"quicksort"
	],
	True,
	TestID -> "Search-Combined-Query-And-Criteria"
]

VerificationTest[
	FailureQ @ AlgorithmSearch["x", "Type" -> "Nonsense"],
	True,
	{AlgorithmSearch::type},
	TestID -> "Search-Invalid-Type-Failure"
]

VerificationTest[
	MatchQ[AlgorithmSearch[42], _AlgorithmSearch],
	True,
	TestID -> "Search-Out-Of-Scope-Unevaluated"
]

VerificationTest[
	AlgorithmEquivalence["WAR-I-merge", "WAR-I-lookupcheat", "Extensional"]["Result"],
	False,
	TestID -> "Cheat-Extensionally-Refuted-With-Witness"
]

VerificationTest[
	AlgorithmEquivalence["WAR-I-insertion", "WAR-I-merge", "Extensional"]["Result"],
	Indeterminate,
	TestID -> "Extensional-Agreement-Is-Indeterminate-Never-True"
]

VerificationTest[
	StringStartsQ[ImplementationHash[HoldComplete[Function[{list, compare}, Sort[list, compare]]]], "WAR-I-"],
	True,
	TestID -> "Implementation-Hash-Prefix"
]

VerificationTest[
	ImplementationHash[HoldComplete[f[1]]] === ImplementationHash[HoldComplete[f[1]]] &&
	ImplementationHash[HoldComplete[f[1]]] =!= ImplementationHash[HoldComplete[f[2]]],
	True,
	TestID -> "Implementation-Hash-Content-Derived"
]

(* scope boundary *)
VerificationTest[
	MatchQ[AlgorithmData["WAR-P-999999"], _AlgorithmData],
	True,
	TestID -> "Unknown-Id-Unevaluated"
]

EndTestSection[]
