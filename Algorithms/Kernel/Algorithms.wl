(* ::Package:: *)

(* ::Section:: *)
(*Evaluations before loading*)


(* Nothing yet *)


(* ::Section:: *)
(*PackageInitialize*)


PackageInitialize["Wolfram`Algorithms`",
   <|
		"HiddenImports" -> {"GeneralUtilities`"},
		"LoadLastFiles" -> {"FinalEvaluations.wl"},
		"LoadFirstFiles" -> {"InitialEvaluations.wl"},
		"IgnoreFiles" -> {}
	|>
]


(* ::Section:: *)
(*Evaluations After loading*)


(* Register the PackageScope subcontext in $Packages so the cross-file-shared
   (PackageScoped) symbols can be imported by short name with
   Needs["Wolfram`Algorithms`PackageScope`"]. BeginPackage/EndPackage leaves the context on
   $ContextPath, so drop it back off: the import stays opt-in and a plain load
   does not expose scoped names. *)
BeginPackage["Wolfram`Algorithms`PackageScope`"]
EndPackage[]
$ContextPath = DeleteCases[$ContextPath, "Wolfram`Algorithms`PackageScope`"];
