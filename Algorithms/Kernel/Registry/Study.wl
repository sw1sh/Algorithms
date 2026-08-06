(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[AlgorithmStudy]


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[$algorithmStudies]


(* ::Section:: *)
(*UsageMessages*)


AlgorithmStudy::usage = "AlgorithmStudy[] gives the names of the available studies. AlgorithmStudy[name] imports the committed snapshot of that study and gives its measurement rows as a Dataset. AlgorithmStudy[name, \"Machines\"] gives the distinct machine records the study ran on, \"Runs\" the per-run machine state, ceilings and calibration, \"Analysis\" the derived rankings, crossovers, growth exponents and fractions of peak the snapshot was built with, and \"Definition\" the study's registry metadata."


(* ::Section:: *)
(*Function Definitions*)


(* A study is a script plus a committed snapshot, never a live query: the
   script (scripts/studies/<name>.wls) runs on a machine, appends every record
   to that machine's local store and writes a self-contained WXF; the snapshots
   collected from every machine are merged into one paclet asset, and this is
   the read side of that asset.

   The snapshot asset is added to PacletInfo.wl only once the file exists: a
   declared asset with no file behind it breaks the resource scrape. Until
   then, and on any installation that does not carry the asset, every reader
   here gives a typed Failure rather than a message or an error at load. *)

AlgorithmStudy::noasset = "The snapshot asset `2` for study `1` is not present in the installed paclet; run its study script and rebuild the asset."
AlgorithmStudy::corrupt = "The snapshot asset for study `1` at `2` did not deserialize to a study record."

$algorithmStudies = <|
	"MatrixProduct" -> <|
		"Label" -> "Dense matrix multiplication across machines",
		"Problem" -> "WAR-P-000003",
		"Asset" -> "MatrixProductStudy",
		"Script" -> "scripts/studies/matmul.wls",
		"SchemaVersion" -> 1
	|>
|>

AlgorithmStudy[] := Keys[$algorithmStudies]

AlgorithmStudy[study_String] /; KeyExistsQ[$algorithmStudies, study] :=
	With[{snapshot = studySnapshot[study]},
		If[FailureQ[snapshot], snapshot, Dataset @ Lookup[snapshot, "Records", {}]]
	]

AlgorithmStudy[study_String, "Machines"] /; KeyExistsQ[$algorithmStudies, study] :=
	With[{snapshot = studySnapshot[study]},
		If[FailureQ[snapshot], snapshot, Dataset @ studyMachines[snapshot]]
	]

AlgorithmStudy[study_String, "Runs"] /; KeyExistsQ[$algorithmStudies, study] :=
	With[{snapshot = studySnapshot[study]},
		If[FailureQ[snapshot], snapshot, Dataset @ Lookup[snapshot, "Runs", {}]]
	]

(* Derived, never stored as a verdict: everything here is a function of the
   Records in the same snapshot, computed once by scripts/build_study.wls and
   carried with them so a reader of the asset and a reader of the tech note are
   quoting the same arithmetic over the same rows. An association, not a
   Dataset: it is nested and ragged, and a Dataset would flatten the shape a
   caller needs to index by machine and implementation. *)
AlgorithmStudy[study_String, "Analysis"] /; KeyExistsQ[$algorithmStudies, study] :=
	With[{snapshot = studySnapshot[study]},
		If[FailureQ[snapshot], snapshot, Lookup[snapshot, "Analysis", <||>]]
	]

AlgorithmStudy[study_String, "Definition"] /; KeyExistsQ[$algorithmStudies, study] :=
	$algorithmStudies[study]

(* memoized per study value, never at load time *)
studySnapshot[study_String] := Module[{asset, location, data},
	asset = $algorithmStudies[study, "Asset"];
	location = Quiet @ PacletObject["Wolfram/Algorithms"]["AssetLocation", asset];
	If[! StringQ[location] || ! FileExistsQ[location],
		Return @ Failure["StudySnapshotMissing", <|
			"MessageTemplate" -> AlgorithmStudy::noasset,
			"MessageParameters" -> {study, asset},
			"Study" -> study,
			"Asset" -> asset
		|>]
	];
	data = Quiet @ Import[location, "WXF"];
	If[AssociationQ[data] && ListQ[Lookup[data, "Records"]],
		studySnapshot[study] = data,
		Failure["StudySnapshotCorrupt", <|
			"MessageTemplate" -> AlgorithmStudy::corrupt,
			"MessageParameters" -> {study, location},
			"Study" -> study,
			"Location" -> location
		|>]
	]
]

(* A merged snapshot carries the machine records outright. A single-machine
   snapshot written by a study script carries one; either way the reader
   answers with distinct records keyed by MachineID, falling back to the ids
   the rows themselves name. *)
studyMachines[snapshot_Association] := With[{
	machines = Lookup[snapshot, "Machines", {}]
},
	DeleteDuplicatesBy[
		If[machines === {},
			Map[
				<|"MachineID" -> #|> &,
				DeleteDuplicates @ DeleteMissing @ Lookup[Lookup[snapshot, "Records", {}], "Machine", Missing["NotAvailable"]]
			],
			machines
		],
		Lookup["MachineID"]
	]
]
