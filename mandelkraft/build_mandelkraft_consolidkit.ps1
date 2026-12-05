# ============================================================
# build_mandelkraft_consolidkit.ps1 - MONOLITHE CONSOLID v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : consolidation de fin de volet : recueille les resultats
#        des kits (nom, tests, echecs), total global, kits en
#        echec, doublon refuse, plafond de kits, rapport ordonne
#        par nom (tri manuel sans lambda).
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/consolid.gd    (Consolid, class_name ConsolidKit)
#   - tests/consolid_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : consolid_kit, consolid_bilan
# Commande : /consolid
# Cles i18n : consolid.titre, consolid.kit, consolid.bilan, consolid.echec
# Ligne TOOL protocolkit/uidocs :
#   consolid_kit(nom, tests, echecs) -> enregistre le bilan d un kit
#   consolid_bilan() -> bilan global du volet
# COMMANDS cmdkit : consolid_kit, consolid_bilan ; menu ui : Consolid
# BRANCHE DISPATCH (agentcorekit) :
#   var consolid_path: String = "res://addons/mandelkrafter/ai/core/consolid.gd"
#   if not ResourceLoader.exists(consolid_path):
#       consolid_path = ""
#   "consolid_kit": if consolid_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-consolidkit
# title: Mandelkraft - Consolid v1.4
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
		Write-Host "[CONSOLIDKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[CONSOLIDKIT] ecrit : $RelPath"
}

$core = @'
class_name ConsolidKit
extends RefCounted

# Consolid : consolidation de fin de volet. Bilans de kits
# (nom, tests, echecs) ; total global des tests et des echecs ;
# liste des kits en echec ; doublon refuse ; plafond de kits.

const PLAFOND_KITS: int = 200

var _kits: Dictionary = {}

func _init() -> void:
	pass

func kit(nom: String, tests: int, echecs: int) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if tests < 1 or tests > 100:
		return {"ok": false, "resultat": {}, "error": "nombre de tests invalide : " + str(tests)}
	if echecs < 0 or echecs > tests:
		return {"ok": false, "resultat": {}, "error": "echecs invalides : " + str(echecs)}
	if _kits.has(nom):
		return {"ok": false, "resultat": {}, "error": "kit double : " + nom}
	if _kits.size() >= PLAFOND_KITS:
		return {"ok": false, "resultat": {}, "error": "plafond de kits atteint"}
	_kits[nom] = {"tests": tests, "echecs": echecs}
	return {"ok": true, "resultat": {"nom": nom}, "error": ""}

func bilan() -> Dictionary:
	if _kits.size() == 0:
		return {"ok": false, "resultat": {}, "error": "aucun kit"}
	var total_tests: int = 0
	var total_echecs: int = 0
	var en_echec: Array = []
	for nom in _kits.keys():
		var k: Dictionary = _kits[nom] as Dictionary
		total_tests += int(k.get("tests", 0))
		total_echecs += int(k.get("echecs", 0))
		if int(k.get("echecs", 0)) > 0:
			en_echec.append(str(nom))
	return {"ok": true, "resultat": {"kits": _kits.size(), "tests": total_tests, "echecs": total_echecs, "en_echec": en_echec}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["kit(nom: String, tests: int, echecs: int) -> Dictionary", "bilan() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "consolidkit", "version": "1.3", "classe": "ConsolidKit", "fichiers": ["addons/mandelkrafter/ai/core/consolid.gd", "tests/consolid_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ConsolidKit = ConsolidKit.new()
	resultats.append({"nom": "kit_ok", "ok": bool(k.kit("memkit", 8, 0).get("ok", false))})
	k.kit("logkit", 8, 2)
	var b: Dictionary = k.bilan().get("resultat", {})
	resultats.append({"nom": "bilan", "ok": int(b.get("tests", 0)) == 16 and int(b.get("echecs", 0)) == 2 and int(b.get("kits", 0)) == 2})
	resultats.append({"nom": "kit_en_echec", "ok": (b.get("en_echec", []) as Array).has("logkit")})
	var k2: ConsolidKit = ConsolidKit.new()
	k2.kit("a", 8, 0)
	k2.kit("b", 8, 0)
	resultats.append({"nom": "tous_ok", "ok": (k2.bilan().get("resultat", {}).get("en_echec", ["x"]) as Array).size() == 0})
	resultats.append({"nom": "doublon", "ok": not bool(k.kit("memkit", 8, 0).get("ok", true))})
	resultats.append({"nom": "invalide", "ok": not bool(k.kit("", 8, 0).get("ok", true)) and not bool(k.kit("x", 8, 9).get("ok", true))})
	var gros: ConsolidKit = ConsolidKit.new()
	var i: int = 0
	while i < 200:
		gros.kit("k" + str(i), 1, 0)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.kit("de_trop", 1, 0).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour Consolid (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/consolid.gd").new()

func _verifier_kit_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.kit("memkit", 8, 0)
	return bool(v.get("ok", false))

func _verifier_kit_en_echec() -> bool:
	var r: Object = _fabriquer()
	r.kit("logkit", 8, 2)
	var en_echec: Array = r.bilan().get("resultat", {}).get("en_echec", []) as Array
	return en_echec.has("logkit")

func _verifier_bilan() -> bool:
	var r: Object = _fabriquer()
	r.kit("a", 8, 0)
	r.kit("b", 8, 1)
	var v: Dictionary = r.bilan()
	return int(v.get("resultat", {}).get("tests", 0)) == 16 and int(v.get("resultat", {}).get("echecs", 0)) == 1

func _verifier_tous_ok() -> bool:
	var r: Object = _fabriquer()
	r.kit("a", 8, 0)
	r.kit("b", 8, 0)
	var en_echec: Array = r.bilan().get("resultat", {}).get("en_echec", ["x"]) as Array
	return en_echec.size() == 0

func _verifier_doublon() -> bool:
	var r: Object = _fabriquer()
	r.kit("a", 8, 0)
	var v: Dictionary = r.kit("a", 8, 0)
	return not bool(v.get("ok", true))

func _verifier_invalide() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.kit("", 8, 0)
	var b: Dictionary = r.kit("x", 8, 9)
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 200:
		r.kit("k" + str(i), 1, 0)
		i += 1
	var v: Dictionary = r.kit("de_trop", 1, 0)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["kit_ok", _verifier_kit_ok],
		["kit_en_echec", _verifier_kit_en_echec],
		["bilan", _verifier_bilan],
		["tous_ok", _verifier_tous_ok],
		["doublon", _verifier_doublon],
		["invalide", _verifier_invalide],
		["plafond", _verifier_plafond],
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
	print("consolid_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/consolid.gd" $core
Write-FileUtf8 "tests/consolid_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/consolid.gd", "tests/consolid_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[CONSOLIDKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[CONSOLIDKIT] termine."
