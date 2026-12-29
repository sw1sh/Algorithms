BeginTestSection["GeneralParameters"]

(* The taxonomy pin: the component list is derived from Kernel/ subdirectories
   and must match the Tests tree and the sections of the guide.
   A literal list goes stale unnoticed because nothing
   evaluates it against the tree. *)

VerificationTest[
	VectorQ[$WolframAlgorithmsComponents, StringQ] && Length[$WolframAlgorithmsComponents] > 0,
	True,
	TestID -> "Components-Is-A-Nonempty-String-List"
]

VerificationTest[
	$WolframAlgorithmsComponents,
	Sort[FileNameTake /@ Select[
		FileNames["*", FileNameJoin[{PacletObject["Wolfram/Algorithms"]["Location"], "Kernel"}]],
		DirectoryQ
	]],
	TestID -> "Components-Match-The-Kernel-Directories"
]

VerificationTest[
	With[{tests = FileNameJoin[{PacletObject["Wolfram/Algorithms"]["Location"], "Tests"}]},
		SubsetQ[
			$WolframAlgorithmsComponents,
			Sort[FileNameTake /@ Select[FileNames["*", tests], DirectoryQ]]
		]
	],
	True,
	TestID -> "Test-Directories-Are-Components"
]

VerificationTest[
	DirectoryQ[$AlgorithmsDataDirectory],
	True,
	TestID -> "Data-Directory-Exists"
]

VerificationTest[
	Sort @ Lookup[
		Association @ Rest @ FirstCase[
			PacletObject["Wolfram/Algorithms"]["Extensions"],
			{"Kernel", ___}
		],
		"Symbols"
	],
	Sort @ Map["Wolfram`Algorithms`" <> # &, Names["Wolfram`Algorithms`*"]],
	TestID -> "PacletInfo-Lists-Every-Exported-Symbol"
]

(* The documentation sources are in the repository and not in an installed
   paclet, where these two have nothing to check. *)
With[{docs = FileNameJoin[{ParentDirectory[PacletObject["Wolfram/Algorithms"]["Location"]], "docs"}]},
	If[FileExistsQ[FileNameJoin[{docs, "guides", "WolframAlgorithms.md"}]],
		With[{guide = ReadString[FileNameJoin[{docs, "guides", "WolframAlgorithms.md"}]]},
			VerificationTest[
				Complement[
					$WolframAlgorithmsComponents,
					StringDelete[StringCases[guide, "\n### " ~~ title : Except["\n"] .. :> title], " "]
				],
				{},
				TestID -> "Guide-Has-A-Section-For-Each-Component"
			];
			VerificationTest[
				Select[
					Names["Wolfram`Algorithms`*"],
					StringFreeQ[guide, "- `" <> # <> "`"] || ! FileExistsQ[FileNameJoin[{docs, "symbols", # <> ".md"}]] &
				],
				{},
				TestID -> "Every-Exported-Symbol-Has-A-Page-And-A-Guide-Entry"
			]
		]
	]
]

EndTestSection[]
