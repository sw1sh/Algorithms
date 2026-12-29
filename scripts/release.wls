#!/usr/bin/env wolframscript
(* Release Wolfram/Algorithms with PacletPage, in one kernel: build the documentation (as
   build_docs.wls does), build the paclet archive and check that it loads alone in a fresh kernel,
   deploy the paclet resource, publish the documentation site around it with its feedback form, and
   check the site as an anonymous reader sees it:

       https://www.wolframcloud.com/obj/wolframinstitute/Algorithms

       wolframscript -f scripts/release.wls --dry-run      build and check; deploy nothing
       wolframscript -f scripts/release.wls                build, deploy and publish
       wolframscript -f scripts/release.wls --republish    replace the deployed release of this version

   Publishing needs a kernel connected to the $siteOwner account of pacletpage.wl; the script never
   connects by itself and stops before building anything when the account is another one. *)

Get[FileNameJoin[{DirectoryName[$InputFileName], "pacletpage.wl"}]]

dryRun = MemberQ[$ScriptCommandLine, "--dry-run"]

If[pagesRequested[] =!= {}, Print["FATAL: a release builds every page; build_docs.wls takes page names"]; Exit[1]]

Print["PacletPage ", loadPacletPage[], If[dryRun, ", dry run", ", publishing as " <> ToString[$UserURLBase]]]

If[! dryRun && ! (TrueQ[$CloudConnected] && $UserURLBase === $siteOwner),
	Print["FATAL: publishing needs a kernel connected as ", $siteOwner, "; this one is connected as ", $UserURLBase, ". Nothing was built or published."];
	Exit[1]
]

buildDocumentation[]

result = WolframInstitute`PacletPage`PublishPacletPage[$pacletDirectory, $siteName,
	"Build" -> False,
	"DryRun" -> dryRun,
	"Monitor" -> True,
	"ResourceOptions" -> If[MemberQ[$ScriptCommandLine, "--republish"], Append[$resourceOptions, "Republish" -> True], $resourceOptions],
	"SiteOptions" -> $siteOptions
]

If[! AssociationQ[result],
	Print["FATAL: PublishPacletPage failed", If[MatchQ[result, _Failure], ": " <> ToString[result["Message"]], ""]];
	Exit[1]
]

With[{resource = result["Resource"]},
	Print["archive: ", resource["Archive"], " (", resource["ArchiveSize"], "), loads alone: ", TrueQ[resource["Load", "OK"]]];
	Print["resource: ", resource["Resource"], If[dryRun, " (dry run: not deployed)", ""]];
	If[! TrueQ[resource["Load", "OK"]], Exit[1]]
]

If[AssociationQ[result["Site"]], Print["site: ", result["Site", "Site"]]]

If[AssociationQ[result["Check"]],
	Print["check: ", If[TrueQ[result["Check", "OK"]], "OK", "FAILED " <> ToString[Lookup[result["Check"], "Failed", {}], InputForm]]];
	If[! TrueQ[result["Check", "OK"]], Exit[1]]
]

Print["done"]
