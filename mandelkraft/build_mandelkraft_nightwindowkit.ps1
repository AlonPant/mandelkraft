# ============================================================
# build_mandelkraft_nightwindowkit.ps1 - MONOLITHE NIGHTWINDOW v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : fenetre de maintenance nocturne : bornes de la fenetre
#        en heures (debut, fin, ex 23 -> 6), test si une heure
#        est dedans (fenetre a cheval sur minuit ou pas),
#        minutes restantes avant fermeture, fenetre invalide
#        refusee.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/night_window.gd    (NightWindow, class_name NightwindowKit)
#   - tests/night_window_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : nightwindow_dedans, nightwindow_restant
# Commande : /nightwindow
# Cles i18n : nightwindow.titre, nightwindow.fenetre, nightwindow.ouverte, nightwindow.fermee
# Ligne TOOL protocolkit/uidocs :
#   nightwindow_dedans(heure) -> teste si une heure est dans la fenetre
#   nightwindow_restant(heure) -> minutes restantes avant fermeture
# COMMANDS cmdkit : nightwindow_dedans, nightwindow_restant ; menu ui : NightWindow
# BRANCHE DISPATCH (agentcorekit) :
#   var nightwindow_path: String = "res://addons/mandelkrafter/ai/core/night_window.gd"
#   if not ResourceLoader.exists(nightwindow_path):
#       nightwindow_path = ""
#   "nightwindow_dedans": if nightwindow_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-nightwindowkit
# title: Mandelkraft - NightWindow v1.4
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
		Write-Host "[NIGHTWINDOWKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[NIGHTWINDOWKIT] ecrit : $RelPath"
}

$core = @'
class_name NightwindowKit
extends RefCounted

# NightWindow : fenetre de maintenance nocturne. Bornes en
# heures pleines (0 a 23). Une fenetre a cheval sur minuit
# (debut > fin, ex 23 -> 6) est supportee. Dedans = heure >=
# debut ou heure < fin pour une fenetre a cheval, sinon debut
# <= heure < fin. Restant = minutes avant fermeture.

var _debut: int = 0
var _fin: int = 0

func _init() -> void:
	pass

func configure(debut: int, fin: int) -> Dictionary:
	if debut < 0 or debut > 23 or fin < 0 or fin > 23:
		return {"ok": false, "resultat": {}, "error": "fenetre invalide : " + str(debut) + "-" + str(fin)}
	if debut == fin:
		return {"ok": false, "resultat": {}, "error": "fenetre vide"}
	_debut = debut
	_fin = fin
	return {"ok": true, "resultat": {"debut": debut, "fin": fin}, "error": ""}

func dedans(heure: int) -> Dictionary:
	if heure < 0 or heure > 23:
		return {"ok": false, "resultat": {}, "error": "heure invalide : " + str(heure)}
	var ok: bool = false
	if _debut < _fin:
		ok = heure >= _debut and heure < _fin
	else:
		ok = heure >= _debut or heure < _fin
	return {"ok": true, "resultat": {"heure": heure, "dedans": ok}, "error": ""}

func restant(heure: int) -> Dictionary:
	if heure < 0 or heure > 23:
		return {"ok": false, "resultat": {}, "error": "heure invalide : " + str(heure)}
	var heures: int = 0
	if _debut < _fin:
		if heure < _debut or heure >= _fin:
			heures = 0
		else:
			heures = _fin - heure
	else:
		if heure >= _debut:
			heures = 24 - heure + _fin
		elif heure < _fin:
			heures = _fin - heure
		else:
			heures = 0
	return {"ok": true, "resultat": {"heures_restantes": heures, "minutes_restantes": heures * 60}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["configure(debut: int, fin: int) -> Dictionary", "dedans(heure: int) -> Dictionary", "restant(heure: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "nightwindowkit", "version": "1.3", "classe": "NightwindowKit", "fichiers": ["addons/mandelkrafter/ai/core/night_window.gd", "tests/night_window_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: NightwindowKit = NightwindowKit.new()
	k.configure(22, 6)
	var k2: NightwindowKit = NightwindowKit.new()
	k2.configure(8, 12)
	resultats.append({"nom": "fenetre_simple", "ok": not bool(k2.dedans(14).get("resultat", {}).get("dedans", true))})
	resultats.append({"nom": "cheval_minuit", "ok": bool(k.dedans(23).get("resultat", {}).get("dedans", false)) and bool(k.dedans(3).get("resultat", {}).get("dedans", false))})
	resultats.append({"nom": "borne_debut", "ok": bool(k.dedans(22).get("resultat", {}).get("dedans", false))})
	resultats.append({"nom": "borne_fin", "ok": not bool(k.dedans(6).get("resultat", {}).get("dedans", true))})
	resultats.append({"nom": "restant", "ok": int(k.restant(23).get("resultat", {}).get("heures_restantes", 0)) == 7})
	resultats.append({"nom": "heures_self", "ok": int(k.restant(2).get("resultat", {}).get("heures_restantes", 0)) == 4})
	resultats.append({"nom": "fenetre_invalide", "ok": not bool(k.configure(25, 6).get("ok", true)) and not bool(k.configure(9, 9).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour NightWindow (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var r: Object = load("res://addons/mandelkrafter/ai/core/night_window.gd").new()
	r.configure(22, 6)
	return r

func _verifier_fenetre_simple() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/night_window.gd").new()
	r.configure(8, 12)
	var v: Dictionary = r.dedans(14)
	return not bool(v.get("resultat", {}).get("dedans", true))

func _verifier_cheval_minuit() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.dedans(23)
	var b: Dictionary = r.dedans(3)
	return bool(a.get("resultat", {}).get("dedans", false)) and bool(b.get("resultat", {}).get("dedans", false))

func _verifier_borne_debut() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.dedans(22)
	return bool(v.get("resultat", {}).get("dedans", false))

func _verifier_borne_fin() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.dedans(6)
	return not bool(v.get("resultat", {}).get("dedans", true))

func _verifier_restant() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.restant(23)
	return int(v.get("resultat", {}).get("heures_restantes", 0)) == 7

func _verifier_fenetre_invalide() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/night_window.gd").new()
	var a: Dictionary = r.configure(25, 6)
	var b: Dictionary = r.configure(9, 9)
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_heures_self() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.restant(2)
	return int(v.get("resultat", {}).get("heures_restantes", 0)) == 4

func _verifier_self_test() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/night_window.gd").new()
	r.configure(22, 6)
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["fenetre_simple", _verifier_fenetre_simple],
		["cheval_minuit", _verifier_cheval_minuit],
		["borne_debut", _verifier_borne_debut],
		["borne_fin", _verifier_borne_fin],
		["restant", _verifier_restant],
		["fenetre_invalide", _verifier_fenetre_invalide],
		["heures_self", _verifier_heures_self],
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
	print("nightwindow_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/night_window.gd" $core
Write-FileUtf8 "tests/night_window_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/night_window.gd", "tests/night_window_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[NIGHTWINDOWKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[NIGHTWINDOWKIT] termine."
