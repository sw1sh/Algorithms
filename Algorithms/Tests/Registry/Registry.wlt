BeginTestSection["Registry"]

VerificationTest[
	AlgorithmData["WAR-P-000001", "CostMeasure"],
	"Comparisons",
	TestID -> "Problem-Record-Field-Access"
]

VerificationTest[
	Length @ AlgorithmProblem["sort"] >= 1,
	True,
	TestID -> "Problem-Search-By-Label"
]

VerificationTest[
	Keys @ AlgorithmSearch[<|"Type" -> "Algorithm", "Problem" -> "WAR-P-000001"|>],
	{"WAR-A-000001", "WAR-A-000002", "WAR-A-000003"},
	TestID -> "Search-Algorithms-By-Problem"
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
