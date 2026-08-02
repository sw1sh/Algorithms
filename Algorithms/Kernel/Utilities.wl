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

(* Lossy JSON projection: quantities to magnitude+unit, dates to ISO strings,
   anything else unserializable to its InputForm string. *)
jsonSanitize[association_Association] := Association @ KeyValueMap[ToString[#1] -> jsonSanitize[#2] &, association]
jsonSanitize[list_List] := jsonSanitize /@ list
jsonSanitize[quantity_Quantity] := <|"Value" -> QuantityMagnitude[quantity], "Unit" -> ToString[QuantityUnit[quantity], InputForm]|>
jsonSanitize[date_DateObject] := DateString[date, "ISODateTime"]
jsonSanitize[bytes_ByteArray] := BaseEncode[bytes]
jsonSanitize[atom : (_String | _Integer | _Real | True | False | Null)] := atom
jsonSanitize[other_] := ToString[other, InputForm]

runCommand[command_String, args___String] :=
	Quiet @ Check[RunProcess[{command, args}, "StandardOutput"], Missing["NotAvailable"]]

SetAttributes[bestOf, HoldFirst]

bestOf[expr_, n_Integer : 5] := Min @ Table[First @ AbsoluteTiming[expr], {n}]
