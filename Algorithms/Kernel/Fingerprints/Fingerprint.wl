(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[BehavioralFingerprint]
PackageExported[BehavioralClassify]


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[$sortingBattery]


(* ::Section:: *)
(*UsageMessages*)


BehavioralFingerprint::usage = "BehavioralFingerprint[impl] runs a comparison-sorting implementation impl[list, compare] over the versioned instance battery with an instrumented comparator and gives its operation-count fingerprint: counts per instance family and size, a fitted growth exponent, and a fingerprint hash. Equal fingerprints mean the implementations are indistinguishable at this battery, never that they are the same algorithm."
BehavioralClassify::usage = "BehavioralClassify[<|name -> impl, ...|>] fingerprints each implementation and groups them into behavioral classes by exact count-vector agreement."


(* ::Section:: *)
(*Function Definitions*)


(* The v0 identity mechanism (docs/DESIGN.md 1, prototype-validated in docs/REVIEW.md):
   intercepted-operation count vectors over a versioned battery with pinned
   seeds. Semantics are asymmetric by design — equal fingerprints put two
   implementations in one BehavioralClass ("indistinguishable at battery
   B_vN"), never an auto-merge; distinct fingerprints are a recorded
   separation. A lookup table is exposed instantly: zero intercepted
   comparisons. CI draws fresh generator seeds after submission; these pinned
   seeds are the citable baseline battery.

   Contract: a comparison-sorting implementation is impl[list, compare] where
   compare[a, b] gives True when a is ordered no later than b, and the
   implementation performs all its element comparisons through compare. *)

$sortingBattery = <|
	"Name" -> "ComparisonSorting-v1",
	"Sizes" -> {64, 256, 1024},
	"Seeds" -> {0, 1, 2, 3, 4},
	"Families" -> <|
		"Random" -> Function[{n, seed}, BlockRandom[RandomSample[Range[n]], RandomSeeding -> seed]],
		"Sorted" -> Function[{n, seed}, Range[n]],
		"Reverse" -> Function[{n, seed}, Reverse[Range[n]]],
		"FewUnique" -> Function[{n, seed}, BlockRandom[RandomChoice[Range[8], n], RandomSeeding -> seed]],
		"Sawtooth" -> Function[{n, seed}, Mod[Range[n], 16]],
		"OrganPipe" -> Function[{n, seed}, Join[Range[Ceiling[n/2]], Reverse[Range[Floor[n/2]]]]]
	|>
|>

(* deterministic families are run once regardless of the seed list *)
deterministicFamilyQ[family_String] := MemberQ[{"Sorted", "Reverse", "Sawtooth", "OrganPipe"}, family]

countedRun[impl_, instance_List] := Module[{count = 0, output, valid},
	(* deep recursion is data here, not an error: first-pivot quicksort on a
	   sorted instance recurses to the instance length by design *)
	output = Block[{$RecursionLimit = 2^16},
		TimeConstrained[
			impl[instance, Function[{a, b}, count++; a <= b]],
			30,
			$fingerprintTimeout
		]
	];
	valid = ListQ[output] && OrderedQ[output] && Sort[output] === Sort[instance];
	<|"Count" -> count, "Valid" -> valid|>
]

BehavioralFingerprint[impl_] := Module[{battery = $sortingBattery, counts, valid, exponent, flat},
	counts = Association @ KeyValueMap[
		Function[{family, generator},
			family -> Association @ Map[
				Function[n,
					n -> If[deterministicFamilyQ[family],
						countedRun[impl, generator[n, 0]]["Count"],
						Association @ Map[# -> countedRun[impl, generator[n, #]]["Count"] &, battery["Seeds"]]
					]
				],
				battery["Sizes"]
			]
		],
		battery["Families"]
	];
	valid = AllTrue[
		Flatten @ KeyValueMap[
			Function[{family, generator},
				Map[countedRun[impl, generator[#, 0]]["Valid"] &, {Min[battery["Sizes"]]}]
			],
			battery["Families"]
		],
		TrueQ
	];
	(* growth exponent from median counts on the Random family *)
	flat = Map[Median @ Values[Replace[#, c_Integer :> <|0 -> c|>]] &, counts["Random"]];
	exponent = fitExponent[battery["Sizes"], Values[flat]];
	<|
		"Battery" -> battery["Name"],
		"Counts" -> counts,
		"Valid" -> valid,
		"GrowthExponent" -> exponent,
		"Hash" -> "WAR-BF-" <> IntegerString[Hash[counts, "SHA256"], 16, 16]
	|>
]

fitExponent[sizes_List, counts_List] := Quiet @ Check[
	Module[{logSizes = N @ Log[sizes], logCounts = N @ Log[Max[#, 1] & /@ counts]},
		Round[Last @ LeastSquares[Transpose[{ConstantArray[1., Length[logSizes]], logSizes}], logCounts], 0.01]
	],
	Indeterminate
]

BehavioralClassify[implementations_Association] := Module[{fingerprints},
	fingerprints = BehavioralFingerprint /@ implementations;
	Values @ GroupBy[
		Normal[fingerprints],
		Function[entry, entry[[2, "Hash"]]],
		Function[group, <|
			"Members" -> Keys[group],
			"Hash" -> group[[1, 2, "Hash"]],
			"Battery" -> group[[1, 2, "Battery"]],
			"GrowthExponent" -> group[[1, 2, "GrowthExponent"]]
		|>]
	]
]
