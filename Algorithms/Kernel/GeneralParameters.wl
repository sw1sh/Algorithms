(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[$WolframAlgorithmsComponents]
PackageExported[$AlgorithmsDataDirectory]


(* ::Section:: *)
(*PackageScoped*)


(* none at the moment *)


(* ::Section:: *)
(*UsageMessages*)


$WolframAlgorithmsComponents::usage = "$WolframAlgorithmsComponents gives the component areas of the Wolfram/Algorithms paclet, shared by the Kernel, Tests and documentation trees."
$AlgorithmsDataDirectory::usage = "$AlgorithmsDataDirectory gives the directory holding the local Wolfram/Algorithms stores (measurements, calibrations, ceilings and claims)."


(* ::Section:: *)
(*Function Definitions*)


(* Derived from the Kernel/ subdirectories and pinned against the tests and
   guides trees by Tests/GeneralParameters.wlt — do not hand-maintain a
   component list anywhere (a literal list goes stale
   unnoticed because nothing evaluates it against the tree). *)
$WolframAlgorithmsComponents := $WolframAlgorithmsComponents =
	With[{kernel = FileNameJoin[{PacletObject["Wolfram/Algorithms"]["Location"], "Kernel"}]},
		Sort[FileNameTake /@ Select[FileNames["*", kernel], DirectoryQ]]
	]

$AlgorithmsDataDirectory := $AlgorithmsDataDirectory =
	With[{dir = FileNameJoin[{$UserBaseDirectory, "ApplicationData", "Algorithms"}]},
		If[! DirectoryQ[dir], CreateDirectory[dir, CreateIntermediateDirectories -> True]];
		dir
	]
