# ============================================================
# build_mandelkraft_ndjsonkit.ps1 - MONOLITHE NDJSON v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : lecture et ecriture de NDJSON (une valeur JSON par
#        ligne) : analyse ligne a ligne avec numero de ligne en
#        cas d erreur, serialisation d un tableau de dictionnaires,
#        plafond de lignes.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/ndjson.gd    (Ndjson, class_name NdjsonKit)
#   - tests/ndjson_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : ndjson_lit, ndjson_ecrit
# Commande : /ndjson
# Cles i18n : ndjson.titre, ndjson.lu, ndjson.ecrit, ndjson.erreur_ligne
# Ligne TOOL protocolkit/uidocs :
#   ndjson_lit(texte) -> tableau de dictionnaires (erreur ligne N)
#   ndjson_ecrit(lignes) -> texte NDJSON serialise
# COMMANDS cmdkit : ndjson_lit, ndjson_ecrit ; menu ui : Ndjson
# BRANCHE DISPATCH (agentcorekit) :
#   var ndjson_path: String = "res://addons/mandelkrafter/ai/core/ndjson.gd"
#   if not ResourceLoader.exists(ndjson_path):
#       ndjson_path = ""
#   "ndjson_lit": if ndjson_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-ndjsonkit
# title: Mandelkraft - Ndjson v1.4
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
		Write-Host "[NDJSONKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[NDJSONKIT] ecrit : $RelPath"
}

$core = @'
class_name NdjsonKit
extends RefCounted

# Ndjson : une valeur JSON par ligne. Lecture ligne a ligne avec
# numero de ligne en cas d erreur, lignes vides ignorees,
# serialisation d un tableau de dictionnaires, plafond de lignes.

const PLAFOND_LIGNES: int = 500

func _init() -> void:
	pass

func lit(texte: String) -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	var lignes: PackedStringArray = texte.split("\n")
	var valeurs: Array = []
	var numero: int = 0
	for l in lignes:
		numero += 1
		var ligne: String = l.strip_edges()
		if ligne.length() < 1:
			continue
		var json: JSON = JSON.new()
		var erreur: Error = json.parse(ligne)
		if erreur != OK:
			return {"ok": false, "resultat": {"ligne": numero}, "error": "ligne " + str(numero) + " invalide"}
		valeurs.append(json.get_data())
		if valeurs.size() > PLAFOND_LIGNES:
			return {"ok": false, "resultat": {"ligne": numero}, "error": "plafond de lignes depasse"}
	return {"ok": true, "resultat": {"valeurs": valeurs, "total": valeurs.size()}, "error": ""}

func ecrit(valeurs: Array) -> Dictionary:
	if valeurs.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucune valeur"}
	var lignes: Array = []
	for v in valeurs:
		lignes.append(JSON.stringify(v))
	var texte: String = "\n".join(lignes) + "\n"
	return {"ok": true, "resultat": {"texte": texte, "lignes": lignes.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["lit(texte: String) -> Dictionary", "ecrit(valeurs: Array) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "ndjsonkit", "version": "1.3", "classe": "NdjsonKit", "fichiers": ["addons/mandelkrafter/ai/core/ndjson.gd", "tests/ndjson_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: NdjsonKit = NdjsonKit.new()
	var v1: Dictionary = k.lit("{\"a\": 1}\n{\"a\": 2}\n")
	var r1: Dictionary = v1.get("resultat", {}) as Dictionary
	resultats.append({"nom": "lit_ok", "ok": bool(v1.get("ok", false)) and int(r1.get("total", 0)) == 2})
	var v2: Dictionary = k.lit("{\"a\": 1}\npas du json\n")
	var r2: Dictionary = v2.get("resultat", {}) as Dictionary
	resultats.append({"nom": "ligne_invalide", "ok": not bool(v2.get("ok", true)) and int(r2.get("ligne", 0)) == 2})
	var v3: Dictionary = k.lit("{\"a\": 1}\n\n\n{\"a\": 2}\n")
	resultats.append({"nom": "lignes_vides", "ok": int(v3.get("resultat", {}).get("total", 0)) == 2})
	var v4: Dictionary = k.ecrit([{"a": 1}, {"a": 2}])
	var t4: String = v4.get("resultat", {}).get("texte", "") as String
	resultats.append({"nom": "ecrit_ok", "ok": bool(v4.get("ok", false)) and t4.find("\n") >= 0})
	var ecrit: Dictionary = k.ecrit([{"a": 1}, {"b": [1, 2]}])
	var texte: String = ecrit.get("resultat", {}).get("texte", "") as String
	var _retour: Dictionary = k.lit(texte)
	var valeurs: Array = _retour.get("resultat", {}).get("valeurs", []) as Array
	resultats.append({"nom": "aller_retour", "ok": bool(_retour.get("ok", false)) and int(valeurs.size()) == 2})
	var gros: Array = []
	for i in range(501):
		gros.append({"i": i})
	var v5: Dictionary = k.ecrit(gros)
	var t5: String = v5.get("resultat", {}).get("texte", "") as String
	var v6: Dictionary = k.lit(t5)
	resultats.append({"nom": "plafond", "ok": not bool(v6.get("ok", true))})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.lit("").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour Ndjson (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/ndjson.gd").new()

func _verifier_lit_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("{\"a\": 1}\n{\"a\": 2}\n")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_ligne_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("{\"a\": 1}\npas du json\n")
	return not bool(v.get("ok", true)) and int(v.get("resultat", {}).get("ligne", 0)) == 2

func _verifier_lignes_vides() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("{\"a\": 1}\n\n\n{\"a\": 2}\n")
	return int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_ecrit_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ecrit([{"a": 1}, {"a": 2}])
	var t: String = v.get("resultat", {}).get("texte", "") as String
	return bool(v.get("ok", false)) and t.find("\n") >= 0

func _verifier_aller_retour() -> bool:
	var r: Object = _fabriquer()
	var e: Dictionary = r.ecrit([{"a": 1}, {"b": [1, 2]}])
	var t: String = e.get("resultat", {}).get("texte", "") as String
	var l: Dictionary = r.lit(t)
	return bool(l.get("ok", false)) and int(l.get("resultat", {}).get("total", 0)) == 2

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: String = ""
	for i in range(501):
		gros += "{\"i\": " + str(i) + "}\n"
	var v: Dictionary = r.lit(gros)
	return not bool(v.get("ok", true))

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["lit_ok", _verifier_lit_ok],
		["ligne_invalide", _verifier_ligne_invalide],
		["lignes_vides", _verifier_lignes_vides],
		["ecrit_ok", _verifier_ecrit_ok],
		["aller_retour", _verifier_aller_retour],
		["plafond", _verifier_plafond],
		["texte_vide", _verifier_texte_vide],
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
	print("ndjson_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/ndjson.gd" $core
Write-FileUtf8 "tests/ndjson_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/ndjson.gd", "tests/ndjson_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[NDJSONKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[NDJSONKIT] termine."
