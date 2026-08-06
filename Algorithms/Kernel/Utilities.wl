(* ::Package:: *)


(* ::Section:: *)
(*PackageExported*)


(* none — shared internals only *)


(* ::Section:: *)
(*PackageScoped*)


PackageScoped[storeDirectory]
PackageScoped[storeAppend]
PackageScoped[storeRead]
PackageScoped[storeIDs]
PackageScoped[jsonSanitize]
PackageScoped[runCommand]
PackageScoped[bestOf]
PackageScoped[toSeconds]
PackageScoped[toTimeQuantity]


(* ::Section:: *)
(*Usage Messages*)


(* scoped symbols carry no usage messages *)


(* ::Section:: *)
(*Function Definitions*)


(* Append-only record stores (docs/DESIGN.md 2.7): records are immutable — one WXF
   file per record keyed by a content id, plus a deliberately lossy JSONL index
   (the external interchange). Never delete; supersede. *)

storeDirectory[store_String] :=
	With[{dir = FileNameJoin[{$AlgorithmsDataDirectory, store}]},
		If[! DirectoryQ[dir], CreateDirectory[dir, CreateIntermediateDirectories -> True]];
		dir
	]

storeAppend[store_String, prefix_String, record_Association] :=
	Module[{id, dir = storeDirectory[store], wxf, index, jsonLine},
		id = prefix <> IntegerString[Hash[record, "SHA256"], 16, 32];
		wxf = FileNameJoin[{dir, id <> ".wxf"}];
		index = FileNameJoin[{dir, "index.jsonl"}];
		If[! FileExistsQ[wxf],
			Export[wxf, Append[record, "ID" -> id], "WXF"];
			jsonLine = Quiet @ Check[
				Developer`WriteRawJSONString[Append[jsonSanitize[record], "ID" -> id], "Compact" -> True],
				Developer`WriteRawJSONString[<|"ID" -> id, "JSONLossy" -> True|>, "Compact" -> True]
			];
			(* Lock a SACRIFICIAL SIDECAR, never the index itself: on WL 15.0/macOS,
			   WithLock[File[f], ...] deletes an f it created on release and blocks
			   indefinitely on a pre-existing f (found by the doc-authoring agents).
			   The sidecar vanishing on release is exactly what the next acquire
			   wants; the index only ever sees plain appends. *)
			WithLock[File[index <> ".lock"],
				Module[{stream = OpenAppend[index]},
					WriteString[stream, jsonLine <> "\n"];
					Close[stream]
				]
			]
		];
		id
	]

storeRead[store_String, id_String] :=
	With[{file = FileNameJoin[{storeDirectory[store], id <> ".wxf"}]},
		If[FileExistsQ[file], Import[file, "WXF"], Missing["NotFound", id]]
	]

storeIDs[store_String] := FileBaseName /@ FileNames["*.wxf", storeDirectory[store]]

(* Lossy JSON projection (docs/dev/units.md rule 8): quantities to magnitude+unit,
   quantity arrays to magnitudes+unit, dates to ISO strings, anything else
   unserializable to its InputForm string. A quantity-shaped head that falls
   through to the InputForm catch-all corrupts the index silently, so every one
   of them needs its own rule here. *)
jsonSanitize[association_Association] := Association @ KeyValueMap[ToString[#1] -> jsonSanitize[#2] &, association]
jsonSanitize[list_List] := jsonSanitize /@ list
jsonSanitize[quantity_Quantity] := <|"Value" -> QuantityMagnitude[quantity], "Unit" -> jsonUnitString[QuantityUnit[quantity]]|>
jsonSanitize[array_QuantityArray] := <|
	"Values" -> QuantityMagnitude[array],
	"Unit" -> jsonUnitString[First[Flatten[{QuantityUnit[array]}], None]]
|>
jsonSanitize[date_DateObject] := DateString[date, "ISODateTime"]
jsonSanitize[bytes_ByteArray] := BaseEncode[bytes]
jsonSanitize[atom : (_String | _Integer | _Real | True | False | Null)] := atom
jsonSanitize[other_] := ToString[other, InputForm]

(* QuantityUnit gives one unit per element for a QuantityArray, so the array rule
   takes the first; the InputForm string keeps a string unit quoted, which is what
   upgradeRecord reads back. *)
jsonUnitString[unit_] := ToString[unit, InputForm]

(* Time-valued options accept a Quantity or a bare number meaning seconds
   (docs/dev/units.md rule 5): toSeconds for arithmetic, toTimeQuantity for
   anything that reaches a record. *)
toSeconds[quantity_Quantity] := QuantityMagnitude[UnitConvert[quantity, "Seconds"]]
toSeconds[seconds_?NumericQ] := seconds

toTimeQuantity[quantity_Quantity] := UnitConvert[quantity, "Seconds"]
toTimeQuantity[seconds_?NumericQ] := Quantity[seconds, "Seconds"]

runCommand[command_String, args___String] :=
	Quiet @ Check[RunProcess[{command, args}, "StandardOutput"], Missing["NotAvailable"]]

SetAttributes[bestOf, HoldFirst]

bestOf[expr_, n_Integer : 5] := Min @ Table[First @ AbsoluteTiming[expr], {n}]
