#!/usr/bin/env wolframscript
(* ::Package:: *)

(* Publish the "Aggregated Algorithm Databases" Data resource publicly to the
   Wolfram Cloud: build its definition notebook from
   docs/DataResourceDefinition.md, scrape the resource from it, and deploy it.
   PacletPage builds and publishes the paclet (scripts/release.wls); it does not
   handle Data resources, so this one has its own script.

       wolframscript -f scripts/publish_data.wls --build-only    build the definition notebook
       wolframscript -f scripts/publish_data.wls                 build it and publish

   Publishing needs a kernel connected to the $siteOwner account of
   pacletpage.wl; the script never connects by itself. *)

Get[FileNameJoin[{DirectoryName[$InputFileName], "pacletpage.wl"}]]

defNb = FileNameJoin[{$pacletDirectory, "DataResourceDefinition.nb"}]

buildOnly = MemberQ[$ScriptCommandLine, "--build-only"]

If[ ! buildOnly && ! (TrueQ[$CloudConnected] && $UserURLBase === $siteOwner),
    Print["FATAL: publishing needs a kernel connected as ", $siteOwner, "; this one is connected as ", $UserURLBase, ". Nothing was built or published."];
    Exit[1]
]

(* The content cells rebuild the elements from AlgorithmEntityStore[], so both the
   build and the scrape evaluate Wolfram`Algorithms` code. *)
loadPaclet[]

If[ FileExistsQ[defNb], DeleteFile[defNb]]
ResourceFunction[$converter][FileNameJoin[{$docsDirectory, "DataResourceDefinition.md"}], defNb]

If[ ! FileExistsQ[defNb] || messagePages[{defNb}] =!= {},
    Print["FATAL: the definition notebook did not build, or an example in it gave a General:: message"];
    Exit[1]
]

Print["built: ", defNb]

If[ buildOnly, Exit[0]]

Needs["DefinitionNotebookClient`"]
(* The scraper calls PacletTools`PacletExtensionFiles fully qualified but
   nothing on its load path actually loads PacletTools` (verified on 15.0):
   without this Needs the call sits unevaluated and the scrape dies with
   Values::invrl. *)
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
