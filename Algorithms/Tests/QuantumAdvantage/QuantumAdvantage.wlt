BeginTestSection["QuantumAdvantage"]

(* isolate the store: ledger records are append-only files *)
Wolfram`Algorithms`$AlgorithmsDataDirectory = CreateDirectory[];

$testClaim = QuantumAdvantageClaim[<|
	"Task" -> "RCS-53q-d20",
	"Claimant" -> "TestVendor",
	"Date" -> DateObject[{2026, 1, 1}],
	"ClaimedTerminology" -> "quantum supremacy",
	"VerificationSense" -> "ClassicalSimulationAgreement",
	"CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "Extrapolated"|>
|>];

VerificationTest[
	{$testClaim["AdmissionTier"], StringStartsQ[$testClaim["ID"], "WAR-Q-"]},
	{"Registered", True},
	TestID -> "Registered-Tier-Claim-Admitted"
]

VerificationTest[
	FailureQ @ QuantumAdvantageClaim[<|
		"Task" -> "x", "Claimant" -> "y", "Date" -> Today,
		"ClaimedTerminology" -> "advantage",
		"VerificationSense" -> "MarketingDepartment",
		"CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "Extrapolated"|>|>],
	True,
	{QuantumAdvantageClaim::sense},
	TestID -> "Invalid-Verification-Sense-Rejected"
]

VerificationTest[
	FailureQ @ QuantumAdvantageClaim[<|
		"Task" -> "x", "Claimant" -> "y", "Date" -> Today,
		"ClaimedTerminology" -> "advantage",
		"VerificationSense" -> "None",
		"CostBasis" -> <|"Quantum" -> "Measured"|>|>],
	True,
	{QuantumAdvantageClaim::basis},
	TestID -> "Cost-Basis-Required-On-Both-Sides"
]

VerificationTest[
	QuantumAdvantageStatus[$testClaim["ID"]]["Status"],
	"Unattackable",
	TestID -> "No-Artifacts-Derives-Unattackable"
]

VerificationTest[
	Module[{edge, status},
		edge = QuantumAdvantageClaim[<|
			"Edge" -> "Contests", "From" -> "arXiv:2xxx.yyyyy", "To" -> $testClaim["ID"],
			"Strength" -> "Strong", "Method" -> "BP-TN"|>];
		status = QuantumAdvantageStatus[$testClaim["ID"]];
		{status["Status"], Length[status["Edges"]]}
	],
	{"Refuted", 1},
	TestID -> "Strong-Contest-Edge-Derives-Refuted"
]

VerificationTest[
	QuantumAdvantageStatus["WAR-Q-nonexistent"],
	Missing["NotFound", "WAR-Q-nonexistent"],
	TestID -> "Unknown-Claim-Missing-NotFound"
]

VerificationTest[
	Module[{assumption},
		assumption = QuantumAdvantageAssumption[<|
			"Name" -> "TestLWE", "Kind" -> "B2", "AttackModel" -> "Simulation", "Status" -> "Standing"|>];
		StringStartsQ[assumption["ID"], "WAR-QX-"]
	],
	True,
	TestID -> "Assumption-Registration"
]

(* regression: missingnessQ had no fallthrough for concrete values, leaving
   the tier Which unevaluated and the upper tiers unreachable *)
$evidenceFields = <|
	"Task" -> "t", "Claimant" -> "c", "Date" -> DateObject[{2026, 1, 1}],
	"ClaimedTerminology" -> "advantage",
	"VerificationSense" -> "ClassicallyCheckableWitness",
	"CostBasis" -> <|"Quantum" -> "Measured", "Classical" -> "Measured"|>,
	"ArtifactsDeposited" -> True, "AccuracyTarget" -> 0.002,
	"QuantumCost" -> <|"Seconds" -> 200|>, "ClassicalBaseline" -> "WAR-Q-x",
	"CoverageAxes" -> <|"n" -> {53}|>
|>;

VerificationTest[
	QuantumAdvantageClaim[$evidenceFields]["AdmissionTier"],
	"EvidenceComplete",
	TestID -> "Concrete-Evidence-Fields-Reach-EvidenceComplete"
]

VerificationTest[
	QuantumAdvantageClaim[Append[$evidenceFields, "Attestation" -> <|"By" -> "vendor"|>]]["AdmissionTier"],
	"AuditGrade",
	TestID -> "Attestation-Reaches-AuditGrade"
]

(* constructors accept plain option sequences and rule-list suboptions,
   not only associations *)
VerificationTest[
	QuantumAdvantageClaim[
		"Task" -> "t3", "Claimant" -> "c", "Date" -> DateObject[{2026, 2, 1}],
		"ClaimedTerminology" -> "advantage",
		"VerificationSense" -> "ClassicallyCheckableWitness",
		"CostBasis" -> {"Quantum" -> "Measured", "Classical" -> "Extrapolated"}
	]["AdmissionTier"],
	"Registered",
	TestID -> "Claim-Accepts-Options-And-Rule-List-Suboptions"
]

VerificationTest[
	StringStartsQ[
		QuantumAdvantageAssumption["Name" -> "OptLWE", "Kind" -> "B2", "Status" -> "Standing"]["ID"],
		"WAR-QX-"
	],
	True,
	TestID -> "Assumption-Accepts-Options-Form"
]

VerificationTest[
	VectorQ[Keys[Options[QuantumAdvantageClaim]], StringQ] &&
	SubsetQ[Keys[Options[QuantumAdvantageClaim]], {"Task", "CostBasis", "CoverageAxes", "Edge"}],
	True,
	TestID -> "Claim-Options-Populated"
]

(* The quantum-side cost fields of a hardware job, against a stand-in job whose
   accessors answer the way a vendor does: a time reported as a quantity, a time
   reported as the bare number of seconds an older accessor gave, and a field the
   vendor withheld. The first two become seconds, the third stays the Missing it
   arrived as, and the shot count stays a plain integer. A Quantity of nothing
   would turn a missingness the ledger keeps queryable into a measurement that
   was never taken. *)
Begin["QuantumJobMeasurementTest`"];
IBMJob[_]["Backend"] := "stub_backend";
IBMJob[_]["Status"] := "DONE";
IBMJob[_]["QuantumSeconds"] := Missing["VendorWithheld"];
IBMJob[_]["Cost"] := 120.;
IBMJob[_]["Duration"] := Quantity[2, "Minutes"];
IBMJob[_]["Timestamps"] := <|"running" -> DateObject[{2026, 2, 1}]|>;
IBMJob[_]["Shots"] := 4096;
IBMJob[_]["Primitive"] := "sampler";
End[];

VerificationTest[
	Module[{record = QuantumJobMeasurement[QuantumJobMeasurementTest`IBMJob[<||>]]},
		{
			record["SchemaVersion"],
			record["QuantumTime"],
			record["Cost"],
			record["Duration"],
			record["Shots"],
			KeyExistsQ[record, "QuantumSeconds"] || KeyExistsQ[record, "DurationSeconds"]
		}
	],
	{
		2,
		Missing["VendorWithheld"],
		Quantity[120., "Seconds"],
		Quantity[120, "Seconds"],
		4096,
		False
	},
	TestID -> "Quantum-Job-Cost-Fields-Carry-Their-Units"
]

EndTestSection[]
