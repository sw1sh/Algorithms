BeginTestSection["CSLibSorts"]

(* CSLibSorts.json holds, for 396 inputs, the comparisons and the output of CSLib's
   Cslib.Query.insertionSort and Cslib.Query.mergeSort, printed by Lean from
   Comparisons.lean in projects/cslib-algorithms of WolframInstitute/TypeTheoryBridge. An element is a key with its position in the input and is
   compared by key alone; the comparisons and the output are given by position. *)

cslibRuns = Import[
	FileNameJoin[{PacletObject["Wolfram/Algorithms"]["Location"], "Tests", "Registry", "CSLibSorts.json"}],
	"RawJSON"
];

(* the comparisons a registered sort makes on the keys, and its output *)
recordRun[sort_, keys_List] := Module[{output, comparisons},
	comparisons = Reap[
		output = sort[
			Transpose[{keys, Range[Length[keys]]}],
			Function[{a, b}, Sow[{Last[a], Last[b]}]; First[a] <= First[b]]
		]
	][[2]];
	<|"Comparisons" -> Flatten[comparisons, 1], "Output" -> output[[All, 2]]|>
]
recordRun[_, {}] := <|"Comparisons" -> {}, "Output" -> {}|>

disagreements[id_String, name_String] := Select[cslibRuns,
	recordRun[Wolfram`Algorithms`PackageScope`registryImplementation[id], #["Input"]] =!= #[name] &
]

VerificationTest[
	{Length[cslibRuns], Max[Length[#["Input"]] & /@ cslibRuns], Total[Length[#["Insertion", "Comparisons"]] & /@ cslibRuns] > 0},
	{396, 33, True},
	TestID -> "CSLib-Runs-Present"
]

VerificationTest[
	disagreements["WAR-I-insertion-cslib", "Insertion"],
	{},
	TestID -> "Insertion-Makes-CSLib-Comparisons-In-Order"
]

VerificationTest[
	disagreements["WAR-I-merge-cslib", "Merge"],
	{},
	TestID -> "Merge-Makes-CSLib-Comparisons-In-Order"
]

(* the test tells sorts apart: the registry's other two make different comparisons *)
VerificationTest[
	{Length[disagreements["WAR-I-insertion", "Insertion"]] > 0, Length[disagreements["WAR-I-merge", "Merge"]] > 0},
	{True, True},
	TestID -> "Other-Sorts-Make-Different-Comparisons"
]

(* one comparison too many, with the same output, is noticed on every input that has a comparison *)
VerificationTest[
	With[{sort = Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-merge-cslib"]},
		With[{wasteful = Function[{list, compare}, If[Length[list] > 1, compare[list[[1]], list[[2]]]]; sort[list, compare]]},
			AllTrue[
				Select[cslibRuns, Length[#["Input"]] > 1 &],
				With[{run = recordRun[wasteful, #["Input"]]}, run["Output"] === #["Merge", "Output"] && run =!= #["Merge"]] &
			]
		]
	],
	True,
	TestID -> "Extra-Comparison-Is-Noticed"
]

sortFingerprints = Map[BehavioralFingerprint,
	KeyTake[Wolfram`Algorithms`PackageScope`registryImplementation,
		{"WAR-I-insertion", "WAR-I-insertion-cslib", "WAR-I-merge", "WAR-I-merge-cslib"}]
]

VerificationTest[
	Lookup[sortFingerprints, {"WAR-I-insertion-cslib", "WAR-I-merge-cslib"}][[All, "Valid"]],
	{True, True},
	TestID -> "CSLib-Sorts-Valid-On-Battery"
]

(* The battery has the sizes 64, 256 and 1024 only. A power of two always halves evenly, so it
   cannot tell the merge sorts apart that give the larger half to different sides, although they
   differ from three elements on: one class is not one algorithm. *)
VerificationTest[
	Sort[Keys /@ Values[GroupBy[Normal[sortFingerprints], #[[2, "Hash"]] &, Association]]],
	{{"WAR-I-insertion"}, {"WAR-I-insertion-cslib"}, {"WAR-I-merge", "WAR-I-merge-cslib"}},
	TestID -> "Battery-Separates-Insertion-Sorts-Not-Merge-Sorts"
]

(* CSLib's own sorts are entries of their own: each is the algorithm and the problem of the sort
   here that follows it, names the Lean declaration, and has no body to run in this kernel. *)
VerificationTest[
	Map[
		With[{lean = AlgorithmData[# <> "-lean"], here = AlgorithmData[# <> "-cslib"]},
			{
				lean["Language"], lean["Upstream"]["Declaration"],
				Lookup[lean, {"Algorithm", "Problem", "Contract"}] === Lookup[here, {"Algorithm", "Problem", "Contract"}],
				KeyExistsQ[Wolfram`Algorithms`PackageScope`registryImplementation, # <> "-lean"]
			}
		] &,
		{"WAR-I-insertion", "WAR-I-merge"}
	],
	{{"Lean", "Cslib.Query.insertionSort", True, False}, {"Lean", "Cslib.Query.mergeSort", True, False}},
	TestID -> "CSLib-Own-Sorts-Registered"
]

(* until a certificate is attached, being the same algorithm is not a proof of refinement *)
VerificationTest[
	AlgorithmEquivalence["WAR-I-insertion-cslib", "WAR-I-insertion-lean", "Refinement"]["Result"],
	Indeterminate,
	TestID -> "CSLib-Refinement-Needs-Certificate"
]

EndTestSection[]
