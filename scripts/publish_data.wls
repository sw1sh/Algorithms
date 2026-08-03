#!/usr/bin/env wolframscript
(* ::Package:: *)

(* Publish the "Aggregated Algorithm Databases" Data resource publicly to the
   Wolfram Cloud.

   The scripted equivalent of the "Deploy -> Publicly in the cloud" button in
   Algorithms/DataResourceDefinition.nb: open the built definition notebook and
   run, headlessly, what DefinitionNotebookClient`DeployResource[nb, "CloudPublic"]
   does for a Data resource (scrape the resource, then CloudDeploy with
   Permissions -> "Public"). Adapted from scripts/publish.wls, which learned the
   hard parts (headless dialog suppression, in-place NotebookOpen, CellID
   stamping, the recursive SetPermissions walk).

   The paclet must be on the paclet path before scraping: the notebook's content
   cells rebuild the elements from AlgorithmEntityStore[], so the scrape
   evaluates Wolfram`Algorithms` code.

   Prerequisites: a built definition notebook (scripts/build_docs.wls
   DataResourceDefinition) and a cloud login. The first log line names the
   connected account - kill the run if it is the wrong one (a cached personal
   login silently hijacks a deploy otherwise).

   Usage: wolframscript -f scripts/publish_data.wls *)

repoRoot = DirectoryName[$InputFileName, 2]

defNb = FileNameJoin[{repoRoot, "Algorithms", "DataResourceDefinition.nb"}]

If[ ! FileExistsQ[defNb],
    Print["DataResourceDefinition.nb not found - run scripts/build_docs.wls DataResourceDefinition first."];
    Exit[1]
]

(* Register the paclet so the content cells can load Wolfram`Algorithms` and
   rebuild the elements from the shipped PriorArt data asset. *)
PacletDirectoryLoad[FileNameJoin[{repoRoot, "Algorithms"}]]

If[ ! $CloudConnected,
    With[{user = Environment["WOLFRAM_CLOUD_USER"], pass = Environment["WOLFRAM_CLOUD_PASSWORD"]},
        If[ StringQ[user] && StringQ[pass], CloudConnect[user, pass], CloudConnect[]]
    ]
]

If[ ! $CloudConnected,
    Print["Wolfram Cloud connection failed - set WOLFRAM_CLOUD_USER and WOLFRAM_CLOUD_PASSWORD for non-interactive use."];
    Exit[1]
]

Print["publish_data: connected as ", $WolframID]

Needs["DefinitionNotebookClient`"]
(* The scraper calls PacletTools`PacletExtensionFiles fully qualified but
   nothing on its load path actually loads PacletTools` (verified on 15.0):
   without this Needs the call sits unevaluated and the scrape dies with
   Values::invrl. Kept here for parity with scripts/publish.wls. *)
Needs["PacletTools`"]
Needs["Wolfram`Algorithms`"]

(* All objects beneath a cloud directory. CloudObjects is non-recursive, so
   recurse ourselves - a deployed resource may nest objects in subdirectories. *)
cloudDescendants[dir_] := With[{kids = CloudObjects[dir]},
    Join[kids, Flatten[cloudDescendants /@ Select[kids, DirectoryQ]]]
]

result = UsingFrontEnd @ TimeConstrained[
    Enclose @ Module[{nbo},
        nbo = ConfirmMatch[
            NotebookOpen[defNb, Visible -> False],
            _NotebookObject,
            "Opening the definition notebook failed."
        ];
        (* Stamp CellIDs and save: the headless MarkdownToNotebook build does
           not assign them, and the scraper needs them to locate cells; the
           scrape returns a bare Failure without this (found the hard way). *)
        CurrentValue[nbo, CreateCellID] = True;
        SelectionMove[nbo, All, Notebook];
        FrontEndTokenExecute[nbo, "Save"];
        (* Warm up paclet resolution before scraping: the content cells call
           AlgorithmEntityStore[], which resolves the PriorArt asset through
           PacletObject. *)
        PacletObject["Wolfram/Algorithms"];
        WithCleanup[
            Module[{res, co},
                res = ConfirmMatch[
                    DefinitionNotebookClient`ScrapeResource[
                        "Data", nbo,
                        Interactive -> False,
                        "FailureCondition" -> "Error"
                    ],
                    _ResourceObject,
                    "Scraping the resource from the definition notebook failed."
                ];
                Print["publish_data: scraped resource ", res["Name"]];
                co = CloudObject["DeployedResources/Data/" <> URLEncode[res["Name"]]];
                With[{obj = CloudDeploy[res, co, Permissions -> "Public"]},
                    ResourceRegister[res, "Cloud", "StoreContent" -> False];
                    (* Permissions -> "Public" only reaches the top directory and
                       its immediate files; nested objects stay Owner-only and
                       anonymous visitors get a 302 sign-in redirect. Walk the
                       tree and open every object. *)
                    With[{all = Join[{obj}, cloudDescendants[obj]]},
                        Print["publish_data: opening permissions on ", Length[all], " cloud objects"];
                        SetPermissions[#, "Public"] & /@ all
                    ];
                    obj
                ]
            ],
            NotebookClose[nbo]
        ]
    ],
    900,
    $TimedOut
]

url = FirstCase[{result}, c_CloudObject :> First[c], Missing[], Infinity]
If[ MissingQ[url],
    url = FirstCase[{result}, s_String /; StringContainsQ[s, "wolframcloud.com"], Missing[], Infinity]
]

If[ MissingQ[url],
    If[ FailureQ[result],
        Print["Deploy failed: ", result["Message"]],
        Print["Deploy did not return a URL. Result: ", result]
    ];
    Exit[1]
]

Print["published: ", StringReplace[url, "%2F" -> "/"]]
Exit[0]
