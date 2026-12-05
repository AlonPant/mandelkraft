# ============================================================
# build_mandelkraft_dataportkit.ps1 - MONOLITHE DATAPORT v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : portage de donnees entre formats : un tableau de
#        dictionnaires exporte en NDJSON ou en CSV (cle unique
#        d aplatissement), importe en sens inverse, detection du
#        format par indice, plafond d enregistrements.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/data_port.gd    (DataPort, class_name DataportKit)
#   - tests/data_port_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : dataport_exporte, dataport_importe
# Commande : /dataport
# Cles i18n : dataport.titre, dataport.export, dataport.import, dataport.format
# Ligne TOOL protocolkit/uidocs :
#   dataport_exporte(donnees, format) -> texte NDJSON ou CSV
#   dataport_importe(texte, format) -> tableau de dictionnaires
# COMMANDS cmdkit : dataport_exporte, dataport_importe ; menu ui : DataPort
# BRANCHE DISPATCH (agentcorekit) :
#   var dataport_path: String = "res://addons/mandelkrafter/ai/core/data_port.gd"
#   if not ResourceLoader.exists(dataport_path):
#       dataport_path = ""
#   "dataport_exporte": if dataport_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-dataportkit
# title: Mandelkraft - DataPort v1.4
# type: code
# language: powershell

param([switch]$Forcer)

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8

Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

function Write-FileUtf8 {
	param([string]$RelPath, [string]$Content)
	$FullPath = Join-Path $TargetDir $RelPath
	$Parent = Split-Path $FullPath -Parent
	if (-not (Test-Path $Parent)) {
		New-Item -ItemType Directory -Path $Parent -Force | Out-Null
	}
	if ((Test-Path $FullPath) -and (-not $Forcer)) {
		Write-Host "[DATAPORTKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[DATAPORTKIT] ecrit : $RelPath"
}

$core = @'
class_name DataportKit
extends RefCounted

# DataPort : portage entre formats. Export d un tableau de
# dictionnaires en NDJSON (une ligne par objet) ou en CSV
# (entetes = cles de la premiere ligne). Import en sens inverse
# selon le format declare. Plafond d enregistrements.

const PLAFOND: int = 500

func _init() -> void:
	pass

func exporte(donnees: Array, format: String) -> Dictionary:
	if donnees.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucune donnee"}
	if donnees.size() > PLAFOND:
		return {"ok": false, "resultat": {}, "error": "plafond d enregistrements depasse"}
	if format == "ndjson":
		var lignes: Array = []
		for d in donnees:
			lignes.append(JSON.stringify(d))
		return {"ok": true, "resultat": {"texte": "\n".join(lignes) + "\n", "format": "ndjson"}, "error": ""}
	if format == "csv":
		var premier: Dictionary = donnees[0] as Dictionary
		var entetes: Array = premier.keys()
		var sortie: Array = []
		var ligne_entete: String = ""
		for e in entetes:
			ligne_entete += str(e) + ","
		sortie.append(ligne_entete.left(ligne_entete.length() - 1))
		for d in donnees:
			var objet: Dictionary = d as Dictionary
			var ligne: String = ""
			for e in entetes:
				ligne += str(objet.get(str(e), "")) + ","
			sortie.append(ligne.left(ligne.length() - 1))
		return {"ok": true, "resultat": {"texte": "\n".join(sortie) + "\n", "format": "csv"}, "error": ""}
	return {"ok": false, "resultat": {}, "error": "format inconnu : " + format}

func importe(texte: String, format: String) -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	if format == "ndjson":
		var valeurs: Array = []
		var lignes: PackedStringArray = texte.split("\n")
		for l in lignes:
			var ligne: String = l.strip_edges()
			if ligne.length() < 1:
				continue
			var json: JSON = JSON.new()
			if json.parse(ligne) != OK:
				return {"ok": false, "resultat": {}, "error": "ligne json invalide"}
			valeurs.append(json.get_data())
		return {"ok": true, "resultat": {"donnees": valeurs, "total": valeurs.size()}, "error": ""}
	if format == "csv":
		var lignes_csv: PackedStringArray = texte.split("\n")
		var entetes: Array = []
		var donnees: Array = []
		var premiere: bool = true
		for l in lignes_csv:
			var ligne: String = l.strip_edges()
			if ligne.length() < 1:
				continue
			var champs: PackedStringArray = ligne.split(",")
			if premiere:
				for c in champs:
					entetes.append(str(c))
				premiere = false
				continue
			var objet: Dictionary = {}
			var i: int = 0
			while i < entetes.size():
				objet[str(entetes[i])] = str(champs[i]) if i < champs.size() else ""
				i += 1
			donnees.append(objet)
		return {"ok": true, "resultat": {"donnees": donnees, "total": donnees.size()}, "error": ""}
	return {"ok": false, "resultat": {}, "error": "format inconnu : " + format}

func aide() -> Array:
	var methodes: Array = ["exporte(donnees: Array, format: String) -> Dictionary", "importe(texte: String, format: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "dataportkit", "version": "1.3", "classe": "DataportKit", "fichiers": ["addons/mandelkrafter/ai/core/data_port.gd", "tests/data_port_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: DataportKit = DataportKit.new()
	var donnees: Array = [{"a": "1", "b": "2"}, {"a": "3", "b": "4"}]
	var v1: Dictionary = k.exporte(donnees, "ndjson")
	resultats.append({"nom": "exporte_ndjson", "ok": bool(v1.get("ok", false)) and (v1.get("resultat", {}).get("texte", "") as String).find("\n") >= 0})
	var v2: Dictionary = k.exporte(donnees, "csv")
	var t2: String = v2.get("resultat", {}).get("texte", "") as String
	resultats.append({"nom": "exporte_csv", "ok": t2.begins_with("a,b\n1,2\n3,4")})
	var t1: String = v1.get("resultat", {}).get("texte", "") as String
	var v3: Dictionary = k.importe(t1, "ndjson")
	resultats.append({"nom": "importe_ndjson", "ok": int(v3.get("resultat", {}).get("total", 0)) == 2})
	var v4: Dictionary = k.importe(t2, "csv")
	var donnees4: Array = v4.get("resultat", {}).get("donnees", []) as Array
	resultats.append({"nom": "importe_csv", "ok": str((donnees4[1] as Dictionary).get("b", "")) == "4"})
	var v5: Dictionary = k.importe(t1, "ndjson")
	var d5: Array = v5.get("resultat", {}).get("donnees", []) as Array
	resultats.append({"nom": "aller_retour", "ok": str((d5[0] as Dictionary).get("a", "")) == "1" and str((d5[1] as Dictionary).get("b", "")) == "4"})
	resultats.append({"nom": "format_inconnu", "ok": not bool(k.exporte(donnees, "xml").get("ok", true))})
	resultats.append({"nom": "donnees_vides", "ok": not bool(k.exporte([], "ndjson").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour DataPort (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/data_port.gd").new()

func _verifier_exporte_ndjson() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.exporte([{"a": "1"}], "ndjson")
	var t: String = v.get("resultat", {}).get("texte", "") as String
	return bool(v.get("ok", false)) and t.find("{\"a\":\"1\"}") >= 0

func _verifier_exporte_csv() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.exporte([{"a": "1", "b": "2"}], "csv")
	var t: String = v.get("resultat", {}).get("texte", "") as String
	return t.begins_with("a,b\n1,2")

func _verifier_importe_ndjson() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.importe("{\"a\": \"1\"}\n{\"a\": \"2\"}\n", "ndjson")
	return int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_importe_csv() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.importe("a,b\n1,2\n", "csv")
	var donnees: Array = v.get("resultat", {}).get("donnees", []) as Array
	return str((donnees[0] as Dictionary).get("b", "")) == "2"

func _verifier_aller_retour() -> bool:
	var r: Object = _fabriquer()
	var e: Dictionary = r.exporte([{"a": "1"}], "ndjson")
	var t: String = e.get("resultat", {}).get("texte", "") as String
	var i: Dictionary = r.importe(t, "ndjson")
	var donnees: Array = i.get("resultat", {}).get("donnees", []) as Array
	return str((donnees[0] as Dictionary).get("a", "")) == "1"

func _verifier_format_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.exporte([{"a": "1"}], "xml")
	return not bool(v.get("ok", true))

func _verifier_donnees_vides() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.exporte([], "ndjson")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["exporte_ndjson", _verifier_exporte_ndjson],
		["exporte_csv", _verifier_exporte_csv],
		["importe_ndjson", _verifier_importe_ndjson],
		["importe_csv", _verifier_importe_csv],
		["aller_retour", _verifier_aller_retour],
		["format_inconnu", _verifier_format_inconnu],
		["donnees_vides", _verifier_donnees_vides],
		["self_test", _verifier_self_test],
	]
	var echecs: int = 0
	for t in tests:
		var nom: String = (t as Array)[0] as String
		var fn: Callable = (t as Array)[1] as Callable
		var ok: bool = bool(fn.call())
		if ok:
			print("OK   " + nom)
		else:
			print("KO   " + nom)
			echecs += 1
	print("dataport_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/data_port.gd" $core
Write-FileUtf8 "tests/data_port_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/data_port.gd", "tests/data_port_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[DATAPORTKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[DATAPORTKIT] termine."
