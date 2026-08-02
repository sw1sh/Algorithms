#!/usr/bin/env wolframscript
(* Run the Wolfram/Algorithms test suites.

       wolframscript -f scripts/run_tests.wls [substring]

   Optionally filtering test files by a substring of their path. Emits
   machine-readable tab-separated tag lines (TEST / FILE / TOTAL / STATUS)
   alongside human output; exits 0 only on a fully green run. *)

$ProgressReporting = False;

repoRoot = DirectoryName[$InputFileName, 2];
pacletDir = FileNameJoin[{repoRoot, "Algorithms"}];

PacletDirectoryLoad[pacletDir];
Needs["Wolfram`Algorithms`"];

(* verify the repo copy won over any installed paclet *)
loaded = PacletObject["Wolfram/Algorithms"]["Location"];
If[! StringStartsQ[ExpandFileName[loaded], ExpandFileName[repoRoot]],
	Print["STATUS\tRED"];
	Print["  loaded paclet shadows the repo copy: ", loaded];
	Exit[1]
];

testFiles = Sort @ FileNames["*.wlt", FileNameJoin[{pacletDir, "Tests"}], Infinity];
If[Length[$ScriptCommandLine] > 1,
	With[{wanted = $ScriptCommandLine[[2]]},
		testFiles = Select[testFiles, StringContainsQ[#, wanted] &]
	]
];

Print["running ", Length[testFiles], " test file(s)"];

$failures = 0;
$total = 0;

Scan[
	Function[file,
		Module[{report, results},
			Print["FILE\t", FileNameTake[file, -2]];
			report = TestReport[file];
			results = Values @ report["TestResults"];
			Scan[
				Function[result,
					$total++;
					If[result["Outcome"] =!= "Success", $failures++];
					Print["TEST\t", result["TestID"], "\t", result["Outcome"]]
				],
				results
			]
		]
	],
	testFiles
];

Print["TOTAL\t", $total, "\t", $failures, " failed"];
Print["STATUS\t", If[$failures === 0, "GREEN", "RED"]];
Exit[If[$failures === 0, 0, 1]]
