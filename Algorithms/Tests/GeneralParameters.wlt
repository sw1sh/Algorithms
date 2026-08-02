BeginTestSection["GeneralParameters"]

(* The taxonomy pin: the component list is derived from Kernel/ subdirectories
   and must match the Tests tree (and the docs Guides tree once it exists).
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

EndTestSection[]
