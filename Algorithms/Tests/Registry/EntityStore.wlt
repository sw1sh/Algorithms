BeginTestSection["EntityStore"]

(* The aggregated prior-art store: four entity types built from the eleven
   harvested databases in data-sources/. Count floors are set from the
   2026-08-03 harvest (5459 problems, 6869 algorithms, 2582 implementations)
   with headroom so a re-harvest cannot flap the suite; the AlgorithmSource
   count is pinned exactly to the eleven harvested source files. *)

VerificationTest[
	MatchQ[AlgorithmEntityStore[], _EntityStore],
	True,
	TestID -> "Store-Loads-And-Registers"
]

VerificationTest[
	EntityValue["NamedAlgorithm", "EntityCount"] > 4000,
	True,
	TestID -> "NamedAlgorithm-Count-Floor"
]

VerificationTest[
	EntityValue["AlgorithmProblem", "EntityCount"] > 500,
	True,
	TestID -> "AlgorithmProblem-Count-Floor"
]

VerificationTest[
	EntityValue["AlgorithmImplementation", "EntityCount"] > 2000,
	True,
	TestID -> "AlgorithmImplementation-Count-Floor"
]

VerificationTest[
	EntityValue["AlgorithmSource", "EntityCount"],
	11,
	TestID -> "AlgorithmSource-Count-Is-The-Eleven-Harvested-Databases"
]

(* sampled famous entity: quicksort merges crosslinks + dads + mit-algwiki *)
VerificationTest[
	StringQ[Entity["NamedAlgorithm", "quicksort"]["Label"]] &&
	Length[Entity["NamedAlgorithm", "quicksort"]["Sources"]] >= 2,
	True,
	TestID -> "Quicksort-Merged-Across-Sources"
]

VerificationTest[
	VectorQ[EntityValue["AlgorithmSource", "License"], StringQ],
	True,
	TestID -> "Every-Source-Has-A-License"
]

(* the license gate: prose descriptions are admitted only from public-domain
   DADS and the CC0 Wikidata harvest; BY-SA and proprietary sources
   contribute facts only *)
VerificationTest[
	SubsetQ[{"dads", "wikidata"},
		Union[DeleteMissing[EntityValue["NamedAlgorithm", "DescriptionSource"]]]],
	True,
	TestID -> "Descriptions-Only-From-Public-Domain-Sources"
]

(* wikidata crosslinking: a famous algorithm carries its Wikidata item id *)
VerificationTest[
	StringMatchQ[Entity["NamedAlgorithm", "quicksort"]["WikidataID"],
		"Q" ~~ DigitCharacter ..],
	True,
	TestID -> "Famous-Algorithm-Carries-WikidataID"
]

VerificationTest[
	Entity["AlgorithmProblem", "comparison-sorting"]["RegistryID"],
	"WAR-P-000001",
	TestID -> "Curated-Problem-Carries-RegistryID"
]

VerificationTest[
	MatchQ[AlgorithmEntityStore["Sources"], _Dataset],
	True,
	TestID -> "Sources-Metadata-Is-A-Dataset"
]

(* scope boundary *)
VerificationTest[
	MatchQ[AlgorithmEntityStore[42], _AlgorithmEntityStore],
	True,
	TestID -> "Out-Of-Scope-Input-Unevaluated"
]

EndTestSection[]
