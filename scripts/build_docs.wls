#!/usr/bin/env wolframscript
(* Build the Wolfram/Algorithms documentation notebooks from the literate
   markdown under docs/. The markdown is the source of truth; the .nb are
   generated (and gitignored).

       wolframscript -f scripts/build_docs.wls            (build everything)
       wolframscript -f scripts/build_docs.wls PageName…  (rebuild by base name)

   Mapping (the PrimeIntellect convention):
       docs/guides/X.md    -> Algorithms/Documentation/English/Guides/X.nb
       docs/symbols/X.md   -> Algorithms/Documentation/English/ReferencePages/Symbols/X.nb
       docs/Tutorials/X.md -> Algorithms/Documentation/English/Tutorials/X.nb
       docs/ResourceDefinition.md -> Algorithms/ResourceDefinition.nb
       docs/DataResourceDefinition.md -> Algorithms/DataResourceDefinition.nb

   NO DocumentationBuild stage: the repository wants AUTHORING notebooks in
   place (a page already built in place does not survive PacletBuild — the
   Wolfram/QuantumFramework lesson). *)

(* Pin the front end appearance to Light: a headless session resolves the
   Automatic appearance to Dark, which would invert rasterized outputs. *)
Quiet @ UsingFrontEnd[CurrentValue[$FrontEnd, LightDark] = "Light"];

repoRoot = DirectoryName[$InputFileName, 2];
pacletDir = FileNameJoin[{repoRoot, "Algorithms"}];
docsDir = FileNameJoin[{repoRoot, "docs"}];

$mtnSource = FileNameJoin[{$HomeDirectory, "src", "wolfram", "AISkills", "MarkdownToNotebook.wl"}];

PacletDirectoryLoad[pacletDir];
Needs["Wolfram`Algorithms`"];

mtn = If[FileExistsQ[$mtnSource],
	Get[$mtnSource];
	MarkdownToNotebook,
	(* deployed-resource fallback; needs a cloud connection *)
	Quiet @ Check[If[! TrueQ[$CloudConnected], CloudConnect[]], Null];
	ResourceFunction["https://www.wolframcloud.com/obj/nikm/DeployedResources/Function/MarkdownToNotebook"]
];

tasks = Join[
	Map[
		{#, FileNameJoin[{pacletDir, "Documentation", "English", "Guides", FileBaseName[#] <> ".nb"}]} &,
		FileNames["*.md", FileNameJoin[{docsDir, "guides"}]]
	],
	Map[
		{#, FileNameJoin[{pacletDir, "Documentation", "English", "ReferencePages", "Symbols", FileBaseName[#] <> ".nb"}]} &,
		FileNames["*.md", FileNameJoin[{docsDir, "symbols"}]]
	],
	Map[
		{#, FileNameJoin[{pacletDir, "Documentation", "English", "Tutorials", FileBaseName[#] <> ".nb"}]} &,
		FileNames["*.md", FileNameJoin[{docsDir, "Tutorials"}]]
	],
	If[FileExistsQ[FileNameJoin[{docsDir, "ResourceDefinition.md"}]],
		{{FileNameJoin[{docsDir, "ResourceDefinition.md"}], FileNameJoin[{pacletDir, "ResourceDefinition.nb"}]}},
		{}
	],
	If[FileExistsQ[FileNameJoin[{docsDir, "DataResourceDefinition.md"}]],
		{{FileNameJoin[{docsDir, "DataResourceDefinition.md"}], FileNameJoin[{pacletDir, "DataResourceDefinition.nb"}]}},
		{}
	]
];

If[Length[$ScriptCommandLine] > 1,
	With[{wanted = Rest[$ScriptCommandLine]},
		tasks = Select[tasks, MemberQ[wanted, FileBaseName[First[#]]] &]
	]
];

Print["building ", Length[tasks], " documentation page(s)"];

$failures = 0;

Scan[
	Function[{task},
		Module[{src = task[[1]], out = task[[2]], result},
			If[! DirectoryQ[DirectoryName[out]], CreateDirectory[DirectoryName[out], CreateIntermediateDirectories -> True]];
			result = mtn[src, out];
			If[FileExistsQ[out] && result =!= $Failed,
				(* Gate: a General:: message cell baked into a built page is always
				   an accident (intentional expected-message examples use specific
				   tags); a page once shipped with General::zfname cells frozen in. *)
				If[StringContainsQ[Import[out, "Text"], "General::"],
					$failures++;
					Print["  FAILED\t", FileNameTake[src], "\tbuilt notebook contains General:: message cells"],
					Print["  ", FileNameTake[src], " -> ", FileNameDrop[out, FileNameDepth[pacletDir]]]
				],
				$failures++;
				Print["  FAILED\t", FileNameTake[src]]
			]
		]
	],
	tasks
];

Print["done, ", $failures, " failure(s)"];
Exit[If[$failures === 0, 0, 1]]
