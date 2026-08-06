(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


PackageExported[QuantumAdvantageClaim]
PackageExported[QuantumAdvantageStatus]
PackageExported[QuantumAdvantageAssumption]
PackageExported[QuantumCircuitProfile]
PackageExported[QuantumJobMeasurement]


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[quantumFrameworkAvailableQ]


(* ::Section:: *)
(*UsageMessages*)


QuantumAdvantageClaim::usage = "QuantumAdvantageClaim[\"Task\" -> \[Ellipsis], \"Claimant\" -> \[Ellipsis], \[Ellipsis]] registers a quantum-advantage claim record with tiered admission (\"Registered\", \"EvidenceComplete\", \"AuditGrade\"), a mandatory verification-sense enum, per-field missingness vocabulary, and coverage axes frozen at registration; the available fields are listed by Options[QuantumAdvantageClaim], field values may be given as associations or as lists of rules, and a whole association or rule list is accepted in place of the option sequence. QuantumAdvantageClaim[\"Edge\" -> kind, \"From\" -> \[Ellipsis], \"To\" -> \[Ellipsis]] registers a relation (Contests, Narrows, Supersedes, Dequantizes, Attempted, Corroborates) between claims."
QuantumAdvantageStatus::usage = "QuantumAdvantageStatus[claimID] derives the claim's current status from the stored claim, edge and assumption records at query time; advantage is never stored as a fact. The result carries the as-of timestamp, admission tier, edge evidence and assumption health."
QuantumAdvantageAssumption::usage = "QuantumAdvantageAssumption[\"Name\" -> \[Ellipsis], \"Kind\" -> \[Ellipsis], \[Ellipsis]] registers a hardness assumption as a first-class versioned object with Kind (\"B1\" information-theoretic, \"B2\" standard-assumption, \"B3\" time-bounded, \"B4\" planted-secret), AttackModel and AdversaryBound; status changes propagate to dependent claims. The available fields are listed by Options[QuantumAdvantageAssumption], and a whole association or rule list is accepted in place of the option sequence."
QuantumCircuitProfile::usage = "QuantumCircuitProfile[circuit] gives the structural statics of a Wolfram/QuantumFramework QuantumCircuitOperator relevant to claim screening: gate count, depth, width, per-arity census and a circuit hash. Requires the Wolfram/QuantumFramework paclet."
QuantumJobMeasurement::usage = "QuantumJobMeasurement[job] gives a measurement record for a Wolfram/QuantumFramework IBMJob, carrying the quantum-side cost fields the ledger needs: quantum time, cost and duration as quantities, plus timestamps, shots and backend. A field the vendor withheld is Missing, never a quantity."


(* ::Section:: *)
(*Function Definitions*)


(* The advantage ledger as a specialization of the general model
   (docs/DESIGN.md 7, docs/QUANTUM-ADVANTAGE.md 6): claims, refutations and assumptions
   are records; "has advantage" is derived at query time against the store and
   carries its as-of date. Tiered admission with a missingness vocabulary:
   the review round's dry-runs showed every 2024 to 2026 flagship claim fails a
   mandatory-field linter, so absence is queryable data, not a rejection.

   Wolfram/QuantumFramework is a dependency of the interop functions only:
   depend, don't vendor, and load on demand. *)

(* ---- enums ---- *)

$verificationSenses = {
	"ClassicallyCheckableWitness", "ClassicalSimulationAgreement",
	"CrossDeviceConsistency", "VariationalUpperBound",
	"ErrorMitigatedEstimate", "CryptographicProofOfQuantumness", "None"
}

$costBases = {"Measured", "Extrapolated", "ResourceEstimate", "AnalyticBound"}

$missingnessKinds = {"NotMeasured", "VendorWithheld", "PhysicallyUnobtainable", "NotApplicableToModality"}

$edgeKinds = {"Contests", "Narrows", "Supersedes", "Dequantizes", "Attempted", "Corroborates"}

(* an internal predicate must be total: without the catch-all, a concrete
   value left missingnessQ unevaluated inside the tier Which, storing an
   unevaluated Which as AdmissionTier and making the EvidenceComplete and
   AuditGrade tiers unreachable (found by the doc-authoring agents) *)
missingnessQ[Missing[kind_String]] := MemberQ[$missingnessKinds, kind]
missingnessQ[_] := False

(* ---- claims ---- *)

QuantumAdvantageClaim::sense = "\"VerificationSense\" must be one of `1`; got `2`. The claimant's own words go in \"ClaimedTerminology\", verbatim."
QuantumAdvantageClaim::basis = "\"CostBasis\" must give one of `1` for both \"Quantum\" and \"Classical\"; got `2`."
QuantumAdvantageClaim::edge = "\"Edge\" must be one of `1`; got `2`."

$registeredTierFields = {"Task", "Claimant", "Date", "ClaimedTerminology", "VerificationSense", "CostBasis"}
$evidenceTierFields = {"ArtifactsDeposited", "AccuracyTarget", "QuantumCost", "ClassicalBaseline", "CoverageAxes"}

(* Constructors accept an Association, a list of rules, or a plain option
   sequence; Options[..] lists every schema field for discoverability.
   Automatic marks an unsupplied field and is dropped; a field value given as
   a list of rules (suboptions) normalizes to an association. *)

Options[QuantumAdvantageClaim] = Thread[Join[
	$registeredTierFields, $evidenceTierFields,
	{"Attestation", "Assumes", "Edge", "From", "To", "Strength", "Method"}
] -> Automatic]

Options[QuantumAdvantageAssumption] = Thread[
	{"Name", "Kind", "AttackModel", "AdversaryBound", "Status", "References"} -> Automatic
]

normalizeConstructorFields[rules : {___Rule}] := Association @ Replace[
	DeleteCases[rules, _ -> Automatic],
	(key_ -> value : {__Rule}) :> (key -> Association[value]),
	1
]

QuantumAdvantageClaim[opts__Rule] := QuantumAdvantageClaim[normalizeConstructorFields[{opts}]]
QuantumAdvantageClaim[rules : {__Rule}] := QuantumAdvantageClaim[normalizeConstructorFields[rules]]

QuantumAdvantageAssumption[opts__Rule] := QuantumAdvantageAssumption[normalizeConstructorFields[{opts}]]
QuantumAdvantageAssumption[rules : {__Rule}] := QuantumAdvantageAssumption[normalizeConstructorFields[rules]]

QuantumAdvantageClaim[fields_Association] /; ! KeyExistsQ[fields, "Edge"] := Module[{sense, basis, tier, record},
	sense = Lookup[fields, "VerificationSense"];
	If[! MemberQ[$verificationSenses, sense],
		Message[QuantumAdvantageClaim::sense, $verificationSenses, sense];
		Return[Failure["InvalidVerificationSense", <|"Value" -> sense|>]]
	];
	basis = Lookup[fields, "CostBasis"];
	If[! MatchQ[basis, KeyValuePattern[{"Quantum" -> Alternatives @@ $costBases, "Classical" -> Alternatives @@ $costBases}]],
		Message[QuantumAdvantageClaim::basis, $costBases, basis];
		Return[Failure["InvalidCostBasis", <|"Value" -> basis|>]]
	];
	tier = Which[
		AnyTrue[$registeredTierFields, ! KeyExistsQ[fields, #] &], Missing["BelowRegistered",
			Select[$registeredTierFields, ! KeyExistsQ[fields, #] &]],
		AnyTrue[$evidenceTierFields, ! KeyExistsQ[fields, #] || missingnessQ[fields[#]] &], "Registered",
		KeyExistsQ[fields, "Attestation"], "AuditGrade",
		True, "EvidenceComplete"
	];
	If[MissingQ[tier], Return[Failure["MissingRequiredFields", <|"Fields" -> Last[tier]|>]]];
	record = Join[fields, <|
		"Type" -> "Claim",
		"AdmissionTier" -> tier,
		(* coverage axes freeze at registration; post-hoc axes mint a NEW claim
		   linked by a narrows edge, the D-Wave lesson *)
		"CoverageAxes" -> Lookup[fields, "CoverageAxes", Missing["NotMeasured"]],
		"Registered" -> DateObject[TimeZone -> "UTC"]
	|>];
	Append[record, "ID" -> storeAppend["claims", "WAR-Q-", record]]
]

QuantumAdvantageClaim[fields_Association] /; KeyExistsQ[fields, "Edge"] := Module[{kind = fields["Edge"], record},
	If[! MemberQ[$edgeKinds, kind],
		Message[QuantumAdvantageClaim::edge, $edgeKinds, kind];
		Return[Failure["InvalidEdgeKind", <|"Value" -> kind|>]]
	];
	record = Join[KeyDrop[fields, "Edge"], <|
		"Type" -> "Edge",
		"Kind" -> kind,
		"Registered" -> DateObject[TimeZone -> "UTC"]
	|>];
	Append[record, "ID" -> storeAppend["claims", "WAR-QE-", record]]
]

(* ---- assumptions ---- *)

QuantumAdvantageAssumption[fields_Association] := Module[{record},
	record = Join[fields, <|
		"Type" -> "Assumption",
		"Kind" -> Lookup[fields, "Kind", Missing["NotMeasured"]],           (* B1 | B2 | B3 | B4 *)
		"AttackModel" -> Lookup[fields, "AttackModel", Missing["NotMeasured"]],   (* KeyExtraction | Simulation | Spoofing *)
		"AdversaryBound" -> Lookup[fields, "AdversaryBound", Missing["NotApplicableToModality"]],
		"Status" -> Lookup[fields, "Status", "Standing"],                  (* Standing | Weakened | Broken *)
		"Registered" -> DateObject[TimeZone -> "UTC"]
	|>];
	Append[record, "ID" -> storeAppend["claims", "WAR-QX-", record]]
]

(* ---- derived status ---- *)

claimRecords[] := DeleteMissing[storeRead["claims", #] & /@ storeIDs["claims"]]

QuantumAdvantageStatus[claimID_String] := Module[{records, claim, edges, assumptions, brokenAssumptions, status},
	records = claimRecords[];
	claim = SelectFirst[records, #ID === claimID &];
	If[MissingQ[claim], Return[Missing["NotFound", claimID]]];
	edges = Select[records, #Type === "Edge" && Lookup[#, "To"] === claimID &];
	assumptions = With[{referenced = Lookup[claim, "Assumes", {}]},
		Select[records, #Type === "Assumption" && MemberQ[referenced, #ID] &]
	];
	brokenAssumptions = Select[assumptions, #Status === "Broken" &];
	status = Which[
		AnyTrue[edges, #Kind === "Dequantizes" &], "Dequantized",
		AnyTrue[edges, #Kind === "Supersedes" &], "Superseded",
		AnyTrue[edges, #Kind === "Contests" && Lookup[#, "Strength"] === "Strong" &], "Refuted",
		AnyTrue[edges, #Kind === "Narrows" || (#Kind === "Contests") &], "Narrowed",
		MatchQ[Lookup[claim, "ArtifactsDeposited"], _Missing | False], "Unattackable",
		staleQ[claim, edges], "Stale",
		True, "Standing"
	];
	<|
		"Claim" -> claimID,
		"Status" -> status,
		"AssumptionHealth" -> If[brokenAssumptions === {}, "Standing",
			<|"Broken" -> Map[#ID &, brokenAssumptions]|>],
		"AdmissionTier" -> Lookup[claim, "AdmissionTier"],
		"Edges" -> Map[<|"ID" -> #ID, "Kind" -> #Kind|> &, edges],
		"AsOf" -> DateObject[TimeZone -> "UTC"],
		"Note" -> "derived at query time from the local store; never a stored fact"
	|>
]

(* staleness: no registered executable attempt within the window; per-class
   windows derived from the ledger's own survival curves once it has them,
   until then a two-year default *)
staleQ[claim_Association, edges_List] := With[{
	attempts = Select[edges, #Kind === "Attempted" || #Kind === "Corroborates" &],
	registered = Lookup[claim, "Registered"]
},
	attempts === {} &&
	DateObjectQ[registered] &&
	QuantityMagnitude @ DateDifference[registered, DateObject[TimeZone -> "UTC"], "Month"] > 24
]

(* ---- Wolfram/QuantumFramework interop: depend, don't vendor ---- *)

quantumFrameworkAvailableQ[] := quantumFrameworkAvailableQ[] =
	! FailureQ @ Quiet @ Check[Needs["Wolfram`QuantumFramework`"], $Failed]

QuantumCircuitProfile::noqf = "The Wolfram/QuantumFramework paclet is required: PacletInstall[\"Wolfram/QuantumFramework\"]."

QuantumCircuitProfile[circuit_ /; SymbolName[Head[circuit]] === "QuantumCircuitOperator"] :=
	If[! quantumFrameworkAvailableQ[],
		Message[QuantumCircuitProfile::noqf]; Failure["QuantumFrameworkUnavailable", <||>],
		<|
			"GateCount" -> circuit["GateCount"],
			"Depth" -> circuit["Depth"],
			"Width" -> circuit["Width"],
			"ArityCensus" -> circuit["Stats"],
			"CircuitHash" -> "WAR-QC-" <> IntegerString[
				Hash[Quiet @ Check[circuit["QASM"], BinarySerialize[circuit["CircuitOperator"]]], "SHA256"],
				16, 16
			]
		|>
	]

(* The quantum-side cost fields the ledger needs, straight off an IBMJob, in the
   units of docs/dev/units.md: the time a job spent on the processor, the
   verification-side cost the vendor bills it at, and its wall-clock duration are
   all times and are all quantities, while shots, qubit counts and every other
   census stay plain numbers.

   A field the vendor withheld stays the Missing it arrived as. There is no
   quantity of nothing: giving a unit to an absent number would turn a
   missingness the ledger deliberately keeps queryable into a measurement that
   was never taken. *)
QuantumJobMeasurement[job_ /; SymbolName[Head[job]] === "IBMJob"] := <|
	"SchemaVersion" -> 2,
	"MachineClass" -> "QPU",
	"Backend" -> job["Backend"],
	"Status" -> job["Status"],
	"QuantumTime" -> jobTime @ Quiet @ Check[job["QuantumSeconds"], Missing["VendorWithheld"]],
	"Cost" -> jobTime @ Quiet @ Check[job["Cost"], Missing["VendorWithheld"]],
	"Duration" -> jobTime @ Quiet @ Check[job["Duration"], Missing["VendorWithheld"]],
	"Timestamps" -> Quiet @ Check[job["Timestamps"], Missing["VendorWithheld"]],
	"Shots" -> Quiet @ Check[job["Shots"], Missing["VendorWithheld"]],
	"Primitive" -> Quiet @ Check[job["Primitive"], Missing["NotMeasured"]],
	"CostBasis" -> "Measured",
	"Timestamp" -> DateObject[TimeZone -> "UTC"]
|>

(* A reported time is normalized to seconds whether it arrives as a quantity or
   as the bare number an older vendor accessor gave; anything else, a Missing
   above all, is carried through untouched. *)
jobTime[time : (_Quantity | _?NumericQ)] := toTimeQuantity[time]
jobTime[other_] := other
