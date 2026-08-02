(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[AlgorithmData]
PackageExported[AlgorithmProblem]
PackageExported[AlgorithmSearch]
PackageExported[AlgorithmEquivalence]
PackageExported[ImplementationHash]


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[$algorithmsRegistry]
PackageScoped[registryImplementation]


(* ::Section:: *)
(*UsageMessages*)


AlgorithmData::usage = "AlgorithmData[] gives all registry entry ids. AlgorithmData[id] gives the registry record for a problem, algorithm or implementation id. AlgorithmData[id, property] gives one field."
AlgorithmProblem::usage = "AlgorithmProblem[query] gives the problem records whose label or taxonomy matches the string query."
AlgorithmSearch::usage = "AlgorithmSearch[criteria] gives the registry records matching an association of criteria, such as <|\"Type\" -> \"Algorithm\", \"Problem\" -> \"WAR-P-000001\"|>."
AlgorithmEquivalence::usage = "AlgorithmEquivalence[a, b, relation] gives an association with \"Result\" (True, False or Indeterminate) and its evidence, for equivalence relation \"Extensional\", \"Operational\", \"Refinement\" or \"Rewrite\". Extensional False is a witnessed refutation; True is never returned for \"Extensional\" (undecidable); agreement on the battery gives Indeterminate with evidence."
ImplementationHash::usage = "ImplementationHash[HoldComplete[expr]] gives the content-derived implementation id WAR-I-<hash> over the serialized expression. The canonicalizer (alpha-renaming of locals, context normalization) is versioned in the record."


(* ::Section:: *)
(*Function Definitions*)


(* The mini-registry (docs/DESIGN.md 8, v0): ~20 problems across two domains ship
   with legislated encodings — measurement-only secretly depends on encodings,
   so the registry cannot be deferred. The problem is the primary key
   (WAR-P-…); algorithms (WAR-A-…) are a soft annotation layer with a typed
   lineage graph; implementations (WAR-I-…) are content-hashed.

   Identifiers are opaque, immutable, never reused, never renumbered.
   Entries are superseded, never deleted. *)

(* ---- implementation hash ---- *)

(* v0 canonicalizer: serialization of the held expression as written. The
   alpha-renaming/context-normalizing canonicalizer is a declared work item
   (docs/REVIEW.md); its version is recorded so hashes can be migrated. *)
ImplementationHash[held_HoldComplete] := "WAR-I-" <> IntegerString[
	Hash[<|"Canonicalizer" -> "VerbatimV0", "Body" -> BinarySerialize[held]|>, "SHA256"],
	16, 32
]

(* ---- seed registry ---- *)

sortedPermutationQ[input_List, output_] :=
	ListQ[output] && OrderedQ[output] && Sort[output] === Sort[input]

linearSolveVerifier[{matrix_, rhs_}, solution_] :=
	With[{residual = Norm[matrix . solution - rhs] / Max[Norm[rhs], $MachineEpsilon]},
		Which[
			! VectorQ[solution, NumericQ], False,
			residual <= 10.^-8, True,
			residual <= 10.^-3, "NotConverged",
			True, False
		]
	]

(* reference comparison-sorting implementations, each taking (list, compare)
   and performing every element comparison through compare *)

insertionSortImplementation = Function[{list, compare},
	Module[{values = list, current, position},
		Do[
			current = values[[i]];
			position = i;
			While[position > 1 && ! compare[values[[position - 1]], current],
				values[[position]] = values[[position - 1]];
				position--
			];
			values[[position]] = current,
			{i, 2, Length[values]}
		];
		values
	]
];

mergeSortImplementation = Function[{list, compare},
	Module[{merge, sort},
		merge = Function[{left, right},
			Module[{result = {}, l = left, r = right},
				While[l =!= {} && r =!= {},
					If[compare[First[l], First[r]],
						AppendTo[result, First[l]]; l = Rest[l],
						AppendTo[result, First[r]]; r = Rest[r]
					]
				];
				Join[result, l, r]
			]
		];
		sort = Function[values,
			If[Length[values] <= 1, values,
				With[{half = Floor[Length[values] / 2]},
					merge[#[[1]], #[[2]]] & @ {sort[Take[values, half]], sort[Drop[values, half]]}
				]
			]
		];
		sort[list]
	]
];

quickSortFirstPivotImplementation = Function[{list, compare},
	Module[{sort},
		sort = Function[values,
			If[Length[values] <= 1, values,
				With[{pivot = First[values], rest = Rest[values]},
					Join[
						sort[Select[rest, compare[#, pivot] &]],
						{pivot},
						sort[Select[rest, ! compare[#, pivot] &]]
					]
				]
			]
		];
		sort[list]
	]
];

builtinSortImplementation = Function[{list, compare},
	Sort[list, compare]
];

lookupTableCheatImplementation = Function[{list, compare},
	(* passes every sorting test on permutation instances without a single
	   comparison — the standing demonstration of why tests verify the problem,
	   not the algorithm, and why the fingerprint battery exists *)
	Range[Length[list]]
];

registryImplementation = <|
	"WAR-I-insertion" -> insertionSortImplementation,
	"WAR-I-merge" -> mergeSortImplementation,
	"WAR-I-quickfirst" -> quickSortFirstPivotImplementation,
	"WAR-I-builtin" -> builtinSortImplementation,
	"WAR-I-lookupcheat" -> lookupTableCheatImplementation
|>;

$algorithmsRegistry = <|
	(* ---- problems ---- *)
	"WAR-P-000001" -> <|
		"Type" -> "Problem",
		"Label" -> "Comparison sorting",
		"VerificationPredicate" -> sortedPermutationQ,
		"MachineModel" -> "WordRAM",
		"CostMeasure" -> "Comparisons",
		"Parameters" -> <|"n" -> "ElementCount"|>,
		"InputEncoding" -> "WAR-ENC-List-v1",
		"Taxonomy" -> {"Sorting", "Comparison"},
		"Completeness" -> "Characterized",
		"Status" -> "Active"
	|>,
	"WAR-P-000002" -> <|
		"Type" -> "Problem",
		"Label" -> "Linear system solving, dense or sparse",
		"VerificationPredicate" -> linearSolveVerifier,
		"MachineModel" -> "RealRAM",
		"CostMeasure" -> "Flops",
		"Parameters" -> <|"n" -> "Dimension", "nnz" -> "NonzeroCount"|>,
		"InputEncoding" -> "WAR-ENC-MatrixRHS-v1",
		"Taxonomy" -> {"LinearAlgebra", "Solve"},
		"Completeness" -> "Stub",
		"Status" -> "Active"
	|>,
	(* ---- algorithms (soft layer, typed lineage) ---- *)
	"WAR-A-000001" -> <|
		"Type" -> "Algorithm", "Label" -> "Insertion sort", "Problem" -> "WAR-P-000001",
		"Claims" -> {<|
			"Predicate" -> "TimeComplexity", "Value" -> ComplexityBound[\[FormalN]^2],
			"Qualifiers" -> <|"CostMeasure" -> "Comparisons", "Case" -> "Worst"|>, "Rank" -> "Preferred"
		|>},
		"Lineage" -> {}
	|>,
	"WAR-A-000002" -> <|
		"Type" -> "Algorithm", "Label" -> "Merge sort", "Problem" -> "WAR-P-000001",
		"Claims" -> {<|
			"Predicate" -> "TimeComplexity", "Value" -> ComplexityBound[\[FormalN] Log[\[FormalN]]],
			"Qualifiers" -> <|"CostMeasure" -> "Comparisons", "Case" -> "Worst"|>, "Rank" -> "Preferred"
		|>},
		"Lineage" -> {}
	|>,
	"WAR-A-000003" -> <|
		"Type" -> "Algorithm", "Label" -> "Quicksort, first-element pivot", "Problem" -> "WAR-P-000001",
		"Claims" -> {
			<|"Predicate" -> "TimeComplexity", "Value" -> ComplexityBound[\[FormalN]^2],
				"Qualifiers" -> <|"CostMeasure" -> "Comparisons", "Case" -> "Worst"|>, "Rank" -> "Preferred"|>,
			<|"Predicate" -> "TimeComplexity", "Value" -> ComplexityBound[\[FormalN] Log[\[FormalN]]],
				"Qualifiers" -> <|"CostMeasure" -> "Comparisons", "Case" -> "Average"|>, "Rank" -> "Preferred"|>
		},
		"Lineage" -> {<|"Kind" -> "VariantOf", "Target" -> "Quicksort", "Parameter" -> "PivotRule"|>}
	|>,
	(* ---- implementations (content-addressed; bodies in registryImplementation) ---- *)
	"WAR-I-insertion" -> <|
		"Type" -> "Implementation", "Algorithm" -> "WAR-A-000001", "Problem" -> "WAR-P-000001",
		"Language" -> "WolframLanguage", "Contract" -> "SortingComparator-v1",
		"Provenance" -> "HandWritten"
	|>,
	"WAR-I-merge" -> <|
		"Type" -> "Implementation", "Algorithm" -> "WAR-A-000002", "Problem" -> "WAR-P-000001",
		"Language" -> "WolframLanguage", "Contract" -> "SortingComparator-v1",
		"Provenance" -> "HandWritten"
	|>,
	"WAR-I-quickfirst" -> <|
		"Type" -> "Implementation", "Algorithm" -> "WAR-A-000003", "Problem" -> "WAR-P-000001",
		"Language" -> "WolframLanguage", "Contract" -> "SortingComparator-v1",
		"Provenance" -> "HandWritten"
	|>,
	"WAR-I-builtin" -> <|
		"Type" -> "Implementation", "Algorithm" -> Missing["Unattributed"], "Problem" -> "WAR-P-000001",
		"Language" -> "WolframLanguage", "Contract" -> "SortingComparator-v1",
		"Provenance" -> "Imported", "Notes" -> "kernel Sort with an explicit ordering function"
	|>,
	"WAR-I-lookupcheat" -> <|
		"Type" -> "Implementation", "Algorithm" -> Missing["Cheat"], "Problem" -> "WAR-P-000001",
		"Language" -> "WolframLanguage", "Contract" -> "SortingComparator-v1",
		"Provenance" -> "HandWritten",
		"Notes" -> "deliberate lookup-table cheat kept as the standing fingerprint demonstration"
	|>
|>;

(* ---- access ---- *)

AlgorithmData[] := Keys[$algorithmsRegistry]

AlgorithmData[id_String] /; KeyExistsQ[$algorithmsRegistry, id] := $algorithmsRegistry[id]

AlgorithmData[id_String, property_String] /; KeyExistsQ[$algorithmsRegistry, id] :=
	Lookup[$algorithmsRegistry[id], property, Missing["NotAvailable", property]]

(* Lookup with defaults, not named slots: a Function with named slots
   pre-substitutes every slot before && can short-circuit, so #Taxonomy on a
   record lacking the key emits Function::slota. *)
AlgorithmProblem[query_String] := Select[
	$algorithmsRegistry,
	Function[record,
		Lookup[record, "Type"] === "Problem" && (
			StringContainsQ[Lookup[record, "Label", ""], query, IgnoreCase -> True] ||
			AnyTrue[Lookup[record, "Taxonomy", {}], StringContainsQ[#, query, IgnoreCase -> True] &]
		)
	]
]

AlgorithmSearch[criteria_Association] := Select[
	$algorithmsRegistry,
	Function[record, AllTrue[Normal[criteria], MatchQ[Lookup[record, First[#]], Last[#]] &]]
]

(* ---- equivalence: named relations as graded claims, never a total boolean ---- *)

AlgorithmEquivalence[a_String, b_String, "Extensional"] /;
	KeyExistsQ[registryImplementation, a] && KeyExistsQ[registryImplementation, b] :=
	Module[{battery = $sortingBattery, implA = registryImplementation[a], implB = registryImplementation[b], witness},
		witness = Block[{$RecursionLimit = 2^16},
			Catch @ Outer[
				Function[{family, n},
					With[{instance = battery["Families"][family][n, 0]},
						With[{outA = implA[instance, LessEqual], outB = implB[instance, LessEqual]},
							If[outA =!= outB, Throw[<|"Family" -> family, "Size" -> n, "Outputs" -> {outA, outB}|>]]
						]
					]
				],
				Keys[battery["Families"]], battery["Sizes"]
			]
		];
		If[AssociationQ[witness],
			<|"Result" -> False, "Relation" -> "Extensional", "Evidence" -> <|"Witness" -> witness|>|>,
			<|"Result" -> Indeterminate, "Relation" -> "Extensional",
				"Evidence" -> <|"AgreedOnBattery" -> battery["Name"],
					"Note" -> "extensional equivalence is undecidable; battery agreement is not identity"|>|>
		]
	]

AlgorithmEquivalence[a_String, b_String, relation : "Operational" | "Refinement" | "Rewrite"] :=
	<|"Result" -> Indeterminate, "Relation" -> relation,
		"Evidence" -> <|"Note" -> "certificate-based relation; supply a certificate (planned, v2)"|>|>
