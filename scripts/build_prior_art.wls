#!/usr/bin/env wolframscript
(* Build Algorithms/Data/PriorArt.wxf, the aggregated prior-art EntityStore
   harvested from data-sources/*.json.

       wolframscript -f scripts/build_prior_art.wls

   Merges records by slug, crosslinks aliases, keeps every source URL, and
   admits prose descriptions only from license-clean sources: the public-domain
   NIST DADS dictionary (preferred) and the CC0 Wikidata harvest (fallback,
   marked DescriptionSource -> "wikidata"). Wikidata also contributes QIDs
   (WikidataID) to matching NamedAlgorithm entities; harvest records matching
   no existing entity become new NamedAlgorithm entities. Every other source
   contributes only uncopyrightable facts.

   The output is deterministic for fixed data-sources/ inputs: entity keys are
   sorted, merge order is the fixed ingestion order below, and the payload's
   Generated date is the latest per-source retrieval date, never the wall
   clock. The shipped artifact is the WXF; this script is its only writer. *)

$ProgressReporting = False;

repoRoot = DirectoryName[$InputFileName, 2];
srcDir = FileNameJoin[{repoRoot, "data-sources"}];
outDir = FileNameJoin[{repoRoot, "Algorithms", "Data"}];
outFile = FileNameJoin[{outDir, "PriorArt.wxf"}];
If[! DirectoryQ[outDir], CreateDirectory[outDir, CreateIntermediateDirectories -> True]];

fail[msg__] := (Print["BUILD FAIL: ", msg]; Exit[1]);

files = Sort @ FileNames["*.json", srcDir];
raw = Association @ Map[FileBaseName[#] -> Import[#, "RawJSON"] &, files];
sourceKeys = Keys[raw];
Print["sources: ", sourceKeys];

(* ---- meta sanity ---- *)
Scan[
	If[raw[#]["meta"]["source"] =!= #, fail["meta.source mismatch for ", #]] &,
	sourceKeys
];

(* ---- license gate BY CONSTRUCTION: only dads (public domain) and wikidata
   (CC0) records may carry prose; dads CRC-copyright entries must be bare ---- *)
$descriptionSources = {"dads", "wikidata"};
Scan[
	Function[key,
		If[! MemberQ[$descriptionSources, key] &&
				AnyTrue[raw[key]["records"], KeyExistsQ[#, "description"] &],
			fail["description prose found in non-public-domain source ", key]
		]
	],
	sourceKeys
];
If[AnyTrue[raw["dads"]["records"],
		TrueQ[Lookup[Lookup[#, "extra", <||>], "crcCopyright", False]] && KeyExistsQ[#, "description"] &],
	fail["CRC-copyright dads entry carries a description"]
];

(* ---- alias resolution (crosslinks canonical first, then dads aliases) ---- *)
crosslinkSlugSet = Association[Map[#["slug"] -> True &, raw["crosslinks"]["records"]]];
aliasMap = <||>;
Scan[
	Function[r,
		Scan[
			Function[a,
				If[! KeyExistsQ[aliasMap, a] && ! KeyExistsQ[crosslinkSlugSet, a],
					aliasMap[a] = r["slug"]
				]
			],
			Lookup[Lookup[r, "extra", <||>], "aliases", {}]
		]
	],
	raw["crosslinks"]["records"]
];
Scan[
	Function[r,
		With[{canon = Lookup[aliasMap, r["slug"], r["slug"]]},
			Scan[
				Function[a,
					If[! KeyExistsQ[aliasMap, a] && ! KeyExistsQ[crosslinkSlugSet, a] && a =!= canon,
						aliasMap[a] = canon
					]
				],
				Lookup[Lookup[r, "extra", <||>], "aliases", {}]
			]
		]
	],
	raw["dads"]["records"]
];
resolve[s_String] := Lookup[aliasMap, s, s];
Print["alias entries: ", Length[aliasMap]];

(* ---- merge machinery: first-wins scalars, unioned lists, union-of-URL sources ---- *)
mergeEntity[old_Association, new_Association] := Module[{ent = old},
	Scan[
		Function[k, If[! KeyExistsQ[ent, k] && KeyExistsQ[new, k], ent[k] = new[k]]],
		{"Label", "Description", "DescriptionSource", "Problem", "Year", "Authors",
			"QuantumSpeedup", "GAMSClass", "WikidataID"}
	];
	Scan[
		Function[k,
			With[{joined = DeleteDuplicates @ Join[Lookup[ent, k, {}], Lookup[new, k, {}]]},
				If[joined =!= {}, ent[k] = joined]
			]
		],
		{"Taxonomy", "ComplexityClaims"}
	];
	ent["Sources"] = Merge[
		{Lookup[ent, "Sources", <||>], Lookup[new, "Sources", <||>]},
		DeleteDuplicates @* Apply[Join]
	];
	ent
];

SetAttributes[addEntity, HoldFirst];
addEntity[store_, slug_String, new_Association] :=
	store[slug] = mergeEntity[Lookup[store, slug, <||>], new];

deSlug[s_String] := StringRiffle[Capitalize /@ StringSplit[s, "-"], " "];

$algs = <||>;
$probs = <||>;

(* ================= NamedAlgorithm ingestion (label priority order) ================= *)

(* crosslinks: curated famous-algorithm terms (CC0), aliases already folded in *)
clMetaURL = raw["crosslinks"]["meta"]["url"];
Scan[
	Function[r,
		If[r["kind"] === "Term" && KeyExistsQ[r, "problemSlug"],
			addEntity[$algs, r["slug"],
				<|
					"Label" -> r["label"],
					"Taxonomy" -> Lookup[r, "taxonomy", {}],
					"Problem" -> r["problemSlug"],
					"Sources" -> <|"crosslinks" ->
						{Lookup[r, "url", Lookup[Lookup[r, "extra", <||>], "mathworldUrl", clMetaURL]]}|>
				|>
			]
		]
	],
	raw["crosslinks"]["records"]
];

(* dads algorithms: public-domain descriptions ride along *)
Scan[
	Function[r,
		If[r["kind"] === "Algorithm",
			addEntity[$algs, resolve[r["slug"]],
				Association @ Join[
					{
						"Label" -> r["label"],
						"Taxonomy" -> Lookup[r, "taxonomy", {}],
						"Sources" -> <|"dads" -> {r["url"]}|>
					},
					If[StringQ[Lookup[r, "description"]],
						{"Description" -> r["description"], "DescriptionSource" -> "dads"},
						{}
					]
				]
			]
		]
	],
	raw["dads"]["records"]
];

(* mit-algwiki: problem links, years, authors, raw complexity claims *)
Scan[
	Function[r,
		Module[{claims = {}, props},
			If[StringQ[Lookup[r, "complexityRaw"]],
				AppendTo[claims, <|"Raw" -> r["complexityRaw"], "Kind" -> "Time", "Source" -> "mit-algwiki"|>]
			];
			If[StringQ[Lookup[r, "spaceComplexityRaw"]],
				AppendTo[claims, <|"Raw" -> r["spaceComplexityRaw"], "Kind" -> "Space", "Source" -> "mit-algwiki"|>]
			];
			props = Join[
				{
					"Label" -> r["label"],
					"Taxonomy" -> Lookup[r, "taxonomy", {}],
					"Problem" -> r["problemSlug"],
					"ComplexityClaims" -> claims,
					"Sources" -> <|"mit-algwiki" -> {r["url"]}|>
				},
				If[IntegerQ[Lookup[r, "year"]], {"Year" -> r["year"]}, {}],
				If[MatchQ[Lookup[r, "authors"], {__String}], {"Authors" -> r["authors"]}, {}]
			];
			addEntity[$algs, resolve[r["slug"]], Association @ props]
		]
	],
	raw["mit-algwiki"]["records"]
];

(* quantum-zoo *)
Scan[
	Function[r,
		addEntity[$algs, resolve[r["slug"]],
			<|
				"Label" -> r["label"],
				"Taxonomy" -> Lookup[r, "taxonomy", {}],
				"QuantumSpeedup" -> r["quantumSpeedup"],
				"Sources" -> <|"quantum-zoo" -> {r["url"]}|>
			|>
		]
	],
	raw["quantum-zoo"]["records"]
];

(* cpalgorithms algorithms *)
Scan[
	Function[r,
		If[r["kind"] === "Algorithm",
			addEntity[$algs, resolve[r["slug"]],
				<|
					"Label" -> r["label"],
					"Taxonomy" -> Lookup[r, "taxonomy", {}],
					"Sources" -> <|"cpalgorithms" -> {r["url"]}|>
				|>
			]
		]
	],
	raw["cpalgorithms"]["records"]
];

(* pwc methods *)
Scan[
	Function[r,
		If[r["kind"] === "Algorithm",
			addEntity[$algs, resolve[r["slug"]],
				Association @ Join[
					{
						"Label" -> r["label"],
						"Taxonomy" -> Lookup[r, "taxonomy", {}],
						"Sources" -> <|"pwc-methods" -> {r["url"]}|>
					},
					If[IntegerQ[Lookup[r, "year"]], {"Year" -> r["year"]}, {}]
				]
			]
		]
	],
	raw["pwc-methods"]["records"]
];

(* wikidata: CC0 facts (QID, year, authors, worst-case time-complexity claims).
   Records matching no existing entity create a new NamedAlgorithm; records
   sharing a slug are ordered so the one with an English Wikipedia sitelink
   wins first-wins scalar merges (a QID with a sitelink is the richer item).
   Descriptions are deliberately NOT ingested here: dads prose is preferred,
   so wikidata descriptions are applied in a dedicated pass further down,
   after every dads record (including Terms) has had its chance. *)
wikidataRecords = SortBy[
	MapIndexed[{#1, First[#2]} &, raw["wikidata"]["records"]],
	{
		#[[1]]["slug"] &,
		If[StringContainsQ[#[[1]]["url"], "en.wikipedia.org/"], 0, 1] &,
		Last
	}
][[All, 1]];
Scan[
	Function[r,
		addEntity[$algs, resolve[r["slug"]],
			Association @ Join[
				{
					"Label" -> r["label"],
					"Taxonomy" -> Lookup[r, "taxonomy", {}],
					"WikidataID" -> r["extra"]["qid"],
					"Sources" -> <|"wikidata" -> {r["url"]}|>
				},
				If[IntegerQ[Lookup[r, "year"]], {"Year" -> r["year"]}, {}],
				If[MatchQ[Lookup[r, "authors"], {__String}], {"Authors" -> r["authors"]}, {}],
				If[StringQ[Lookup[r, "complexityRaw"]],
					{"ComplexityClaims" ->
						{<|"Raw" -> r["complexityRaw"], "Kind" -> "Time", "Source" -> "wikidata"|>}},
					{}
				]
			]
		]
	],
	wikidataRecords
];

(* ================= AlgorithmProblem ingestion (label priority order) ================= *)

Scan[
	Function[r,
		If[r["kind"] === "Problem",
			addEntity[$probs, resolve[r["slug"]],
				Association @ Join[
					{
						"Label" -> r["label"],
						"Taxonomy" -> Lookup[r, "taxonomy", {}],
						"Sources" -> <|"dads" -> {r["url"]}|>
					},
					If[StringQ[Lookup[r, "description"]],
						{"Description" -> r["description"], "DescriptionSource" -> "dads"},
						{}
					]
				]
			]
		]
	],
	raw["dads"]["records"]
];

Scan[
	Function[r,
		addEntity[$probs, resolve[r["slug"]],
			<|
				"Label" -> r["label"],
				"Taxonomy" -> Lookup[r, "taxonomy", {}],
				"Sources" -> <|"stonybrook" -> {r["url"]}|>
			|>
		]
	],
	raw["stonybrook"]["records"]
];

Scan[
	Function[r,
		If[r["kind"] === "Problem",
			addEntity[$probs, resolve[r["slug"]],
				<|
					"Label" -> r["label"],
					"Taxonomy" -> Lookup[r, "taxonomy", {}],
					"Sources" -> <|"cpalgorithms" -> {r["url"]}|>
				|>
			]
		]
	],
	raw["cpalgorithms"]["records"]
];

Scan[
	Function[r,
		addEntity[$probs, resolve[r["slug"]],
			<|
				"Label" -> r["label"],
				"Taxonomy" -> Lookup[r, "taxonomy", {}],
				"GAMSClass" -> r["extra"]["gamsClass"],
				"Sources" -> <|"gams" -> {r["url"]}|>
			|>
		]
	],
	raw["gams"]["records"]
];

Scan[
	Function[r,
		If[r["kind"] === "Task",
			addEntity[$probs, resolve[r["slug"]],
				<|
					"Label" -> r["label"],
					"Taxonomy" -> Lookup[r, "taxonomy", {}],
					"Sources" -> <|"pwc-methods" -> {r["extra"]["pwcUrl"]}|>
				|>
			]
		]
	],
	raw["pwc-methods"]["records"]
];

Scan[
	Function[r,
		addEntity[$probs, resolve[r["slug"]],
			<|
				"Label" -> r["label"],
				"Sources" -> <|"rosettacode" -> {r["url"]}|>
			|>
		]
	],
	raw["rosettacode"]["records"]
];

(* mit-algwiki implied problem families: label is the family name, URL is the
   family page (variation suffix stripped) *)
Scan[
	Function[r,
		With[{tax = Lookup[r, "taxonomy", {}]},
			addEntity[$probs, r["problemSlug"],
				<|
					"Label" -> If[Length[tax] >= 2, tax[[2]], deSlug[r["problemSlug"]]],
					"Taxonomy" -> Take[tax, UpTo[2]],
					"Sources" -> <|"mit-algwiki" -> {StringReplace[r["url"], "/variations/" ~~ ___ -> ""]}|>
				|>
			]
		]
	],
	raw["mit-algwiki"]["records"]
];

(* crosslinks canonical problem slugs (lowest label priority: de-slugged) *)
Scan[
	Function[r,
		If[KeyExistsQ[r, "problemSlug"],
			addEntity[$probs, r["problemSlug"],
				<|
					"Label" -> deSlug[r["problemSlug"]],
					"Sources" -> <|"crosslinks" -> {clMetaURL}|>
				|>
			]
		]
	],
	raw["crosslinks"]["records"]
];

(* dads Term records: merge-only (descriptions, URLs, taxonomy) into entities
   already established by other sources; terms create no entities themselves *)
Scan[
	Function[r,
		If[r["kind"] === "Term",
			With[{s = resolve[r["slug"]]},
				With[{props = Association @ Join[
						{
							"Taxonomy" -> Lookup[r, "taxonomy", {}],
							"Sources" -> <|"dads" -> {r["url"]}|>
						},
						If[StringQ[Lookup[r, "description"]],
							{"Description" -> r["description"], "DescriptionSource" -> "dads"},
							{}
						]
					]},
					If[KeyExistsQ[$algs, s], addEntity[$algs, s, props]];
					If[KeyExistsQ[$probs, s], addEntity[$probs, s, props]]
				]
			]
		]
	],
	raw["dads"]["records"]
];

(* wikidata description pass: strictly a fallback, so it runs after every dads
   record has been merged; an entity that already carries a (dads) description
   keeps it, and only description-less algorithm entities take the CC0 prose *)
Scan[
	Function[r,
		If[StringQ[Lookup[r, "description"]],
			With[{s = resolve[r["slug"]]},
				If[KeyExistsQ[$algs, s] && ! KeyExistsQ[$algs[s], "Description"],
					$algs[s] = Join[$algs[s],
						<|"Description" -> r["description"], "DescriptionSource" -> "wikidata"|>]
				]
			]
		]
	],
	wikidataRecords
];

(* ================= curated registry overlay =================
   The kernel mini-registry currently holds 2 problems and 3 algorithms
   (docs/DESIGN.md 8 targets ~20); every registry entry is overlaid here with
   Curation -> Curated and its RegistryID. VerificationPredicate deliberately
   NOT included: no executable code in the store. *)

curatedOverlay[store_, slug_, overlay_] := Module[{ent = Lookup[store, slug, <||>]},
	ent = mergeEntity[ent, overlay];
	(* curated label wins over harvested label *)
	ent["Label"] = overlay["Label"];
	ent["Curation"] = "Curated";
	ent["RegistryID"] = overlay["RegistryID"];
	ent
];

$probs["comparison-sorting"] = curatedOverlay[$probs, "comparison-sorting", <|
	"RegistryID" -> "WAR-P-000001",
	"Label" -> "Comparison sorting",
	"MachineModel" -> "WordRAM",
	"CostMeasure" -> "Comparisons",
	"Parameters" -> <|"n" -> "ElementCount"|>,
	"InputEncoding" -> "WAR-ENC-List-v1",
	"Completeness" -> "Characterized",
	"Status" -> "Active",
	"Taxonomy" -> {"Sorting", "Comparison"}
|>];

$probs["solving-linear-systems"] = curatedOverlay[$probs, "solving-linear-systems", <|
	"RegistryID" -> "WAR-P-000002",
	"Label" -> "Linear system solving, dense or sparse",
	"MachineModel" -> "RealRAM",
	"CostMeasure" -> "Flops",
	"Parameters" -> <|"n" -> "Dimension", "nnz" -> "NonzeroCount"|>,
	"InputEncoding" -> "WAR-ENC-MatrixRHS-v1",
	"Completeness" -> "Stub",
	"Status" -> "Active",
	"Taxonomy" -> {"LinearAlgebra", "Solve"}
|>];

$algs["insertion-sort"] = curatedOverlay[$algs, "insertion-sort", <|
	"RegistryID" -> "WAR-A-000001",
	"Label" -> "Insertion sort",
	"Problem" -> "comparison-sorting",
	"ComplexityClaims" -> {
		<|"Raw" -> "n^2 (CostMeasure: Comparisons, Case: Worst)", "Kind" -> "Time", "Source" -> "registry"|>
	}
|>];

$algs["merge-sort"] = curatedOverlay[$algs, "merge-sort", <|
	"RegistryID" -> "WAR-A-000002",
	"Label" -> "Merge sort",
	"Problem" -> "comparison-sorting",
	"ComplexityClaims" -> {
		<|"Raw" -> "n log n (CostMeasure: Comparisons, Case: Worst)", "Kind" -> "Time", "Source" -> "registry"|>
	}
|>];

$algs["quicksort-first-element-pivot"] = curatedOverlay[$algs, "quicksort-first-element-pivot", <|
	"RegistryID" -> "WAR-A-000003",
	"Label" -> "Quicksort, first-element pivot",
	"Problem" -> "comparison-sorting",
	"Taxonomy" -> {"Sorting", "Comparison"},
	"ComplexityClaims" -> {
		<|"Raw" -> "n^2 (CostMeasure: Comparisons, Case: Worst)", "Kind" -> "Time", "Source" -> "registry"|>,
		<|"Raw" -> "n log n (CostMeasure: Comparisons, Case: Average)", "Kind" -> "Time", "Source" -> "registry"|>
	}
|>];

(* everything not curated is harvested *)
$algs = Map[If[KeyExistsQ[#, "Curation"], #, Append[#, "Curation" -> "Harvested"]] &, $algs];
$probs = Map[If[KeyExistsQ[#, "Curation"], #, Append[#, "Curation" -> "Harvested"]] &, $probs];

(* ================= AlgorithmImplementation ================= *)

$impls = <||>;
uniqueImplName[base_String] := Module[{name = base, i = 2},
	While[KeyExistsQ[$impls, name], name = base <> "-" <> ToString[i]; i++];
	name
];
langSlugMap = <|"C++" -> "cpp", "Java" -> "java", "Python" -> "python", "Rust" -> "rust"|>;

Scan[
	Function[r,
		With[{name = uniqueImplName[
				r["slug"] <> "-" <> Lookup[langSlugMap, r["language"], ToLowerCase[r["language"]]]]},
			$impls[name] = <|
				"Label" -> r["label"] <> " (" <> r["language"] <> ")",
				"Algorithm" -> resolve[r["slug"]],
				"Language" -> r["language"],
				"URL" -> r["url"],
				"Repository" -> r["extra"]["repo"],
				"License" -> "MIT",
				"Source" -> "thealgorithms"
			|>
		]
	],
	raw["thealgorithms"]["records"]
];

slugify[s_String] := StringTrim[
	StringReplace[ToLowerCase[s], Except[LetterCharacter | DigitCharacter] .. -> "-"], "-"];

Scan[
	Function[r,
		Scan[
			Function[impl,
				Module[{name, repo},
					name = uniqueImplName[r["slug"] <> "-" <> slugify[impl["label"]]];
					repo = FirstCase[
						StringCases[impl["url"],
							"github.com/" ~~ org : (Except["/"] ..) ~~ "/" ~~ rep : (Except["/"] ..) :>
								org <> "/" <> StringTrim[rep, ".git"]],
						_String, Missing["NotAvailable"]];
					$impls[name] = Association @ Join[
						{
							"Label" -> r["label"] <> " (" <> impl["label"] <> ")",
							"Algorithm" -> resolve[r["slug"]],
							"URL" -> impl["url"],
							"Source" -> "quantum-zoo"
						},
						If[StringQ[repo], {"Repository" -> repo}, {}]
					]
				]
			],
			Lookup[Lookup[r, "extra", <||>], "implementations", {}]
		]
	],
	raw["quantum-zoo"]["records"]
];

(* implementation counts back onto algorithms *)
implCounts = Counts[Lookup[Values[$impls], "Algorithm"]];
$algs = Association @ KeyValueMap[
	Function[{k, v}, k -> Append[v, "ImplementationCount" -> Lookup[implCounts, k, 0]]],
	$algs
];

(* collapse single-URL source lists to plain strings *)
collapseSources[ent_Association] :=
	If[KeyExistsQ[ent, "Sources"],
		Append[ent, "Sources" -> Map[If[ListQ[#] && Length[#] === 1, First[#], #] &, ent["Sources"]]],
		ent
	];
$algs = Map[collapseSources, $algs];
$probs = Map[collapseSources, $probs];

(* ================= AlgorithmSource: the meta-registry ================= *)

$sources = Association @ Map[
	Function[key,
		key -> <|
			"Label" -> raw[key]["meta"]["sourceLabel"],
			"URL" -> raw[key]["meta"]["url"],
			"License" -> raw[key]["meta"]["license"],
			"LicenseNote" -> raw[key]["meta"]["licenseNote"],
			"EntryCount" -> raw[key]["meta"]["count"],
			"Retrieved" -> DateObject[raw[key]["meta"]["retrieved"]],
			"Method" -> raw[key]["meta"]["method"]
		|>
	],
	sourceKeys
];

sourcesMeta = Association @ Map[
	Function[key,
		key -> <|
			"Source" -> key,
			"SourceLabel" -> raw[key]["meta"]["sourceLabel"],
			"URL" -> raw[key]["meta"]["url"],
			"License" -> raw[key]["meta"]["license"],
			"LicenseNote" -> raw[key]["meta"]["licenseNote"],
			"Retrieved" -> DateObject[raw[key]["meta"]["retrieved"]],
			"Count" -> raw[key]["meta"]["count"],
			"Method" -> raw[key]["meta"]["method"]
		|>
	],
	sourceKeys
];

(* ---- final license-gate assertion on the built entities ---- *)
badDesc = Select[Join[$algs, $probs],
	KeyExistsQ[#, "Description"] && ! MemberQ[$descriptionSources, Lookup[#, "DescriptionSource"]] &];
If[Length[badDesc] > 0, fail["description with disallowed DescriptionSource: ", Keys[badDesc]]];

(* ================= assemble, export, validate ================= *)

propMeta[props_List] := Association[Map[# -> <|"Label" -> #|> &, props]];

store = EntityStore[{
	"AlgorithmProblem" -> <|
		"Label" -> "algorithm problem",
		"LabelPlural" -> "algorithm problems",
		"Entities" -> KeySort[$probs],
		"Properties" -> propMeta[{
			"Label", "Taxonomy", "GAMSClass", "Sources", "Description", "DescriptionSource",
			"Curation", "RegistryID", "MachineModel", "CostMeasure", "Parameters",
			"InputEncoding", "Completeness", "Status"
		}]
	|>,
	"NamedAlgorithm" -> <|
		"Label" -> "named algorithm",
		"LabelPlural" -> "named algorithms",
		"Entities" -> KeySort[$algs],
		"Properties" -> propMeta[{
			"Label", "Problem", "Taxonomy", "Year", "Authors", "ComplexityClaims",
			"QuantumSpeedup", "WikidataID", "Description", "DescriptionSource", "Sources",
			"ImplementationCount", "Curation", "RegistryID"
		}]
	|>,
	"AlgorithmImplementation" -> <|
		"Label" -> "algorithm implementation",
		"LabelPlural" -> "algorithm implementations",
		"Entities" -> KeySort[$impls],
		"Properties" -> propMeta[{
			"Label", "Algorithm", "Language", "URL", "Repository", "License", "Source"
		}]
	|>,
	"AlgorithmSource" -> <|
		"Label" -> "algorithm source",
		"LabelPlural" -> "algorithm sources",
		"Entities" -> KeySort[$sources],
		"Properties" -> propMeta[{
			"Label", "URL", "License", "LicenseNote", "EntryCount", "Retrieved", "Method"
		}]
	|>
}];

(* deterministic: the payload is stamped with the harvest's own latest
   retrieval date, not the build machine's clock *)
generatedDate = Max @ Map[DateObject[raw[#]["meta"]["retrieved"]] &, sourceKeys];

payload = <|
	"SchemaVersion" -> 1,
	"Generated" -> generatedDate,
	"Sources" -> sourcesMeta,
	"EntityStore" -> store
|>;

Export[outFile, payload, "WXF"];
Print["WXFBYTES\t", FileByteCount[outFile]];

(* ---- read-back validation ---- *)
back = Import[outFile, "WXF"];
If[! AssociationQ[back] || back["SchemaVersion"] =!= 1, fail["read-back is not the payload"]];
EntityRegister[back["EntityStore"]];
Scan[
	Print["COUNT\t", #, "\t", EntityValue[#, "EntityCount"]] &,
	{"AlgorithmProblem", "NamedAlgorithm", "AlgorithmImplementation", "AlgorithmSource"}
];
qs = Entity["NamedAlgorithm", "quicksort"];
Print["QUICKSORT LABEL\t", qs["Label"]];
Print["QUICKSORT SOURCES\t", Keys[qs["Sources"]]];
Print["QUICKSORT IMPLS\t", qs["ImplementationCount"]];
Print["QUICKSORT QID\t", qs["WikidataID"]];
qids = DeleteMissing[EntityValue["NamedAlgorithm", "WikidataID"]];
Print["QIDS\t", Length[qids]];
If[! VectorQ[qids, StringMatchQ[#, "Q" ~~ DigitCharacter ..] &], fail["malformed WikidataID"]];
descSources = Union[DeleteMissing[EntityValue["NamedAlgorithm", "DescriptionSource"]]];
Print["DESC SOURCES\t", descSources];
If[! SubsetQ[$descriptionSources, descSources], fail["disallowed description source"]];
licenses = EntityValue["AlgorithmSource", "License"];
If[! VectorQ[licenses, StringQ], fail["an AlgorithmSource lacks License"]];
curated = Select[Join[$probs, $algs], Lookup[#, "Curation"] === "Curated" &];
Print["CURATED\t", Keys[curated]];
Print["BUILD OK"];
Exit[0]
