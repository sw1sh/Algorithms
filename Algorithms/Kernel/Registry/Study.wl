(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[AlgorithmStudy]


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[$algorithmStudies]
PackageScoped[upgradeStudySnapshot]


(* ::Section:: *)
(*UsageMessages*)


AlgorithmStudy::usage = "AlgorithmStudy[] gives the names of the available studies. AlgorithmStudy[name] imports the committed snapshot of that study and gives its measurement rows as a Dataset. AlgorithmStudy[name, \"Machines\"] gives the distinct machine records the study ran on, \"Runs\" the per-run machine state, ceilings and calibration, \"Analysis\" the derived rankings, crossovers, growth exponents and fractions of peak the snapshot was built with, and \"Definition\" the study's registry metadata. Rows are given in the current schema form whatever form the snapshot was written in; nothing on disk is rewritten."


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

(* Schema version 2 is the units form of docs/dev/units.md: quantities carry the
   units the v1 field names carried. A snapshot written in v1 is upgraded on the
   way out of the asset and never rewritten, so the version a study declares is
   the version its reader gives, not the version any particular file on disk was
   written in. *)
$studySchemaVersion = 2

$algorithmStudies = <|
	"MatrixProduct" -> <|
		"Label" -> "Dense matrix multiplication across machines",
		"Problem" -> "WAR-P-000003",
		"Asset" -> "MatrixProductStudy",
		"Script" -> "scripts/studies/matmul.wls",
		"SchemaVersion" -> $studySchemaVersion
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
		studySnapshot[study] = upgradeStudySnapshot[data],
		Failure["StudySnapshotCorrupt", <|
			"MessageTemplate" -> AlgorithmStudy::corrupt,
			"MessageParameters" -> {study, location},
			"Study" -> study,
			"Location" -> location
		|>]
	]
]

(* ---- the read-time upgrade -------------------------------------------------

   Snapshots are committed assets, so a snapshot written in v1 stays a v1 file:
   nothing here rewrites one, and the per-machine snapshots under studies/out are
   left exactly as their machines wrote them. The reader normalizes instead, so
   every consumer sees v2 whatever the asset was built from (docs/dev/units.md
   rule 6).

   A snapshot is made of records that already have an owner. A row is a
   measurement record with the study's context joined onto it, so it goes
   through the shared upgradeRecord, which does the v1 renames, gives ColdTime
   and MedianTime their seconds and turns Timings into one QuantityArray; the
   hardware sizes beside it go through the machine layer's upgradeByteFields and
   an embedded ceilings record through upgradeCeilings. Each is the one reader
   for the keys it owns and each is idempotent, so the composition is too.

   What none of them can know about is the study's own derived column
   Throughput, an effective rate, and the analysis built out of the rows, which
   is not a record at all. Those are walked here by key: a time key holds a time
   or an association of times keyed by size, a rate key the same for rates, and
   everything else passes through. Fractions of peak, fitted exponents, speedups
   and rankings are dimensionless and stay plain. *)

upgradeStudySnapshot[snapshot_Association] := Join[
	snapshot,
	<|"SchemaVersion" -> $studySchemaVersion|>,
	Association @ KeyValueMap[
		Function[{section, content},
			section -> Switch[section,
				"Records", Map[upgradeStudyRow, content],
				"Machines" | "Runs", Map[upgradeStudyMachineFields, content],
				"Analysis", upgradeStudyFields[content]
			]
		],
		KeyTake[snapshot, {"Records", "Machines", "Runs", "Analysis"}]
	]
]

upgradeStudyRow[row_Association] := upgradeStudyFields @ upgradeByteFields @ upgradeRecord[row]

(* a machine record, and a run record, which carries the machine's state,
   ceilings and calibration; the sub-records inside both reach their own readers
   through the walk *)
upgradeStudyMachineFields[record_Association] := upgradeStudyFields @ upgradeByteFields[record]

(* The superseded names the study's own derived columns carry. The first four
   are the v1 names from the rename table in docs/dev/units.md: MedianTime holds
   the median of a distribution of times, and the three under it key the
   calibration ratios, one machine's fixed micro-kernel against another's, where
   the key names the calibration field the ratio is taken of and a time over a
   time is dimensionless, which is why they are renamed but are not time keys.
   The rate names below them are rule 3 applied to the study's own rate columns:
   an asset or a per-machine snapshot written before that rename carries GFLOPS,
   its reader gives back Throughput, and nothing on disk is rewritten. *)
$studyRenames = <|
	"MedianSeconds" -> "MedianTime",
	"SortRealsSeconds" -> "SortRealsTime",
	"DenseDotSeconds" -> "DenseDotTime",
	"HashSeconds" -> "HashTime",
	"GFLOPS" -> "Throughput",
	"PeakGFLOPS" -> "PeakThroughput",
	"PeakGFLOPSSize" -> "PeakThroughputSize",
	"PeakFP64GFLOPS" -> "PeakFP64Throughput",
	"MachinePeakFP64GFLOPS" -> "MachinePeakFP64Throughput"
|>

$studyTimeKeys = {"MedianTime"}

(* The rate keys follow docs/dev/units.md rule 3 like every other converted
   field: the value carries the unit, and the key names the metric. *)
$studyRateKeys = {"Throughput", "PeakThroughput", "PeakFP64Throughput", "MachinePeakFP64Throughput"}

(* Named once, and only when an older asset actually needs it: "Gigaflops" is
   interpreted rather than parsed, so reading it per row would pay an
   interpretation per value to build the identical quantity. *)
$studyRateUnit := $studyRateUnit = QuantityUnit @ Quantity[1, "Gigaflops"]

upgradeStudyFields[record_Association] := Association @ KeyValueMap[
	Function[{key, value},
		With[{name = Lookup[$studyRenames, key, key]},
			name -> Which[
				MemberQ[$studyTimeKeys, name], asStudyTime[value],
				MemberQ[$studyRateKeys, name], asStudyRate[value],
				name === "Calibration" && AssociationQ[value], upgradeRecord[value],
				name === "Ceilings" && AssociationQ[value], upgradeCeilings[value],
				True, upgradeStudyFields[value]
			]
		]
	],
	record
]
upgradeStudyFields[values_List] := upgradeStudyFields /@ values
upgradeStudyFields[other_] := other

(* a v2 value stays put, a v1 bare number gets the unit its key used to name, and
   a size-keyed association of either is converted elementwise *)
asStudyTime[time_Quantity] := time
asStudyTime[seconds_ ? NumericQ] := Quantity[seconds, "Seconds"]
asStudyTime[values_Association] := asStudyTime /@ values
asStudyTime[other_] := other

asStudyRate[rate_Quantity] := rate
asStudyRate[gflops_ ? NumericQ] := Quantity[gflops, $studyRateUnit]
asStudyRate[values_Association] := asStudyRate /@ values
asStudyRate[other_] := other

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
