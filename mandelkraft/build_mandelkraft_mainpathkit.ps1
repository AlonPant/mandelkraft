# ============================================================
# build_mandelkraft_mainpathkit.ps1 - MONOLITHE MAINPATH v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : test du chemin principal : suite d etapes nommees
#        (preparation, action, verification) rejouees dans
#        l ordre, arret au premier echec avec l etape fautive,
#        bilan des etapes passees, plafond d etapes.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/main_path.gd    (MainPath, class_name MainpathKit)
#   - tests/main_path_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : mainpath_joue, mainpath_bilan
# Commande : /mainpath
# Cles i18n : mainpath.titre, mainpath.etape, mainpath.echec, mainpath.bilan
# Ligne TOOL protocolkit/uidocs :
#   mainpath_joue(etapes) -> rejoue les etapes dans l ordre
#   mainpath_bilan() -> bilan du dernier passage
# COMMANDS cmdkit : mainpath_joue, mainpath_bilan ; menu ui : MainPath
# BRANCHE DISPATCH (agentcorekit) :
#   var mainpath_path: String = "res://addons/mandelkrafter/ai/core/main_path.gd"
#   if not ResourceLoader.exists(mainpath_path):
#       mainpath_path = ""
#   "mainpath_joue": if mainpath_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-mainpathkit
# title: Mandelkraft - MainPath v1.4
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
		Write-Host "[MAINPATHKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[MAINPATHKIT] ecrit : $RelPath"
}

$core = @'
class_name MainpathKit
extends RefCounted

# MainPath : test du chemin principal. Chaque etape est
# {"nom": ..., "ok": bool} (le resultat reel serait produit par
# l action testee). Les etapes sont jouees dans l ordre, arret au
# premier echec avec le nom de l etape fautive, bilan compte.

const PLAFOND: int = 50

var _bilan: Dictionary = {}

func _init() -> void:
	pass

func joue(etapes: Array) -> Dictionary:
	if etapes.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucune etape"}
	if etapes.size() > PLAFOND:
		return {"ok": false, "resultat": {}, "error": "plafond d etapes depasse"}
	var passeees: Array = []
	var i: int = 0
	for e in etapes:
		var etape: Dictionary = e as Dictionary
		var nom: String = str(etape.get("nom", ""))
		if nom.length() < 1:
			return {"ok": false, "resultat": {}, "error": "etape sans nom a l index " + str(i)}
		if not bool(etape.get("ok", false)):
			_bilan = {"passeees": passeees.size(), "echec": nom, "total": etapes.size()}
			return {"ok": true, "resultat": {"succes": false, "echec": nom, "passeees": passeees}, "error": ""}
		passeees.append(nom)
		i += 1
	_bilan = {"passeees": passeees.size(), "echec": "", "total": etapes.size()}
	return {"ok": true, "resultat": {"succes": true, "echec": "", "passeees": passeees}, "error": ""}

func bilan() -> Dictionary:
	return {"ok": true, "resultat": _bilan, "error": ""}

func aide() -> Array:
	var methodes: Array = ["joue(etapes: Array) -> Dictionary", "bilan() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "mainpathkit", "version": "1.3", "classe": "MainpathKit", "fichiers": ["addons/mandelkrafter/ai/core/main_path.gd", "tests/main_path_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: MainpathKit = MainpathKit.new()
	var chemin: Array = [{"nom": "preparation", "ok": true}, {"nom": "action", "ok": true}, {"nom": "verification", "ok": true}]
	var v1: Dictionary = k.joue(chemin)
	var r1: Dictionary = v1.get("resultat", {}) as Dictionary
	resultats.append({"nom": "chemin_complet", "ok": bool(r1.get("succes", false)) and int(r1.get("passeees", []).size()) == 3})
	var casse: Array = [{"nom": "preparation", "ok": true}, {"nom": "action", "ok": false}, {"nom": "verification", "ok": false}]
	var v2: Dictionary = k.joue(casse)
	var r2: Dictionary = v2.get("resultat", {}) as Dictionary
	resultats.append({"nom": "echec_au_milieu", "ok": not bool(r2.get("succes", true)) and str(r2.get("echec", "")) == "action"})
	resultats.append({"nom": "arret_premier_echec", "ok": int(r2.get("passeees", []).size()) == 1})
	resultats.append({"nom": "bilan", "ok": int(k.bilan().get("resultat", {}).get("passeees", 9)) == 1 and str(k.bilan().get("resultat", {}).get("echec", "x")) == "action"})
	var sans_nom: Array = [{"ok": true}]
	resultats.append({"nom": "etape_invalide", "ok": not bool(k.joue(sans_nom).get("ok", true))})
	resultats.append({"nom": "etapes_vides", "ok": not bool(k.joue([]).get("ok", true))})
	var gros: Array = []
	for i in range(51):
		gros.append({"nom": "e" + str(i), "ok": true})
	resultats.append({"nom": "plafond", "ok": not bool(k.joue(gros).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour MainPath (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/main_path.gd").new()

func _verifier_chemin_complet() -> bool:
	var r: Object = _fabriquer()
	var chemin: Array = [{"nom": "preparation", "ok": true}, {"nom": "action", "ok": true}, {"nom": "verification", "ok": true}]
	var v: Dictionary = r.joue(chemin)
	return bool(v.get("resultat", {}).get("succes", false))

func _verifier_echec_au_milieu() -> bool:
	var r: Object = _fabriquer()
	var casse: Array = [{"nom": "preparation", "ok": true}, {"nom": "action", "ok": false}, {"nom": "verification", "ok": true}]
	var v: Dictionary = r.joue(casse)
	return str(v.get("resultat", {}).get("echec", "")) == "action"

func _verifier_arret_premier_echec() -> bool:
	var r: Object = _fabriquer()
	var casse: Array = [{"nom": "preparation", "ok": true}, {"nom": "action", "ok": false}, {"nom": "verification", "ok": false}]
	var v: Dictionary = r.joue(casse)
	return int((v.get("resultat", {}).get("passeees", []) as Array).size()) == 1

func _verifier_bilan() -> bool:
	var r: Object = _fabriquer()
	r.joue([{"nom": "a", "ok": true}])
	var b: Dictionary = r.bilan()
	return int(b.get("resultat", {}).get("passeees", 0)) == 1

func _verifier_etape_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue([{"ok": true}])
	return not bool(v.get("ok", true))

func _verifier_etapes_vides() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue([])
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: Array = []
	for i in range(51):
		gros.append({"nom": "e" + str(i), "ok": true})
	var v: Dictionary = r.joue(gros)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["chemin_complet", _verifier_chemin_complet],
		["echec_au_milieu", _verifier_echec_au_milieu],
		["arret_premier_echec", _verifier_arret_premier_echec],
		["bilan", _verifier_bilan],
		["etape_invalide", _verifier_etape_invalide],
		["etapes_vides", _verifier_etapes_vides],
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
	print("mainpath_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/main_path.gd" $core
Write-FileUtf8 "tests/main_path_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/main_path.gd", "tests/main_path_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[MAINPATHKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[MAINPATHKIT] termine."
