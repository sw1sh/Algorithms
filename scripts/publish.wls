#!/usr/bin/env wolframscript
(* ::Package:: *)

(* Publish the Wolfram/Algorithms paclet publicly to the Wolfram Cloud.

   The scripted equivalent of the "Deploy -> Publicly in the cloud" button in
   Algorithms/ResourceDefinition.nb: open the built definition notebook and run,
   headlessly, what DefinitionNotebookClient`DeployResource[nb, "CloudPublic"]
   does (scrape the resource, then CloudDeploy with Permissions -> "Public").
   The resource bundles the documentation; the cloud resolves paclet: cross-links
   to the resource's own doc pages. Adapted from the PrimeIntellect publish
   script, which learned the hard parts (headless dialog suppression, in-place
   NotebookOpen, paclet warm-up, the recursive SetPermissions walk).

   Prerequisites: built notebooks (scripts/build_docs.wls) and a cloud login.
   The first log line names the connected account - kill the run if it is the
   wrong one (a cached personal login silently hijacks a deploy otherwise).

   Usage: wolframscript -f scripts/publish.wls *)

repoRoot = DirectoryName[$InputFileName, 2]

defNb = FileNameJoin[{repoRoot, "Algorithms", "ResourceDefinition.nb"}]

If[ ! FileExistsQ[defNb],
    Print["ResourceDefinition.nb not found - run scripts/build_docs.wls first."];
    Exit[1]
]

(* Stage a copy of the paclet and rewrite paclet: documentation links to
   absolute deployed URLs. The cloud notebook viewer resolves paclet: ButtonData
   through its generic documentation router
   (reference.wolframcloud.com/cloudplatform/...), which does not know
   deployed-resource docs, so every in-body SeeAlso/inline chip 404s there.
   The repo notebooks keep pristine paclet: URIs; only the published bundle
   carries web links. *)

stagedRoot = CreateDirectory[]
stagedPaclet = FileNameJoin[{stagedRoot, "Algorithms"}]
CopyDirectory[FileNameJoin[{repoRoot, "Algorithms"}], stagedPaclet]

$docBase = First @ CloudObject["DeployedResources/Paclet/Wolfram/Algorithms"] <> "/Documentation/"

rewriteCount = 0
Scan[
    Function[nb, Module[{text = Import[nb, "Text"], rewritten},
        rewritten = StringReplace[text,
            "paclet:Wolfram/Algorithms/" ~~ kind : ("ref" | "guide" | "tutorial") ~~ "/" ~~
                name : (WordCharacter | "$") .. :>
                $docBase <> kind <> "/" <> name <> ".html"
        ];
        If[rewritten =!= text, rewriteCount++; Export[nb, rewritten, "Text"]]
    ]],
    FileNames["*.nb", FileNameJoin[{stagedPaclet, "Documentation"}], Infinity]
]
Print["publish: rewrote paclet links to web URLs in ", rewriteCount, " documentation notebooks"]

(* Register the STAGED paclet so the scrape resolves it and bundles the
   rewritten documentation; scrape from the staged definition notebook, which
   sits beside the staged paclet exactly as the original does. *)
PacletDirectoryLoad[stagedPaclet]
defNb = FileNameJoin[{stagedPaclet, "ResourceDefinition.nb"}]

If[ ! $CloudConnected,
    With[{user = Environment["WOLFRAM_CLOUD_USER"], pass = Environment["WOLFRAM_CLOUD_PASSWORD"]},
        If[ StringQ[user] && StringQ[pass], CloudConnect[user, pass], CloudConnect[]]
    ]
]

If[ ! $CloudConnected,
    Print["Wolfram Cloud connection failed - set WOLFRAM_CLOUD_USER and WOLFRAM_CLOUD_PASSWORD for non-interactive use."];
    Exit[1]
]

Print["publish: connected as ", $WolframID]

Needs["DefinitionNotebookClient`"]
Needs["PacletResource`DefinitionNotebook`"]
(* The scraper calls PacletTools`PacletExtensionFiles fully qualified but
   nothing on its load path actually loads PacletTools` (verified on 15.0):
   without this Needs the call sits unevaluated and the scrape dies with
   Values::invrl on the Documentation extension. *)
Needs["PacletTools`"]

(* All objects beneath a cloud directory. CloudObjects is non-recursive, so
   recurse ourselves - the deployed resource nests doc pages under Documentation/. *)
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
           not assign them, and the scraper needs them to locate cells — the
           scrape returns a bare Failure without this (found the hard way). *)
        CurrentValue[nbo, CreateCellID] = True;
        SelectionMove[nbo, All, Notebook];
        FrontEndTokenExecute[nbo, "Save"];
        (* Warm up paclet resolution before scraping: on a freshly-opened
           notebook the relative lookup misses until PacletObject and
           ScrapePacletDirectory have each run once. *)
        PacletObject["Wolfram/Algorithms"];
        Quiet[PacletResource`DefinitionNotebook`ScrapePacletDirectory[nbo]];
        WithCleanup[
            Module[{res, co},
                res = ConfirmMatch[
                    DefinitionNotebookClient`ScrapeResource[
                        "Paclet", nbo,
                        Interactive -> False,
                        "FailureCondition" -> "Error"
                    ],
                    _ResourceObject,
                    "Scraping the resource from the definition notebook failed."
                ];
                Print["publish: scraped resource ", res["Name"]];
                co = CloudObject["DeployedResources/Paclet/" <> URLEncode[res["Name"]]];
                With[{obj = CloudDeploy[res, co, Permissions -> "Public"]},
                    ResourceRegister[res, "Cloud", "StoreContent" -> False];
                    (* Permissions -> "Public" only reaches the top directory and
                       its immediate files; the bundled documentation stays
                       Owner-only and anonymous visitors get a 302 sign-in
                       redirect. Walk the tree and open every object. *)
                    With[{all = Join[{obj}, cloudDescendants[obj]]},
                        Print["publish: opening permissions on ", Length[all], " cloud objects"];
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
