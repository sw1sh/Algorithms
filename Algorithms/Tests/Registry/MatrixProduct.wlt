BeginTestSection["MatrixProduct"]

(* Regressions from the cross-machine study, which found both defects itself. *)

(* GNU ld resolves libraries left to right, so -lm ahead of the source left
   sqrt undefined and every C row failed to link on the Linux workers while
   passing on macOS. *)
VerificationTest[
	Module[{result = ExternalBenchmark["C",
		"#include <math.h>\nstatic double acc;",
		"acc += sqrt((double)(algorithm_input + 1));",
		"Repetitions" -> 3]},
		{result["Status"], Length[result["Timings"]] > 0}
	],
	{"OK", True},
	TestID -> "C-Template-Links-Math-Library"
]

(* Contention is measurement provenance: a ceiling taken on a loaded machine
   read 7.15 times low and nothing recorded that the machine was busy. *)
VerificationTest[
	Module[{state = MachineState[]},
		{KeyExistsQ[state, "LoadAverage"], NumericQ[state["LoadPerCore"]]}
	],
	{True, True},
	TestID -> "MachineState-Records-Contention"
]

(* Append-only means superseding, so the newest ceiling for this machine and
   suite must win over any earlier one. *)
VerificationTest[
	Module[{selected = MachineCeilings[], machine = Lookup[MachineProfile[], "MachineID"], matching},
		matching = Select[
			Wolfram`Algorithms`PackageScope`storeRead["ceilings", #] & /@
				Wolfram`Algorithms`PackageScope`storeIDs["ceilings"],
			AssociationQ[#] && #["Machine"] === machine &
		];
		selected["Timestamp"] === Max[Lookup[matching, "Timestamp"]]
	],
	True,
	TestID -> "MachineCeilings-Selects-Newest-Record"
]

(* The implementation bodies, the generator and the recursion live in the
   shared scoped context; they are named in full here so the test file needs no
   context manipulation of its own. *)

VerificationTest[
	{
		AlgorithmData["WAR-P-000003", "Label"],
		AlgorithmData["WAR-P-000003", "MachineModel"],
		AlgorithmData["WAR-P-000003", "CostMeasure"],
		AlgorithmData["WAR-P-000003", "InputEncoding"],
		AlgorithmData["WAR-P-000003", "AccuracyTarget"]
	},
	{"Dense matrix multiplication", "RealRAM", "Flops", "WAR-ENC-DenseMatrixPair-v1", 10.^-10},
	TestID -> "MatrixProduct-Problem-Record-Fields"
]

VerificationTest[
	With[{instance = AlgorithmData["WAR-P-000003", "InstanceGenerator"][64, 0]},
		{Dimensions /@ instance, Developer`PackedArrayQ /@ instance}
	],
	{{{64, 64}, {64, 64}}, {True, True}},
	TestID -> "MatrixProduct-Generator-Gives-Packed-Real-Pair"
]

(* the generator is the encoding: same (n, seed), same bits *)
VerificationTest[
	With[{generator = AlgorithmData["WAR-P-000003", "InstanceGenerator"]},
		generator[32, 3] === generator[32, 3] && generator[32, 3] =!= generator[32, 4]
	],
	True,
	TestID -> "MatrixProduct-Generator-Is-Seeded"
]

VerificationTest[
	Module[{instance = AlgorithmData["WAR-P-000003", "InstanceGenerator"][64, 0]},
		AlgorithmData["WAR-P-000003", "VerificationPredicate"][instance, instance[[1]] . instance[[2]]]
	],
	True,
	TestID -> "MatrixProduct-Verifier-Accepts-Exact-Product"
]

VerificationTest[
	Module[{instance = AlgorithmData["WAR-P-000003", "InstanceGenerator"][64, 0], wrong},
		wrong = instance[[1]] . instance[[2]];
		wrong[[3, 5]] = wrong[[3, 5]] + 1.;
		AlgorithmData["WAR-P-000003", "VerificationPredicate"][instance, wrong]
	],
	False,
	TestID -> "MatrixProduct-Verifier-Rejects-Wrong-Product"
]

VerificationTest[
	Module[{instance = AlgorithmData["WAR-P-000003", "InstanceGenerator"][64, 0]},
		AlgorithmData["WAR-P-000003", "VerificationPredicate"][instance, instance[[2]] . instance[[1]]]
	],
	False,
	TestID -> "MatrixProduct-Verifier-Rejects-Reversed-Product"
]

(* every registered Wolfram Language implementation against Dot at n = 64 *)
VerificationTest[
	Module[{instance = AlgorithmData["WAR-P-000003", "InstanceGenerator"][64, 0], verify},
		verify = AlgorithmData["WAR-P-000003", "VerificationPredicate"];
		Association @ Map[
			# -> verify[instance, Wolfram`Algorithms`PackageScope`registryImplementation[#][instance]] &,
			{"WAR-I-matmul-wl-naive", "WAR-I-matmul-wl-blocked",
				"WAR-I-matmul-wl-strassen", "WAR-I-matmul-wl-dot"}
		]
	],
	<|
		"WAR-I-matmul-wl-naive" -> True,
		"WAR-I-matmul-wl-blocked" -> True,
		"WAR-I-matmul-wl-strassen" -> True,
		"WAR-I-matmul-wl-dot" -> True
	|>,
	TestID -> "MatrixProduct-Implementations-Agree-With-Dot"
]

(* the parameterized forms: a block size and a base-case threshold that
   actually force the blocked loop and the recursion *)
VerificationTest[
	Module[{instance = AlgorithmData["WAR-P-000003", "InstanceGenerator"][64, 1], verify},
		verify = AlgorithmData["WAR-P-000003", "VerificationPredicate"];
		{
			verify[instance, Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-matmul-wl-blocked"][instance, 16]],
			verify[instance, Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-matmul-wl-strassen"][instance, 16]]
		}
	],
	{True, True},
	TestID -> "MatrixProduct-Parameterized-Forms-Agree-With-Dot"
]

(* a dimension that is neither a power of two nor a multiple of the block size *)
VerificationTest[
	Module[{instance = AlgorithmData["WAR-P-000003", "InstanceGenerator"][100, 2], verify},
		verify = AlgorithmData["WAR-P-000003", "VerificationPredicate"];
		{
			verify[instance, Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-matmul-wl-blocked"][instance, 32]],
			verify[instance, Wolfram`Algorithms`PackageScope`registryImplementation["WAR-I-matmul-wl-strassen"][instance, 32]]
		}
	],
	{True, True},
	TestID -> "MatrixProduct-Ragged-Dimension-Agrees-With-Dot"
]

(* seven recursive multiplies per level, not eight: the content of Strassen *)
VerificationTest[
	Module[{generator = AlgorithmData["WAR-P-000003", "InstanceGenerator"], count, counted},
		counted = Function[{a, b}, count++; a . b];
		{
			Module[{instance = generator[64, 0]},
				count = 0;
				Wolfram`Algorithms`PackageScope`strassenRecurse[counted, instance[[1]], instance[[2]], 32];
				count
			],
			Module[{instance = generator[128, 0]},
				count = 0;
				Wolfram`Algorithms`PackageScope`strassenRecurse[counted, instance[[1]], instance[[2]], 32];
				count
			]
		}
	],
	{7, 49},
	TestID -> "MatrixProduct-Strassen-Seven-Multiplies-Per-Level"
]

VerificationTest[
	Round[N @ ComplexityExponent[AlgorithmData["WAR-A-000006", "Claims"][[1, "Value"]]], 0.001],
	2.807,
	TestID -> "MatrixProduct-Strassen-Exponent-Reads-2807"
]

VerificationTest[
	{
		N @ ComplexityExponent[AlgorithmData["WAR-A-000004", "Claims"][[1, "Value"]]],
		ComplexityCompare[
			AlgorithmData["WAR-A-000005", "Claims"][[1, "Value"]],
			AlgorithmData["WAR-A-000004", "Claims"][[1, "Value"]]
		]
	},
	{3., "Equal"},
	TestID -> "MatrixProduct-Blocking-Does-Not-Move-The-Bound"
]

VerificationTest[
	{
		AlgorithmData["WAR-A-000005", "Lineage"],
		AlgorithmData["WAR-A-000006", "Lineage"][[1, "Target"]]
	},
	{{<|"Kind" -> "VariantOf", "Target" -> "WAR-A-000004", "Parameter" -> "BlockSize"|>}, "WAR-A-000004"},
	TestID -> "MatrixProduct-Lineage-Points-At-The-Classical-Loop"
]

VerificationTest[
	Sort @ Select[
		AlgorithmData[],
		With[{record = AlgorithmData[#]},
			record["Type"] === "Implementation" && record["Problem"] === "WAR-P-000003"
		] &
	],
	Sort @ {
		"WAR-I-matmul-wl-naive", "WAR-I-matmul-wl-blocked", "WAR-I-matmul-wl-strassen",
		"WAR-I-matmul-wl-dot", "WAR-I-matmul-py-numpy", "WAR-I-matmul-c-naive", "WAR-I-matmul-c-blocked"
	},
	TestID -> "MatrixProduct-All-Seven-Implementations-Registered"
]

VerificationTest[
	AlgorithmStudy[],
	{"MatrixProduct"},
	TestID -> "MatrixProduct-Study-Is-Listed"
]

VerificationTest[
	AlgorithmStudy["MatrixProduct", "Definition"]["Problem"],
	"WAR-P-000003",
	TestID -> "MatrixProduct-Study-Definition-Names-The-Problem"
]


(* ---- the committed snapshot ------------------------------------------------

   These read the real asset Algorithms/Data/MatrixProductStudy.wxf, built by
   scripts/build_study.wls from the per-machine snapshots in studies/out/. They
   are deliberately floors and invariants rather than pinned measurements: a
   timing is machine-dependent data and no test may hand-author one, but the
   shape of an honest row is fixed, and so is the arithmetic relating the
   derived columns to the recorded Timings. Re-running the study on more
   machines, or on a longer ladder, must keep every one of them green. *)

VerificationTest[
	Head @ AlgorithmStudy["MatrixProduct"],
	Dataset,
	TestID -> "MatrixProduct-Study-Asset-Is-Present"
]

(* a floor, not a count: one machine over the default five-size ladder with all
   seven implementations is 35 rows, and that is the smallest honest study *)
VerificationTest[
	Length @ AlgorithmStudy["MatrixProduct"] >= 35,
	True,
	TestID -> "MatrixProduct-Study-Record-Count-Floor"
]

VerificationTest[
	Module[{rows = Normal @ AlgorithmStudy["MatrixProduct"]},
		{
			AllTrue[rows, StringQ @ Lookup[#, "Machine"] &],
			AllTrue[rows, StringQ @ Lookup[#, "Status"] &],
			AllTrue[rows, StringQ @ Lookup[#, "Implementation"] &],
			AllTrue[rows, IntegerQ @ Lookup[#, "Size"] &],
			AllTrue[rows, Lookup[#, "Problem"] === "WAR-P-000003" &]
		}
	],
	{True, True, True, True, True},
	TestID -> "MatrixProduct-Study-Every-Record-Carries-Machine-And-Status"
]

(* Every row names the algorithm it implements, so a measured exponent can be
   read against a claimed bound without a second lookup — or says it cannot.
   Missing["Unattributed"] is the registry's own answer for an implementation
   that dispatches to whichever BLAS its build found: there is no algorithm
   record to attribute it to, and inventing one would be the fiction the
   missingness vocabulary exists to prevent. *)
VerificationTest[
	Module[{rows = Normal @ AlgorithmStudy["MatrixProduct"], named},
		named = DeleteDuplicates @ Lookup[rows, "Algorithm"];
		{
			AllTrue[named, StringQ[#] || # === Missing["Unattributed"] &],
			SubsetQ[AlgorithmData[], Select[named, StringQ]],
			Sort @ DeleteDuplicates @ Lookup[
				Select[rows, MissingQ @ Lookup[#, "Algorithm"] &], "Implementation"]
		}
	],
	{True, True, {"WAR-I-matmul-py-numpy", "WAR-I-matmul-wl-dot"}},
	TestID -> "MatrixProduct-Study-Every-Record-Names-Its-Algorithm"
]

VerificationTest[
	Module[{ok = Select[Normal @ AlgorithmStudy["MatrixProduct"], #Status === "OK" &]},
		{
			ok =!= {},
			AllTrue[ok, Positive @ Lookup[#, "GFLOPS"] &],
			AllTrue[ok, Positive @ Lookup[#, "MedianSeconds"] &],
			AllTrue[ok, Lookup[#, "Timings"] =!= {} &]
		}
	],
	{True, True, True, True},
	TestID -> "MatrixProduct-Study-OK-Records-Have-Positive-Rates"
]

(* the derived columns are the recorded Timings, not a second measurement *)
VerificationTest[
	Module[{ok = Select[Normal @ AlgorithmStudy["MatrixProduct"], #Status === "OK" &]},
		AllTrue[ok,
			Lookup[#, "MedianSeconds"] == Median[N @ Lookup[#, "Timings"]] &&
				Chop[Lookup[#, "GFLOPS"] - Lookup[#, "Flops"] / Lookup[#, "MedianSeconds"] / 10.^9] == 0 &
		]
	],
	True,
	TestID -> "MatrixProduct-Study-Derived-Columns-Follow-From-Timings"
]

(* a row that never ran records why, and records no rate *)
VerificationTest[
	Module[{other = Select[Normal @ AlgorithmStudy["MatrixProduct"], #Status =!= "OK" &]},
		AllTrue[other, MissingQ @ Lookup[#, "GFLOPS"] &] &&
			SubsetQ[
				{"RuntimeUnavailable", "CompilationFailed", "TemplateUnavailable", "Crash", "Timeout",
					"WrongAnswer", "NotConverged"},
				DeleteDuplicates @ Lookup[other, "Status"]
			]
	],
	True,
	TestID -> "MatrixProduct-Study-Non-OK-Records-Carry-No-Rate"
]

(* the merge is complete: one machine record per machine named by the snapshots
   that were merged, and per machine named by the rows *)
VerificationTest[
	Module[{snapshot, machines},
		snapshot = Import[
			PacletObject["Wolfram/Algorithms"]["AssetLocation", "MatrixProductStudy"], "WXF"];
		machines = Sort @ Keys @ snapshot["Machines"];
		{
			machines === Sort @ DeleteDuplicates @ Flatten @ Lookup[snapshot["Sources"], "Machines"],
			machines === Sort @ DeleteDuplicates @ Lookup[Normal @ AlgorithmStudy["MatrixProduct"], "Machine"],
			Length[machines] === Length @ AlgorithmStudy["MatrixProduct", "Machines"],
			Total @ Lookup[snapshot["Sources"], "RecordCount"] === Length @ AlgorithmStudy["MatrixProduct"]
		}
	],
	{True, True, True, True},
	TestID -> "MatrixProduct-Study-Machine-Count-Matches-The-Snapshots-Merged"
]

(* the machine record carries what a cross-machine reading needs: the ceilings
   the rate is a fraction of, and the calibration one machine is read against
   another with *)
VerificationTest[
	Module[{machines = Normal @ AlgorithmStudy["MatrixProduct", "Machines"]},
		AllTrue[machines,
			StringQ[#MachineID] && AssociationQ[#Ceilings] && AssociationQ[#Calibration] &&
				QuantityQ[#Ceilings["PeakThroughput"]["fp64"]] &&
				NumericQ[#Calibration["DenseDotSeconds"]] &
		]
	],
	True,
	TestID -> "MatrixProduct-Study-Machines-Carry-Ceilings-And-Calibration"
]

(* Generated is the study's own latest measurement, never the build clock: a
   rebuild from the same snapshots must not move it *)
VerificationTest[
	Module[{snapshot},
		snapshot = Import[
			PacletObject["Wolfram/Algorithms"]["AssetLocation", "MatrixProductStudy"], "WXF"];
		snapshot["Generated"] === Max @ DeleteMissing @ Lookup[
			snapshot["Records"], "Timestamp", Missing["NotRecorded"]]
	],
	True,
	TestID -> "MatrixProduct-Study-Generated-Is-The-Latest-Record"
]

(* ---- the derived analysis ---------------------------------------------------- *)

VerificationTest[
	Module[{analysis = AlgorithmStudy["MatrixProduct", "Analysis"]},
		{
			AssociationQ[analysis],
			Sort @ analysis["MachineIDs"] === Sort @ Keys @ analysis["ByMachine"],
			Sort @ analysis["MachineIDs"] ===
				Sort @ DeleteDuplicates @ Lookup[Normal @ AlgorithmStudy["MatrixProduct"], "Machine"]
		}
	],
	{True, True, True},
	TestID -> "MatrixProduct-Study-Analysis-Covers-Every-Machine"
]

(* a winner at every size the machine measured, and the winner is the first of
   that size's ranking *)
VerificationTest[
	Module[{analysis = AlgorithmStudy["MatrixProduct", "Analysis"]},
		AllTrue[
			Values @ analysis["ByMachine"],
			Function[machine,
				AllTrue[machine["Sizes"],
					With[{key = ToString[#]},
						StringQ[machine["Winner", key]] &&
							machine["Winner", key] === First[machine["Ranking", key]]
					] &
				]
			]
		]
	],
	True,
	TestID -> "MatrixProduct-Study-Analysis-Names-A-Winner-At-Every-Size"
]

(* A size a machine never reached ranks nothing and says so with an empty list,
   and the machine's own Sizes are exactly the sizes that ranked something: a
   ladder one machine ran further than another must not leave a phantom entry
   in the shorter machine's ranking. *)
VerificationTest[
	Module[{analysis = AlgorithmStudy["MatrixProduct", "Analysis"]},
		AllTrue[
			Keys @ analysis["ByMachine"],
			Function[machineID,
				With[{ranking = analysis["ByMachine", machineID, "Ranking"]},
					Keys[ranking] === ToString /@ analysis["Sizes"] &&
						AllTrue[Values[ranking], ListQ] &&
						analysis["ByMachine", machineID, "Sizes"] ===
							Select[analysis["Sizes"], ranking[ToString[#]] =!= {} &]
				]
			]
		]
	],
	True,
	TestID -> "MatrixProduct-Study-Analysis-Unmeasured-Sizes-Rank-Nothing"
]

(* the ranking at each size is the OK rows of that size sorted by median *)
VerificationTest[
	Module[{analysis = AlgorithmStudy["MatrixProduct", "Analysis"], rows},
		rows = Select[Normal @ AlgorithmStudy["MatrixProduct"], #Status === "OK" &];
		AllTrue[
			Keys @ analysis["ByMachine"],
			Function[machineID,
				AllTrue[analysis["ByMachine", machineID, "Sizes"],
					Function[size,
						analysis["ByMachine", machineID, "Ranking", ToString[size]] ===
							Lookup[
								SortBy[
									Select[rows, #Machine === machineID && #Size === size &],
									{#MedianSeconds &, #Implementation &}
								],
								"Implementation"
							]
					]
				]
			]
		]
	],
	True,
	TestID -> "MatrixProduct-Study-Analysis-Ranking-Sorts-The-Rows"
]

(* every crossover names two sizes that were both measured, and it is a real
   sign change: the pair swaps between them *)
VerificationTest[
	Module[{analysis = AlgorithmStudy["MatrixProduct", "Analysis"]},
		AllTrue[
			Keys @ analysis["ByMachine"],
			Function[machineID,
				AllTrue[
					analysis["ByMachine", machineID, "Crossovers"],
					Function[crossing,
						MemberQ[analysis["ByMachine", machineID, "Sizes"], crossing["LastSizeBelow"]] &&
							MemberQ[analysis["ByMachine", machineID, "Sizes"], crossing["FirstSizeAbove"]] &&
							crossing["LastSizeBelow"] < crossing["FirstSizeAbove"] &&
							crossing["FasterBelow"] =!= crossing["FasterAbove"] &&
							crossing["SpeedupAtLastSize"] > 1 && crossing["SpeedupAtFirstSize"] > 1
					]
				]
			]
		]
	],
	True,
	TestID -> "MatrixProduct-Study-Analysis-Crossovers-Bracket-Measured-Sizes"
]

(* the classical triple loop is the ladder's own control: whatever the machine,
   a loop that does 2 n^3 flops must fit an exponent near three *)
VerificationTest[
	Module[{analysis = AlgorithmStudy["MatrixProduct", "Analysis"], fits},
		fits = DeleteMissing @ Map[
			Lookup[analysis["ByMachine", #, "GrowthExponents"], "WAR-I-matmul-wl-naive", Missing[]] &,
			Keys @ analysis["ByMachine"]
		];
		fits =!= {} && AllTrue[fits,
			NumericQ[#MeasuredExponent] && Abs[#MeasuredExponent - 3.] <= 0.35 + 2 #ExponentStandardError &
		]
	],
	True,
	TestID -> "MatrixProduct-Study-Analysis-Classical-Loop-Fits-Near-Cubic"
]

(* a recursive implementation gets a second fit over the sizes above its base
   case, because at and below the threshold it is running the base case *)
VerificationTest[
	Module[{analysis = AlgorithmStudy["MatrixProduct", "Analysis"], above},
		above = DeleteMissing @ Map[
			Lookup[analysis["ByMachine", #, "GrowthExponentsAboveBaseCase"], "WAR-I-matmul-wl-strassen", Missing[]] &,
			Keys @ analysis["ByMachine"]
		];
		above =!= {} && AllTrue[above,
			#Basis === "StudySnapshotLadderAboveBaseCase" && AllTrue[#Sizes, # > 128 &] &
		]
	],
	True,
	TestID -> "MatrixProduct-Study-Analysis-Fits-Strassen-Above-Its-Base-Case"
]

(* fraction of peak is the row's rate over the machine's own measured fp64
   ceiling, and a fraction above one is flagged rather than clipped *)
VerificationTest[
	Module[{analysis = AlgorithmStudy["MatrixProduct", "Analysis"], measured},
		measured = Join @@ Map[
			Function[machineID,
				Select[
					Values @ analysis["ByMachine", machineID, "Implementations"],
					NumericQ[#PeakGFLOPS] &
				]
			],
			Keys @ analysis["ByMachine"]
		];
		measured =!= {} && AllTrue[measured,
			Positive[#FractionOfPeak] &&
				Chop[#FractionOfPeak - #PeakGFLOPS / #MachinePeakFP64GFLOPS] == 0 &&
				#ExceedsMachineCeiling === (#FractionOfPeak > 1) &
		]
	],
	True,
	TestID -> "MatrixProduct-Study-Analysis-Fraction-Of-Peak-Follows-The-Ceiling"
]

(* calibration ratios exist between every ordered pair of machines and invert *)
VerificationTest[
	Module[{analysis = AlgorithmStudy["MatrixProduct", "Analysis"], ratios, ids},
		ratios = analysis["CalibrationRatios"];
		ids = analysis["MachineIDs"];
		Sort @ Keys[ratios] === Sort[ids] &&
			AllTrue[ids, Sort @ Keys[ratios[#]] === Sort @ DeleteCases[ids, #] &] &&
			AllTrue[
				Tuples[{ids, ids}],
				First[#] === Last[#] ||
					Chop[ratios[First[#], Last[#], "DenseDotSeconds"] *
						ratios[Last[#], First[#], "DenseDotSeconds"] - 1.] == 0 &
			]
	],
	True,
	TestID -> "MatrixProduct-Study-Analysis-Calibration-Ratios-Invert"
]

(* scope boundaries *)
VerificationTest[
	MatchQ[AlgorithmStudy["NotAStudy"], _AlgorithmStudy],
	True,
	TestID -> "MatrixProduct-Unknown-Study-Unevaluated"
]

VerificationTest[
	MatchQ[AlgorithmStudy["MatrixProduct", "NotAProperty"], _AlgorithmStudy],
	True,
	TestID -> "MatrixProduct-Unknown-Study-Property-Unevaluated"
]

VerificationTest[
	MatchQ[AlgorithmStudy[42], _AlgorithmStudy],
	True,
	TestID -> "MatrixProduct-Non-String-Study-Unevaluated"
]

EndTestSection[]
