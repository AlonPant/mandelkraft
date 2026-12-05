# ============================================================
# build_mandelkraft_readinesskit.ps1 - MONOLITHE READINESS v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : niveau de preparation d une version : criteres avec
#        poids, score pondere 0-100, niveau (rouge / orange /
#        vert) selon des seuils, critere inconnu refuse, plafond
#        de criteres.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/readiness.gd    (Readiness, class_name ReadinessKit)
#   - tests/readiness_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : readiness_critere, readiness_score
# Commande : /readiness
# Cles i18n : readiness.titre, readiness.critere, readiness.score, readiness.niveau
# Ligne TOOL protocolkit/uidocs :
#   readiness_critere(nom, poids, ok) -> declare un critere
#   readiness_score() -> score pondere et niveau
# COMMANDS cmdkit : readiness_critere, readiness_score ; menu ui : Readiness
# BRANCHE DISPATCH (agentcorekit) :
#   var readiness_path: String = "res://addons/mandelkrafter/ai/core/readiness.gd"
#   if not ResourceLoader.exists(readiness_path):
#       readiness_path = ""
#   "readiness_critere": if readiness_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-readinesskit
# title: Mandelkraft - Readiness v1.4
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
		Write-Host "[READINESSKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[READINESSKIT] ecrit : $RelPath"
}

$core = @'
class_name ReadinessKit
extends RefCounted

# Readiness : niveau de preparation. Criteres avec poids
# (1 a 10) et statut ok / ko. Score pondere 0-100 : somme des
# poids des criteres ok sur somme des poids. Niveau vert >= 80,
# orange >= 50, rouge en dessous. Plafond de criteres.

const PLAFOND_CRITERES: int = 30

var _criteres: Dictionary = {}

func _init() -> void:
	pass

func critere(nom: String, poids: int, ok: bool) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if poids < 1 or poids > 10:
		return {"ok": false, "resultat": {}, "error": "poids invalide : " + str(poids)}
	if _criteres.has(nom):
		return {"ok": false, "resultat": {}, "error": "critere double : " + nom}
	if _criteres.size() >= PLAFOND_CRITERES:
		return {"ok": false, "resultat": {}, "error": "plafond de criteres atteint"}
	_criteres[nom] = {"poids": poids, "ok": ok}
	return {"ok": true, "resultat": {"nom": nom}, "error": ""}

func score() -> Dictionary:
	if _criteres.size() == 0:
		return {"ok": false, "resultat": {}, "error": "aucun critere"}
	var total: int = 0
	var obtenu: int = 0
	for nom in _criteres.keys():
		var c: Dictionary = _criteres[nom] as Dictionary
		var poids: int = int(c.get("poids", 0))
		total += poids
		if bool(c.get("ok", false)):
			obtenu += poids
	var s: int = 0
	if total > 0:
		s = int(obtenu * 100 / total)
	var niveau: String = "rouge"
	if s >= 80:
		niveau = "vert"
	elif s >= 50:
		niveau = "orange"
	return {"ok": true, "resultat": {"score": s, "niveau": niveau, "criteres": _criteres.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["critere(nom: String, poids: int, ok: bool) -> Dictionary", "score() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "readinesskit", "version": "1.3", "classe": "ReadinessKit", "fichiers": ["addons/mandelkrafter/ai/core/readiness.gd", "tests/readiness_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ReadinessKit = ReadinessKit.new()
	k.critere("tests", 5, true)
	k.critere("docs", 5, true)
	resultats.append({"nom": "score_pondere", "ok": int(k.score().get("resultat", {}).get("score", 0)) == 100})
	var k2: ReadinessKit = ReadinessKit.new()
	k2.critere("tests", 8, true)
	k2.critere("docs", 2, false)
	resultats.append({"nom": "niveau_vert", "ok": str(k2.score().get("resultat", {}).get("niveau", "")) == "vert" and int(k2.score().get("resultat", {}).get("score", 0)) == 80})
	var k3: ReadinessKit = ReadinessKit.new()
	k3.critere("tests", 5, true)
	k3.critere("docs", 5, false)
	resultats.append({"nom": "niveau_orange", "ok": str(k3.score().get("resultat", {}).get("niveau", "")) == "orange" and int(k3.score().get("resultat", {}).get("score", 0)) == 50})
	var k4: ReadinessKit = ReadinessKit.new()
	k4.critere("tests", 2, false)
	k4.critere("docs", 8, false)
	resultats.append({"nom": "niveau_rouge", "ok": str(k4.score().get("resultat", {}).get("niveau", "")) == "rouge"})
	resultats.append({"nom": "sans_criteres", "ok": not bool(ReadinessKit.new().score().get("ok", true))})
	resultats.append({"nom": "invalide", "ok": not bool(k.critere("x", 0, true).get("ok", true)) and not bool(k.critere("", 5, true).get("ok", true))})
	resultats.append({"nom": "double", "ok": not bool(k.critere("tests", 5, true).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour Readiness (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/readiness.gd").new()

func _verifier_score_pondere() -> bool:
	var r: Object = _fabriquer()
	r.critere("tests", 8, true)
	r.critere("docs", 2, false)
	var v: Dictionary = r.score()
	return int(v.get("resultat", {}).get("score", 0)) == 80

func _verifier_niveau_vert() -> bool:
	var r: Object = _fabriquer()
	r.critere("tests", 5, true)
	var v: Dictionary = r.score()
	return str(v.get("resultat", {}).get("niveau", "")) == "vert"

func _verifier_niveau_orange() -> bool:
	var r: Object = _fabriquer()
	r.critere("a", 1, true)
	r.critere("b", 1, false)
	var v: Dictionary = r.score()
	return str(v.get("resultat", {}).get("niveau", "")) == "orange"

func _verifier_niveau_rouge() -> bool:
	var r: Object = _fabriquer()
	r.critere("a", 1, false)
	var v: Dictionary = r.score()
	return str(v.get("resultat", {}).get("niveau", "")) == "rouge"

func _verifier_sans_criteres() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.score()
	return not bool(v.get("ok", true))

func _verifier_invalide() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.critere("x", 0, true)
	var b: Dictionary = r.critere("", 5, true)
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_double() -> bool:
	var r: Object = _fabriquer()
	r.critere("tests", 5, true)
	var v: Dictionary = r.critere("tests", 5, true)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["score_pondere", _verifier_score_pondere],
		["niveau_vert", _verifier_niveau_vert],
		["niveau_orange", _verifier_niveau_orange],
		["niveau_rouge", _verifier_niveau_rouge],
		["sans_criteres", _verifier_sans_criteres],
		["invalide", _verifier_invalide],
		["double", _verifier_double],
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
	print("readiness_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/readiness.gd" $core
Write-FileUtf8 "tests/readiness_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/readiness.gd", "tests/readiness_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[READINESSKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[READINESSKIT] termine."
