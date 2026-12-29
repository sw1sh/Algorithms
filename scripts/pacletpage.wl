(* ::Package:: *)

(* pacletpage.wl - what build_docs.wls and release.wls share: loading PacletPage
   (WolframInstitute/PacletPage), loading the paclet, and the options Algorithms is built and
   published with, kept in one place so the two scripts cannot drift apart. *)

$repoDirectory = ParentDirectory[DirectoryName[$InputFileName]]

$pacletDirectory = FileNameJoin[{$repoDirectory, "Algorithms"}]

(* docs/ holds the pages and ResourceDefinition.md. The design briefs beside them have no page
   template in their front matter, and DataResourceDefinition.md defines another resource
   (scripts/publish_data.wls), so PacletPage leaves them out. *)
$docsDirectory = FileNameJoin[{$repoDirectory, "docs"}]

(* The cloud user whose account holds the paclet resource and its documentation site *)
$siteOwner = "wolframinstitute"

$siteName = "Algorithms"

$minimumPacletPage = "0.4.6"

$pacletPageResource = "https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Paclet/WolframInstitute/PacletPage"

versionKey[version_String] := PadRight[FromDigits /@ StringCases[version, DigitCharacter ..], 3]

newEnoughQ[paclet_PacletObject] := Order[versionKey[paclet["Version"]], versionKey[$minimumPacletPage]] <= 0
newEnoughQ[_] := False

(* The newest PacletPage this machine has, with a checkout named by PACLETPAGE_DIR added to the
   candidates. Nothing is installed: a missing or older one stops the script with the line that
   installs the current release. *)
loadPacletPage[] := Module[{directory = Environment["PACLETPAGE_DIR"], paclet},
	If[StringQ[directory],
		If[! DirectoryQ[directory], Print["FATAL: PACLETPAGE_DIR is not a directory: ", directory]; Exit[1]];
		PacletDirectoryLoad[directory]
	];
	paclet = First[PacletFind["WolframInstitute/PacletPage"], None];
	If[! newEnoughQ[paclet],
		Print["FATAL: PacletPage ", $minimumPacletPage, " or later is needed; this machine has ", If[paclet === None, "none", paclet["Version"]], ". Install it with"];
		Print["    PacletInstall[ResourceObject[\"", $pacletPageResource, "\"]]"];
		Print["or set PACLETPAGE_DIR to a PacletPage checkout."];
		Exit[1]
	];
	Needs["WolframInstitute`PacletPage`"];
	paclet["Version"]
]

(* The paclet from this checkout, with its stores moved into build/. Examples append benchmark,
   calibration, ceiling and claim records, and a ceiling measured while a build loads the machine
   must not become the newest record of the user's own store. The last two directory names are the
   ones a user has, for the page that shows them. *)
$documentationStore = FileNameJoin[{$repoDirectory, "build", "ApplicationData", "Algorithms"}]

loadPaclet[] := With[{paclet = $pacletDirectory, store = $documentationStore},
	If[! DirectoryQ[store], CreateDirectory[store, CreateIntermediateDirectories -> True]];
	(* the kernels PacletPage starts for a parallel build load the same paclet and use the same store;
	   $InitCode is protected until Parallel` is loaded *)
	Needs["Parallel`"];
	With[{load = Hold[
		PacletDirectoryLoad[paclet];
		Needs["Wolfram`Algorithms`"];
		Wolfram`Algorithms`$AlgorithmsDataDirectory = store
	]},
		ReleaseHold[load];
		(* a script run as a named cloud account already connects its parallel kernels here *)
		Parallel`Developer`$InitCode = Replace[Parallel`Developer`$InitCode, {
			Hold[code__] :> Join[Hold[code], load],
			_ -> load
		}]
	];
	With[{loaded = PacletObject["Wolfram/Algorithms"]["Location"]},
		If[ExpandFileName[loaded] =!= ExpandFileName[paclet],
			Print["FATAL: Wolfram/Algorithms was loaded from ", loaded, " and not from ", paclet];
			Exit[1]
		]
	]
]

(* The published converter, not a MarkdownToNotebook checkout: a checkout is read into Global`,
   where its helpers can shadow the names a page's examples use. *)
$converter = "https://www.wolframcloud.com/obj/wolframinstitute/DeployedResources/Function/MarkdownToNotebook"

(* What follows the script's own name on the command line. A wrapper that connects a cloud account
   first and then reads the script puts its own name and arguments before that name. *)
scriptArguments[commandLine_List] := Drop[commandLine, Last[Flatten[Position[commandLine, _String ? (StringEndsQ[".wls"]), {1}, Heads -> False]]]]

(* Page names given on the command line build those pages alone *)
pagesRequested[] := Select[scriptArguments[$ScriptCommandLine], ! StringStartsQ[#, "-"] &]

(* the pages PacletPage converts: the markdown whose front matter names a page template *)
documentationPages[] := Select[
	Flatten[Map[FileNames["*.md", FileNameJoin[{$docsDirectory, #}]] &, {"guides", "symbols", "Tutorials"}]],
	StringStartsQ[ReadString[#], "---"] &
]

pageFiles[{}] := All
pageFiles[names_List] := With[{files = FileNames["*.md", $docsDirectory, Infinity]},
	With[{unknown = Complement[names, FileBaseName /@ files]},
		If[unknown =!= {},
			Print["FATAL: no page named ", StringRiffle[unknown, ", "], " under ", $docsDirectory];
			Exit[1]
		]
	];
	Select[files, MemberQ[names, FileBaseName[#]] &]
]

buildOptions[names_List] := {
	"Source" -> $docsDirectory,
	"Converter" -> $converter,
	"Files" -> pageFiles[names],
	If[names === {} || MemberQ[names, "ResourceDefinition"], Nothing, "Definition" -> None],
	"Prune" -> names === {},
	"CacheVersion" -> False,
	"Monitor" -> True
}

$cacheDirectory = FileNameJoin[{$pacletDirectory, "build", "cache"}]

(* The pages whose examples time something. They are converted one at a time, after the others, so
   that no page's benchmarks run against another page's. *)
timingPageQ[file_String] := StringContainsQ[
	StringRiffle[StringCases[ReadString[file], "```wl" ~~ Shortest[code___] ~~ "\n```" :> code], "\n"],
	"AlgorithmBenchmark[" | "AlgorithmCalibrate[" | "AlgorithmSelect[" | "ComplexityConsistency[" | "ExternalBenchmark[" | "MachineCeilings["
]

$parallelKernels = Replace[Environment["PACLETPAGE_PARALLEL"], {
	count_String /; StringMatchQ[count, DigitCharacter ..] && FromDigits[count] > 0 :> FromDigits[count],
	_ -> 4
}]

(* A page with a General:: message in it is always an accident: examples that show a message on
   purpose show one of the paclet's own. A page once shipped with General::zfname cells in it. *)
messagePages[notebooks_List] := Select[notebooks, StringContainsQ[Import[#, "Text"], "General::"] &]

(* The paclet's own names in the text of the resource page need the full address of their page: the
   resource system turns a paclet: link there into a reference.wolfram.com address, and no page of
   this paclet is there. The documentation site routes both forms. *)
unresolvedDefinitionLinks[] := With[{definition = FileNameJoin[{$pacletDirectory, "ResourceDefinition.nb"}]},
	If[FileExistsQ[definition],
		Union[Cases[Get[definition], (ButtonData -> link_String) /; StringStartsQ[link, "paclet:Wolfram/Algorithms/"] :> Last[StringSplit[link, "/"]], Infinity]],
		{}
	]
]

(* A build is good when every page converted, no page shows an accidental message, no section reads
   a name that only an earlier section gave a value, and the resource page has no dead link. *)
checkBuild[result_] := Module[{unevaluated, messages, bad = False},
	If[! AssociationQ[result], Print["FATAL: BuildPacletDocumentation gave ", Short[result, 2]]; Exit[1]];
	Print["pages: ", Length[result["Notebooks"]], " (", Length[result["Evaluated"]], " evaluated, ", Length[result["Cached"]], " cached)   definition: ", result["Definition"]];
	If[result["Failed"] =!= {}, bad = True; Print["FAILED: ", result["Failed"]]];
	messages = messagePages[Cases[Flatten[{result["Notebooks"], result["Definition"]}], _String ? FileExistsQ]];
	If[messages =!= {}, bad = True; Print["MESSAGES: General:: in ", StringRiffle[FileBaseName /@ messages, ", "]]];
	unevaluated = Lookup[result, "Unevaluated", <||>];
	If[Length[unevaluated] > 0,
		bad = True;
		KeyValueMap[
			Function[{file, reports}, Print["UNEVALUATED ", FileNameTake[file], ": ", StringRiffle[Function[report, report["Heading"] <> " reads " <> StringRiffle[ToString /@ report["Symbols"], ", "]] /@ reports, "; "]]],
			unevaluated
		]
	];
	If[unresolvedDefinitionLinks[] =!= {},
		bad = True;
		Print["LINKS: the resource page links ", StringRiffle[unresolvedDefinitionLinks[], ", "], " to pages that do not exist; give their full address in docs/ResourceDefinition.md"]
	];
	If[bad, Exit[1]]
]

(* The function is named in full: this file is read before PacletPage is loaded. The first pass of a
   whole build converts the pages that time nothing on parallel kernels, and the second finds them in
   the cache; a page that fails in the first is converted, and reported, again. *)
buildDocumentation[] := With[{names = pagesRequested[]},
	loadPaclet[];
	If[MemberQ[$ScriptCommandLine, "--no-cache"] && DirectoryQ[$cacheDirectory], DeleteDirectory[$cacheDirectory, DeleteContents -> True]];
	If[names === {} && $parallelKernels > 1,
		With[{quiet = Select[documentationPages[], ! timingPageQ[#] &]},
			WolframInstitute`PacletPage`BuildPacletDocumentation[
				$pacletDirectory,
				"Files" -> quiet, "Definition" -> None, "Prune" -> False, "Parallel" -> $parallelKernels,
				Sequence @@ buildOptions[names]
			]
		];
		CloseKernels[]
	];
	checkBuild[WolframInstitute`PacletPage`BuildPacletDocumentation[
		$pacletDirectory,
		"Parallel" -> False,
		Sequence @@ buildOptions[names]
	]]
]

$resourceOptions = {"Monitor" -> True}

(* Feedback sent through the site's form is readable by the site's owner and by signed-in
   wolframinstitute.org and wolfram.com accounts. *)
$siteOptions = {
	"FeedbackOptions" -> {"Domains" -> {"wolframinstitute.org", "wolfram.com"}},
	"VersionLabel" -> True,
	"Footer" -> True
}
