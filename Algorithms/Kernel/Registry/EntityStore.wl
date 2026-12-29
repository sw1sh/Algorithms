(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[AlgorithmEntityStore]


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[priorArtData]
PackageScoped[priorArtRegister]


(* ::Section:: *)
(*UsageMessages*)


AlgorithmEntityStore::usage = "AlgorithmEntityStore[] registers and gives the prior-art EntityStore aggregated from the harvested algorithm databases, with entity types \"AlgorithmProblem\", \"NamedAlgorithm\", \"AlgorithmImplementation\" and \"AlgorithmSource\". AlgorithmEntityStore[\"Sources\"] gives the per-database harvest metadata as a Dataset."


(* ::Section:: *)
(*Function Definitions*)


(* Data/PriorArt.wxf is the aggregated prior-art harvest (see data-sources/ at
   the repo root): problems, named algorithms, implementations, and the
   meta-registry of the harvested databases themselves. EntityStore is the
   read-only presentation layer (docs/DESIGN.md 2.7); property values are plain
   data, never held code. Prose descriptions come only from NIST DADS
   (public domain) and Wikidata (CC0); share-alike and proprietary sources contribute only
   uncopyrightable facts: labels, slugs, URLs, taxonomy, years and counts. *)

AlgorithmEntityStore::noasset = "The PriorArt data asset was not found at `1`.";

priorArtData[] := Module[{location, data},
	location = Quiet @ PacletObject["Wolfram/Algorithms"]["AssetLocation", "PriorArt"];
	If[! StringQ[location] || ! FileExistsQ[location],
		Failure["PriorArtMissing", <|
			"MessageTemplate" -> AlgorithmEntityStore::noasset,
			"MessageParameters" -> {location}
		|>],
		data = Import[location, "WXF"];
		If[AssociationQ[data] && MatchQ[data["EntityStore"], _EntityStore],
			priorArtData[] = data,
			Failure["PriorArtCorrupt", <|
				"MessageTemplate" -> "The PriorArt data asset at `1` did not deserialize to the expected association.",
				"MessageParameters" -> {location}
			|>]
		]
	]
]

(* register once per store value; EntityRegister is idempotent but not free *)
priorArtRegister[store_EntityStore] := priorArtRegister[store] = (
	EntityRegister[store];
	store
)

AlgorithmEntityStore[] := With[{data = priorArtData[]},
	If[FailureQ[data], data, priorArtRegister[data["EntityStore"]]]
]

AlgorithmEntityStore["Sources"] := With[{data = priorArtData[]},
	If[FailureQ[data], data, Dataset[data["Sources"]]]
]
