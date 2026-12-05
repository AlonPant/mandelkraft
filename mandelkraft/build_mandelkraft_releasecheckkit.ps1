# ============================================================
# build_mandelkraft_releasecheckkit.ps1 - MONOLITHE RELEASECHECK v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : liste de controle de release : points a valider avec
#        statut (en_attente, ok, ko), verdict global (pret si
#        tous ok), point obligatoire en ko bloque la release,
#        plafond de points.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/release_check.gd    (ReleaseCheck, class_name ReleasecheckKit)
#   - tests/release_check_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : releasecheck_point, releasecheck_verdict
# Commande : /releasecheck
# Cles i18n : releasecheck.titre, releasecheck.point, releasecheck.pret, releasecheck.bloque
# Ligne TOOL protocolkit/uidocs :
#   releasecheck_point(nom, obligatoire, ok) -> enregistre un point de controle
#   releasecheck_verdict() -> verdict global de la release
# COMMANDS cmdkit : releasecheck_point, releasecheck_verdict ; menu ui : ReleaseCheck
# BRANCHE DISPATCH (agentcorekit) :
#   var releasecheck_path: String = "res://addons/mandelkrafter/ai/core/release_check.gd"
#   if not ResourceLoader.exists(releasecheck_path):
#       releasecheck_path = ""
#   "releasecheck_point": if releasecheck_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-releasecheckkit
# title: Mandelkraft - ReleaseCheck v1.4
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
		Write-Host "[RELEASECHECKKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[RELEASECHECKKIT] ecrit : $RelPath"
}

$core = @'
class_name ReleasecheckKit
extends RefCounted

# ReleaseCheck : liste de controle de release. Points avec
# statut en_attente / ok / ko et drapeau obligatoire. Verdict
# pret si tous les points sont ok ; bloque si un point
# obligatoire est ko ; en_attente sinon. Plafond de points.

const PLAFOND_POINTS: int = 50

var _points: Dictionary = {}

func _init() -> void:
	pass

func point(nom: String, obligatoire: bool, ok: bool) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if _points.has(nom):
		return {"ok": false, "resultat": {}, "error": "point double : " + nom}
	if _points.size() >= PLAFOND_POINTS:
		return {"ok": false, "resultat": {}, "error": "plafond de points atteint"}
	var statut: String = "en_attente"
	if ok:
		statut = "ok"
	else:
		statut = "ko"
	_points[nom] = {"obligatoire": obligatoire, "statut": statut}
	return {"ok": true, "resultat": {"nom": nom, "statut": statut}, "error": ""}

func verdict() -> Dictionary:
	if _points.size() == 0:
		return {"ok": false, "resultat": {}, "error": "aucun point de controle"}
	var verdict: String = "pret"
	var ko_obligatoire: int = 0
	var en_attente: int = 0
	for nom in _points.keys():
		var p: Dictionary = _points[nom] as Dictionary
		var statut: String = str(p.get("statut", ""))
		if statut == "ko":
			if bool(p.get("obligatoire", false)):
				ko_obligatoire += 1
		elif statut == "en_attente":
			en_attente += 1
	if ko_obligatoire > 0:
		verdict = "bloque"
	elif en_attente > 0:
		verdict = "en_attente"
	return {"ok": true, "resultat": {"verdict": verdict, "ko_obligatoire": ko_obligatoire, "en_attente": en_attente}, "error": ""}

func liste() -> Dictionary:
	var non_ok: Array = []
	for nom in _points.keys():
		var p: Dictionary = _points[nom] as Dictionary
		if str(p.get("statut", "")) != "ok":
			non_ok.append(str(nom))
	return {"ok": true, "resultat": {"non_ok": non_ok, "total": _points.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["point(nom: String, obligatoire: bool, ok: bool) -> Dictionary", "verdict() -> Dictionary", "liste() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "releasecheckkit", "version": "1.3", "classe": "ReleasecheckKit", "fichiers": ["addons/mandelkrafter/ai/core/release_check.gd", "tests/release_check_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ReleasecheckKit = ReleasecheckKit.new()
	k.point("tests", true, true)
	k.point("docs", false, true)
	resultats.append({"nom": "verdict_pret", "ok": str(k.verdict().get("resultat", {}).get("verdict", "")) == "pret"})
	var k2: ReleasecheckKit = ReleasecheckKit.new()
	k2.point("tests", true, false)
	resultats.append({"nom": "verdict_bloque", "ok": str(k2.verdict().get("resultat", {}).get("verdict", "")) == "bloque"})
	var k3: ReleasecheckKit = ReleasecheckKit.new()
	k3.point("tests", true, true)
	k3.point("docs", false, false)
	resultats.append({"nom": "verdict_attente", "ok": str(k3.verdict().get("resultat", {}).get("verdict", "")) == "en_attente"})
	resultats.append({"nom": "point_ok", "ok": bool(k.point("signature", true, true).get("ok", false))})
	resultats.append({"nom": "point_ko", "ok": str(k3.liste().get("resultat", {}).get("non_ok", [""])[0]) == "docs"})
	resultats.append({"nom": "invalide", "ok": not bool(k.point("", true, true).get("ok", true))})
	resultats.append({"nom": "double", "ok": not bool(k.point("tests", true, true).get("ok", true))})
	var gros: ReleasecheckKit = ReleasecheckKit.new()
	var i: int = 0
	while i < 50:
		gros.point("p" + str(i), false, true)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.point("de_trop", false, true).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour ReleaseCheck (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/release_check.gd").new()

func _verifier_point_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.point("tests", true, true)
	return bool(v.get("ok", false)) and str(v.get("resultat", {}).get("statut", "")) == "ok"

func _verifier_point_ko() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.point("tests", true, false)
	return str(v.get("resultat", {}).get("statut", "")) == "ko"

func _verifier_verdict_pret() -> bool:
	var r: Object = _fabriquer()
	r.point("tests", true, true)
	r.point("docs", false, true)
	var v: Dictionary = r.verdict()
	return str(v.get("resultat", {}).get("verdict", "")) == "pret"

func _verifier_verdict_bloque() -> bool:
	var r: Object = _fabriquer()
	r.point("tests", true, false)
	var v: Dictionary = r.verdict()
	return str(v.get("resultat", {}).get("verdict", "")) == "bloque"

func _verifier_verdict_attente() -> bool:
	var r: Object = _fabriquer()
	r.point("tests", true, true)
	r.point("docs", false, false)
	var v: Dictionary = r.verdict()
	return str(v.get("resultat", {}).get("verdict", "")) == "en_attente"

func _verifier_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.point("", true, true)
	return not bool(v.get("ok", true))

func _verifier_double() -> bool:
	var r: Object = _fabriquer()
	r.point("tests", true, true)
	var v: Dictionary = r.point("tests", true, true)
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 50:
		r.point("p" + str(i), false, true)
		i += 1
	var v: Dictionary = r.point("de_trop", false, true)
	return not bool(v.get("ok", true))

func _initialize() -> void:
	var tests: Array = [
		["point_ok", _verifier_point_ok],
		["point_ko", _verifier_point_ko],
		["verdict_pret", _verifier_verdict_pret],
		["verdict_bloque", _verifier_verdict_bloque],
		["verdict_attente", _verifier_verdict_attente],
		["invalide", _verifier_invalide],
		["double", _verifier_double],
		["plafond", _verifier_plafond],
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
	print("releasecheck_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/release_check.gd" $core
Write-FileUtf8 "tests/release_check_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/release_check.gd", "tests/release_check_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[RELEASECHECKKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[RELEASECHECKKIT] termine."
