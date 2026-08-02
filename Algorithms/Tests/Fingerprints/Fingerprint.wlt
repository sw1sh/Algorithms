BeginTestSection["Fingerprint"]

(* shrink the battery for test speed; the full battery is the citable baseline *)
Wolfram`Algorithms`PackageScope`$sortingBattery = Join[
	Wolfram`Algorithms`PackageScope`$sortingBattery,
	<|"Sizes" -> {64, 256}, "Seeds" -> {0, 1}|>
];

VerificationTest[
	Module[{fp = BehavioralFingerprint[Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-merge"]]},
		{fp["Valid"], 1.0 <= fp["GrowthExponent"] <= 1.6}
	],
	{True, True},
	TestID -> "MergeSort-Valid-With-NLogN-Range-Exponent"
]

VerificationTest[
	Module[{fp = BehavioralFingerprint[Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-lookupcheat"]]},
		{fp["Valid"], fp["GrowthExponent"], fp["Counts"]["Random"][64]}
	],
	{False, 0., <|0 -> 0, 1 -> 0|>},
	TestID -> "LookupTable-Cheat-Exposed-Zero-Comparisons"
]

VerificationTest[
	Length @ BehavioralClassify[
		KeyTake[Wolfram`Algorithms`PackageScope`registryImplementation,
			{"WAR-I-insertion", "WAR-I-merge", "WAR-I-quickfirst"}]],
	3,
	TestID -> "Three-Sorts-Three-Distinct-Classes"
]

VerificationTest[
	BehavioralFingerprint[Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-insertion"]]["Hash"] ===
	BehavioralFingerprint[Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-insertion"]]["Hash"],
	True,
	TestID -> "Fingerprint-Deterministic-Across-Runs"
]

EndTestSection[]
