(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[AlgorithmData]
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
AlgorithmSearch::usage = "AlgorithmSearch[query] searches the aggregated entity store and the curated registry by label, name and taxonomy, giving a Dataset of matches. AlgorithmSearch[criteria] matches an association of property patterns, such as <|\"Language\" -> \"Rust\"|>. AlgorithmSearch[query, criteria] applies both. Options restrict the entity type and curation tier and cap the result count."
AlgorithmEquivalence::usage = "AlgorithmEquivalence[a, b, relation] gives an association with \"Result\" (True, False or Indeterminate) and its evidence, for equivalence relation \"Extensional\", \"Operational\", \"Refinement\" or \"Rewrite\". Extensional False is a witnessed refutation; True is never returned for \"Extensional\" (undecidable); agreement on the battery gives Indeterminate with evidence."
ImplementationHash::usage = "ImplementationHash[HoldComplete[expr]] gives the content-derived implementation id WAR-I-<hash> over the serialized expression. The expression is hashed as written, so renaming a local variable changes the id; the canonicalizer version is part of the hash."


(* ::Section:: *)
(*Function Definitions*)


(* The mini-registry (docs/DESIGN.md 8, v0): ~20 problems across two domains ship
   with legislated encodings — measurement-only secretly depends on encodings,
   so the registry cannot be deferred. The problem is the primary key
   (WAR-P-…); algorithms (WAR-A-…) are a soft annotation layer with a typed
   lineage graph; implementations (WAR-I-…) are
   identified by ImplementationHash, except the ones shipped here, which have
   readable ids.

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

(* The two sorts of CSLib v4.36.0, Cslib.Query.insertionSort and
   Cslib.Query.mergeSort. They make CSLib's comparisons, in CSLib's order and
   with the arguments in CSLib's order, so that its theorems about the number of
   comparisons are about them; Tests/Registry/CSLibSorts.wlt compares the two
   sequences. Each loop carries the lists CSLib's recursion takes apart, one
   element a step, with no positions and no assignments: that keeps the step
   from this code to the one a proof is about small. An edit that changes a
   comparison takes the theorems away. *)

(* insert the elements from the last to the first; a new element goes before
   the first one it compares True with *)
cslibInsertionSortImplementation = Function[{list, compare},
	Module[{insert},
		insert = Function[{sorted, element},
			Apply[
				Function[{before, after}, Join[before, {element}, after]],
				NestWhile[
					Apply[Function[{before, after}, {Append[before, First[after]], Rest[after]}]],
					{{}, sorted},
					Apply[Function[{before, after}, after =!= {} && ! compare[element, First[after]]]]
				]
			]
		];
		Fold[insert, {}, Reverse[list]]
	]
];

(* the first half takes the middle element of an odd length, and is sorted
   first; the merge takes from the left half when the comparison gives True *)
cslibMergeSortImplementation = Function[{list, compare},
	Module[{merge, sort},
		merge = Function[{left, right},
			Apply[Join,
				NestWhile[
					Apply[Function[{merged, l, r},
						If[compare[First[l], First[r]],
							{Append[merged, First[l]], Rest[l], r},
							{Append[merged, First[r]], l, Rest[r]}
						]
					]],
					{{}, left, right},
					Apply[Function[{merged, l, r}, l =!= {} && r =!= {}]]
				]
			]
		];
		sort = Function[values,
			If[Length[values] <= 1, values,
				With[{half = Quotient[Length[values] + 1, 2]},
					With[{left = sort[Take[values, half]]}, merge[left, sort[Drop[values, half]]]]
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

(* The dense matrix product bodies, the seeded instance generator and the
   residual verifier live in MatrixProductImplementations.wl, which sorts
   earlier in this directory and so is loaded first. *)

registryImplementation = Join[
	<|
		"WAR-I-insertion" -> insertionSortImplementation,
		"WAR-I-merge" -> mergeSortImplementation,
		"WAR-I-insertion-cslib" -> cslibInsertionSortImplementation,
		"WAR-I-merge-cslib" -> cslibMergeSortImplementation,
		"WAR-I-quickfirst" -> quickSortFirstPivotImplementation,
		"WAR-I-builtin" -> builtinSortImplementation,
		"WAR-I-lookupcheat" -> lookupTableCheatImplementation
	|>,
	matrixProductImplementations
];

cslibUpstream[declaration_String] := <|
	"Project" -> "CSLib", "Version" -> "v4.36.0",
	"Commit" -> "22b39634cb3dc80d829683ad1f65c5680b722309",
	"URL" -> "https://github.com/leanprover/cslib",
	"Declaration" -> declaration, "License" -> "Apache-2.0"
|>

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
	(* The flagship cross-machine study subject (scripts/studies/matmul.wls).
	   The encoding legislates a generator, not a corpus: instances are
	   reproduced from (n, seed) in every language the study benchmarks, so a
	   C row and a Wolfram Language row are the same instance rather than two
	   statistically similar ones. The accuracy target is part of the task
	   statement, not a property of any implementation. *)
	"WAR-P-000003" -> <|
		"Type" -> "Problem",
		"Label" -> "Dense matrix multiplication",
		"VerificationPredicate" -> denseMatrixProductVerifier,
		"AccuracyTarget" -> 10.^-10,
		"VerificationTolerances" -> <|"Accepted" -> 10.^-10, "NotConverged" -> 10.^-6|>,
		"VerificationMetric" -> "RelativeFrobeniusResidual",
		"MachineModel" -> "RealRAM",
		"CostMeasure" -> "Flops",
		"CostFormula" -> 2 \[FormalN]^3,
		"Parameters" -> <|"n" -> "Dimension"|>,
		"InputEncoding" -> "WAR-ENC-DenseMatrixPair-v1",
		"InstanceGenerator" -> denseMatrixPairInstance,
		"InstanceGeneratorArguments" -> {"Dimension", "Seed"},
		"Taxonomy" -> {"LinearAlgebra", "MatrixProduct"},
		"Completeness" -> "Characterized",
		"Status" -> "Active",
		"Notes" -> "instances are a pair of packed Real64 square matrices of equal dimension, generated from (n, seed) by the counter-based generator recorded here; no instance is stored"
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
	"WAR-A-000004" -> <|
		"Type" -> "Algorithm", "Label" -> "Classical triple loop", "Problem" -> "WAR-P-000003",
		"Claims" -> {<|
			"Predicate" -> "TimeComplexity", "Value" -> ComplexityBound[\[FormalN]^3],
			"Qualifiers" -> <|"CostMeasure" -> "Flops", "Case" -> "Worst"|>, "Rank" -> "Preferred"
		|>},
		"Lineage" -> {}
	|>,
	"WAR-A-000005" -> <|
		"Type" -> "Algorithm", "Label" -> "Cache-blocked classical product", "Problem" -> "WAR-P-000003",
		"Claims" -> {<|
			"Predicate" -> "TimeComplexity", "Value" -> ComplexityBound[\[FormalN]^3],
			"Qualifiers" -> <|"CostMeasure" -> "Flops", "Case" -> "Worst"|>, "Rank" -> "Preferred"
		|>},
		"Lineage" -> {<|"Kind" -> "VariantOf", "Target" -> "WAR-A-000004", "Parameter" -> "BlockSize"|>},
		"Notes" -> "same operation count and same bound as WAR-A-000004; blocking changes memory traffic, which the cost measure does not see and the measurement does"
	|>,
	(* ComplexityExponent of this bound reads 2.807… in a fresh kernel
	   (Log[7]/Log[2] = 2.8073549220576042), pinned by
	   Tests/Registry/MatrixProduct.wlt. *)
	"WAR-A-000006" -> <|
		"Type" -> "Algorithm", "Label" -> "Strassen product", "Problem" -> "WAR-P-000003",
		"Claims" -> {<|
			"Predicate" -> "TimeComplexity", "Value" -> ComplexityBound[\[FormalN]^Log[2, 7]],
			"Qualifiers" -> <|"CostMeasure" -> "Flops", "Case" -> "Worst"|>, "Rank" -> "Preferred"
		|>},
		"Lineage" -> {<|"Kind" -> "VariantOf", "Target" -> "WAR-A-000004", "Parameter" -> "RecursiveScheme"|>},
		"Notes" -> "seven recursive multiplies per level instead of eight; the machine-searched schemes (AlphaTensor and its successors) continue this family, searching the same tensor decomposition space that Strassen entered by hand"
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
	"WAR-I-insertion-cslib" -> <|
		"Type" -> "Implementation", "Algorithm" -> "WAR-A-000001", "Problem" -> "WAR-P-000001",
		"Language" -> "WolframLanguage", "Contract" -> "SortingComparator-v1",
		"Provenance" -> "LLMGenerated",
		"Notes" -> "makes the comparisons of CSLib v4.36.0 Cslib.Query.insertionSort, in the same order"
	|>,
	"WAR-I-merge-cslib" -> <|
		"Type" -> "Implementation", "Algorithm" -> "WAR-A-000002", "Problem" -> "WAR-P-000001",
		"Language" -> "WolframLanguage", "Contract" -> "SortingComparator-v1",
		"Provenance" -> "LLMGenerated",
		"Notes" -> "makes the comparisons of CSLib v4.36.0 Cslib.Query.mergeSort, in the same order"
	|>,
	(* CSLib's own two sorts, so that a relation to them has something to name.
	   Lean runs them, so they have no body in registryImplementation. *)
	"WAR-I-insertion-lean" -> <|
		"Type" -> "Implementation", "Algorithm" -> "WAR-A-000001", "Problem" -> "WAR-P-000001",
		"Language" -> "Lean", "Contract" -> "SortingComparator-v1",
		"Provenance" -> "Imported", "Upstream" -> cslibUpstream["Cslib.Query.insertionSort"],
		"Notes" -> "a program of comparison queries; the comparison function is the oracle that answers them"
	|>,
	"WAR-I-merge-lean" -> <|
		"Type" -> "Implementation", "Algorithm" -> "WAR-A-000002", "Problem" -> "WAR-P-000001",
		"Language" -> "Lean", "Contract" -> "SortingComparator-v1",
		"Provenance" -> "Imported", "Upstream" -> cslibUpstream["Cslib.Query.mergeSort"],
		"Notes" -> "a program of comparison queries; the comparison function is the oracle that answers them"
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
	|>,
	"WAR-I-matmul-wl-naive" -> <|
		"Type" -> "Implementation", "Algorithm" -> "WAR-A-000004", "Problem" -> "WAR-P-000003",
		"Language" -> "WolframLanguage", "Contract" -> "DenseMatrixPair-v1",
		"Provenance" -> "HandWritten",
		"Notes" -> "Compile triple loop over packed reals, CompilationTarget -> \"WVM\" so a machine without a C toolchain runs the same implementation"
	|>,
	"WAR-I-matmul-wl-blocked" -> <|
		"Type" -> "Implementation", "Algorithm" -> "WAR-A-000005", "Problem" -> "WAR-P-000003",
		"Language" -> "WolframLanguage", "Contract" -> "DenseMatrixPair-v1",
		"Provenance" -> "HandWritten",
		"Parameters" -> <|"BlockSize" -> 64|>,
		"Notes" -> "block size is the second argument; the default 64 puts one Real64 block at 32 KB and the three blocks in flight at 96 KB"
	|>,
	"WAR-I-matmul-wl-strassen" -> <|
		"Type" -> "Implementation", "Algorithm" -> "WAR-A-000006", "Problem" -> "WAR-P-000003",
		"Language" -> "WolframLanguage", "Contract" -> "DenseMatrixPair-v1",
		"Provenance" -> "HandWritten",
		"Parameters" -> <|"BaseCaseThreshold" -> 128|>,
		"Notes" -> "exactly seven recursive multiplies per level, base case falls back to Dot; the threshold is the second argument"
	|>,
	"WAR-I-matmul-wl-dot" -> <|
		"Type" -> "Implementation", "Algorithm" -> Missing["Unattributed"], "Problem" -> "WAR-P-000003",
		"Language" -> "WolframLanguage", "Contract" -> "DenseMatrixPair-v1",
		"Provenance" -> "Imported",
		"Notes" -> "kernel Dot: Accelerate and the AMX coprocessor on Apple silicon, OpenBLAS elsewhere, from one unchanged Wolfram Language call"
	|>,
	(* External-language rows carry no Wolfram Language body: the study script
	   ships their source and runs them through ExternalBenchmark, which
	   self-times in process. Nothing is ever timed across the bridge. *)
	"WAR-I-matmul-py-numpy" -> <|
		"Type" -> "Implementation", "Algorithm" -> Missing["Unattributed"], "Problem" -> "WAR-P-000003",
		"Language" -> "Python", "Contract" -> "DenseMatrixPair-v1",
		"Provenance" -> "Imported", "Harness" -> "ExternalBenchmark",
		"Notes" -> "NumPy matmul, which dispatches to whichever BLAS the wheel was built against; source shipped by scripts/studies/matmul.wls"
	|>,
	"WAR-I-matmul-c-naive" -> <|
		"Type" -> "Implementation", "Algorithm" -> "WAR-A-000004", "Problem" -> "WAR-P-000003",
		"Language" -> "C", "Contract" -> "DenseMatrixPair-v1",
		"Provenance" -> "HandWritten", "Harness" -> "ExternalBenchmark",
		"Notes" -> "triple loop over double arrays; source shipped by scripts/studies/matmul.wls"
	|>,
	"WAR-I-matmul-c-blocked" -> <|
		"Type" -> "Implementation", "Algorithm" -> "WAR-A-000005", "Problem" -> "WAR-P-000003",
		"Language" -> "C", "Contract" -> "DenseMatrixPair-v1",
		"Provenance" -> "HandWritten", "Harness" -> "ExternalBenchmark",
		"Parameters" -> <|"BlockSize" -> 64|>,
		"Notes" -> "cache-blocked triple loop over double arrays; source shipped by scripts/studies/matmul.wls"
	|>
|>;

(* ---- access ---- *)

AlgorithmData[] := Keys[$algorithmsRegistry]

AlgorithmData[id_String] /; KeyExistsQ[$algorithmsRegistry, id] := $algorithmsRegistry[id]

AlgorithmData[id_String, property_String] /; KeyExistsQ[$algorithmsRegistry, id] :=
	Lookup[$algorithmsRegistry[id], property, Missing["NotAvailable", property]]

(* ---- consolidated search: one function, query and/or property criteria,
        spanning the aggregated entity store and the curated registry ---- *)

Options[AlgorithmSearch] = {
	"Type" -> All,        (* All | "Problem" | "Algorithm" | "Implementation" | "Source" *)
	"Curation" -> All,    (* All | "Curated" | "Harvested" *)
	MaxItems -> 50,       (* positive integer or All *)
	IgnoreCase -> True
}

AlgorithmSearch::type = "Value of option \"Type\" -> `1` should be All or one of `2`."
AlgorithmSearch::curation = "Value of option \"Curation\" -> `1` should be All, \"Curated\" or \"Harvested\"."

$searchEntityTypes = <|
	"Problem" -> "AlgorithmProblem",
	"Algorithm" -> "NamedAlgorithm",
	"Implementation" -> "AlgorithmImplementation",
	"Source" -> "AlgorithmSource"
|>

(* one batched column pull per entity type, memoized for the session *)
searchColumns[type_String] := searchColumns[type] = Module[{entities},
	AlgorithmEntityStore[];
	entities = EntityList[EntityClass[type, All]];
	<|
		"Entities" -> entities,
		"Names" -> CanonicalName /@ entities,
		"Labels" -> Replace[EntityValue[entities, "Label"], Except[_String] -> "", 1],
		"Taxonomies" -> Replace[EntityValue[entities, "Taxonomy"], Except[_List] -> {}, 1],
		"Curations" -> Replace[EntityValue[entities, "Curation"], Except[_String] -> "Harvested", 1]
	|>
]

(* rank: exact label, label prefix, label substring, name substring, taxonomy hit *)
queryScore[query_String, label_String, name_String, taxonomy_List, ignoreCase_] := Which[
	StringMatchQ[label, query, IgnoreCase -> ignoreCase], 0,
	StringStartsQ[label, query, IgnoreCase -> ignoreCase], 1,
	StringContainsQ[label, query, IgnoreCase -> ignoreCase], 2,
	StringContainsQ[name, query, IgnoreCase -> ignoreCase], 3,
	AnyTrue[taxonomy, StringContainsQ[#, query, IgnoreCase -> ignoreCase] &], 4,
	True, Missing["NoMatch"]
]

AlgorithmSearch[query_String, opts : OptionsPattern[]] := iAlgorithmSearch[query, <||>, opts]

AlgorithmSearch[criteria_Association, opts : OptionsPattern[]] := iAlgorithmSearch[All, criteria, opts]

AlgorithmSearch[criteria : {__Rule}, opts : OptionsPattern[]] := iAlgorithmSearch[All, Association[criteria], opts]

AlgorithmSearch[query_String, criteria_Association, opts : OptionsPattern[]] := iAlgorithmSearch[query, criteria, opts]

AlgorithmSearch[query_String, criteria : {__Rule}, opts : OptionsPattern[]] := iAlgorithmSearch[query, Association[criteria], opts]

iAlgorithmSearch[query_, criteria_Association, opts : OptionsPattern[AlgorithmSearch]] := Module[{
	type = OptionValue[AlgorithmSearch, {opts}, "Type"],
	curation = OptionValue[AlgorithmSearch, {opts}, "Curation"],
	maxItems = OptionValue[AlgorithmSearch, {opts}, MaxItems],
	ignoreCase = TrueQ @ OptionValue[AlgorithmSearch, {opts}, IgnoreCase],
	shortTypes, rows
},
	If[! MatchQ[type, All | Alternatives @@ Keys[$searchEntityTypes]],
		Message[AlgorithmSearch::type, type, Keys[$searchEntityTypes]];
		Return @ Failure["InvalidType", <|"Value" -> type|>]
	];
	If[! MatchQ[curation, All | "Curated" | "Harvested"],
		Message[AlgorithmSearch::curation, curation];
		Return @ Failure["InvalidCuration", <|"Value" -> curation|>]
	];
	shortTypes = Replace[type, All -> Keys[$searchEntityTypes], {0}] // Replace[t_String :> {t}];
	rows = Join @@ Map[searchTypeRows[#, query, criteria, curation, ignoreCase] &, shortTypes];
	(* registry implementation records live outside the store; include them *)
	If[MemberQ[shortTypes, "Implementation"],
		rows = Join[rows, registryImplementationRows[query, criteria, curation, ignoreCase]]
	];
	rows = SortBy[rows, {#Score &, Replace[#Curation, {"Curated" -> 0, _ -> 1}] &, #Label &}];
	rows = Take[rows, UpTo @ Replace[maxItems, All -> Length[rows]]];
	Dataset @ Map[KeyDrop[#, "Score"] &, rows]
]

searchTypeRows[shortType_String, query_, criteria_Association, curation_, ignoreCase_] := Module[{
	columns = searchColumns[$searchEntityTypes[shortType]], scores, keep, criteriaValues
},
	scores = If[query === All,
		ConstantArray[0, Length[columns["Entities"]]],
		MapThread[
			queryScore[query, #1, #2, #3, ignoreCase] &,
			{columns["Labels"], columns["Names"], columns["Taxonomies"]}
		]
	];
	keep = Flatten @ Position[scores, _Integer, {1}, Heads -> False];
	If[curation =!= All,
		keep = Select[keep, columns["Curations"][[#]] === curation &]
	];
	If[criteria =!= <||>,
		criteriaValues = Map[
			Function[key, key -> EntityValue[columns["Entities"], key]],
			Keys[criteria]
		] // Association;
		keep = Select[keep,
			Function[index, AllTrue[Normal[criteria],
				MatchQ[criteriaValues[First[#]][[index]], Last[#]] &]]
		]
	];
	Map[
		<|
			"Label" -> columns["Labels"][[#]],
			"Type" -> shortType,
			"ID" -> columns["Names"][[#]],
			"Curation" -> columns["Curations"][[#]],
			"Entity" -> columns["Entities"][[#]],
			"Score" -> scores[[#]]
		|> &,
		keep
	]
]

registryImplementationRows[query_, criteria_Association, curation_, ignoreCase_] := Module[{records},
	If[curation === "Harvested", Return[{}]];
	records = Select[$algorithmsRegistry, Lookup[#, "Type"] === "Implementation" &];
	records = Select[records,
		Function[record, AllTrue[Normal[criteria], MatchQ[Lookup[record, First[#]], Last[#]] &]]
	];
	KeyValueMap[
		Function[{id, record},
			With[{score = If[query === All, 0, queryScore[query, id, id, {}, ignoreCase]]},
				If[MissingQ[score], Nothing,
					<|"Label" -> id, "Type" -> "Implementation", "ID" -> id,
						"Curation" -> "Curated", "Entity" -> Missing["RegistryOnly"], "Score" -> score|>
				]
			]
		],
		records
	]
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
