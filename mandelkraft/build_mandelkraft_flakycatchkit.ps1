# ============================================================
# build_mandelkraft_flakycatchkit.ps1 - MONOLITHE FLAKYCATCH v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : detection de tests fragiles : on rejoue un resultat N
#        fois a partir d une sequence de booleens declaree, on
#        compte les bascules ok/ko, verdict stable (tout pareil)
#        ou fragile (au moins une bascule), plafond de tours.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/flaky_catch.gd    (FlakyCatch, class_name FlakycatchKit)
#   - tests/flaky_catch_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : flakycatch_rejoue, flakycatch_verdict
# Commande : /flakycatch
# Cles i18n : flakycatch.titre, flakycatch.rejoue, flakycatch.fragile, flakycatch.stable
# Ligne TOOL protocolkit/uidocs :
#   flakycatch_rejoue(nom, resultats) -> rejoue et compte les bascules
#   flakycatch_verdict(nom) -> verdict du dernier rejeu (stable, fragile)
# COMMANDS cmdkit : flakycatch_rejoue, flakycatch_verdict ; menu ui : FlakyCatch
# BRANCHE DISPATCH (agentcorekit) :
#   var flakycatch_path: String = "res://addons/mandelkrafter/ai/core/flaky_catch.gd"
#   if not ResourceLoader.exists(flakycatch_path):
#       flakycatch_path = ""
#   "flakycatch_rejoue": if flakycatch_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-flakycatchkit
# title: Mandelkraft - FlakyCatch v1.4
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
		Write-Host "[FLAKYCATCHKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[FLAKYCATCHKIT] ecrit : $RelPath"
}

$core = @'
class_name FlakycatchKit
extends RefCounted

# FlakyCatch : detection de tests fragiles. On rejoue un test N
# fois a partir d une sequence de resultats booleens ; chaque
# changement ok/ko entre deux tours est une bascule. Verdict
# stable si aucune bascule, fragile sinon. Plafond de tours.

const PLAFOND_TOURS: int = 100

var _verdicts: Dictionary = {}

func _init() -> void:
	pass

func rejoue(nom: String, resultats: Array) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if resultats.size() < 1:
		return {"ok": false, "resultat": {}, "error": "sequence vide : " + nom}
	if resultats.size() > PLAFOND_TOURS:
		return {"ok": false, "resultat": {}, "error": "plafond de tours : " + str(resultats.size())}
	var bascules: int = 0
	var i: int = 1
	while i < resultats.size():
		if bool(resultats[i]) != bool(resultats[i - 1]):
			bascules += 1
		i += 1
	var fragile: bool = bascules > 0
	_verdicts[nom] = {"tours": resultats.size(), "bascules": bascules, "fragile": fragile}
	return {"ok": true, "resultat": {"nom": nom, "bascules": bascules, "fragile": fragile, "stable": not fragile}, "error": ""}

func verdict(nom: String) -> Dictionary:
	if not _verdicts.has(nom):
		return {"ok": false, "resultat": {}, "error": "verdict inconnu : " + nom}
	return {"ok": true, "resultat": _verdicts[nom] as Dictionary, "error": ""}

func aide() -> Array:
	var methodes: Array = ["rejoue(nom: String, resultats: Array) -> Dictionary", "verdict(nom: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "flakycatchkit", "version": "1.3", "classe": "FlakycatchKit", "fichiers": ["addons/mandelkrafter/ai/core/flaky_catch.gd", "tests/flaky_catch_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: FlakycatchKit = FlakycatchKit.new()
	var v1: Dictionary = k.rejoue("lecture", [true, true, true])
	resultats.append({"nom": "stable", "ok": bool(v1.get("resultat", {}).get("stable", false)) and int(v1.get("resultat", {}).get("bascules", 9)) == 0})
	var v2: Dictionary = k.rejoue("ecriture", [true, false, true, true])
	resultats.append({"nom": "fragile", "ok": bool(v2.get("resultat", {}).get("fragile", false)) and int(v2.get("resultat", {}).get("bascules", 0)) == 2})
	resultats.append({"nom": "compte_bascules", "ok": int(k.rejoue("purge", [false, true, false, false]).get("resultat", {}).get("bascules", 9)) == 2})
	resultats.append({"nom": "sequence_vide", "ok": not bool(k.rejoue("vide", []).get("ok", true))})
	resultats.append({"nom": "nom_invalide", "ok": not bool(k.rejoue("", [true]).get("ok", true))})
	var gros: Array = []
	var i: int = 0
	while i <= PLAFOND_TOURS:
		gros.append(true)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(k.rejoue("gros", gros).get("ok", true))})
	var v3: Dictionary = k.verdict("ecriture")
	resultats.append({"nom": "verdict", "ok": bool(v3.get("ok", false)) and int(v3.get("resultat", {}).get("tours", 0)) == 4})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour FlakyCatch (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/flaky_catch.gd").new()

func _verifier_stable() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rejoue("lecture", [true, true, true])
	return bool(v.get("resultat", {}).get("stable", false))

func _verifier_fragile() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rejoue("ecriture", [true, false, true])
	return bool(v.get("resultat", {}).get("fragile", false))

func _verifier_compte_bascules() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rejoue("purge", [false, true, false, false])
	return int(v.get("resultat", {}).get("bascules", 0)) == 2

func _verifier_sequence_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rejoue("vide", [])
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: Array = []
	var i: int = 0
	while i <= 100:
		gros.append(true)
		i += 1
	var v: Dictionary = r.rejoue("gros", gros)
	return not bool(v.get("ok", true))

func _verifier_verdict() -> bool:
	var r: Object = _fabriquer()
	r.rejoue("ecriture", [true, false, true, true])
	var v: Dictionary = r.verdict("ecriture")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("tours", 0)) == 4

func _verifier_tour_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rejoue("vide", [])
	return not bool(v.get("ok", true))

func _verifier_nom_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rejoue("", [true])
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["stable", _verifier_stable],
		["fragile", _verifier_fragile],
		["compte_bascules", _verifier_compte_bascules],
		["tour_vide", _verifier_tour_vide],
		["sequence_vide", _verifier_sequence_vide],
		["plafond", _verifier_plafond],
		["verdict", _verifier_verdict],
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
	print("flakycatch_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/flaky_catch.gd" $core
Write-FileUtf8 "tests/flaky_catch_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/flaky_catch.gd", "tests/flaky_catch_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[FLAKYCATCHKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[FLAKYCATCHKIT] termine."
