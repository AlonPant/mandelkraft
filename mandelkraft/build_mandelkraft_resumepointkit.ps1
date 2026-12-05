# ============================================================
# build_mandelkraft_resumepointkit.ps1 - MONOLITHE RESUMEPOINT v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : points de reprise d un long travail : enregistre un
#        point (etape, position), liste les points, reprend au
#        dernier point, supprime les points apres une position,
#        plafond de points.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/resume_point.gd    (ResumePoint, class_name ResumepointKit)
#   - tests/resume_point_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : resumepoint_marque, resumepoint_dernier
# Commande : /resumepoint
# Cles i18n : resumepoint.titre, resumepoint.point, resumepoint.reprise, resumepoint.historique
# Ligne TOOL protocolkit/uidocs :
#   resumepoint_marque(etape, position) -> marque un point de reprise
#   resumepoint_dernier() -> dernier point de reprise
# COMMANDS cmdkit : resumepoint_marque, resumepoint_dernier ; menu ui : ResumePoint
# BRANCHE DISPATCH (agentcorekit) :
#   var resumepoint_path: String = "res://addons/mandelkrafter/ai/core/resume_point.gd"
#   if not ResourceLoader.exists(resumepoint_path):
#       resumepoint_path = ""
#   "resumepoint_marque": if resumepoint_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-resumepointkit
# title: Mandelkraft - ResumePoint v1.4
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
		Write-Host "[RESUMEPOINTKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[RESUMEPOINTKIT] ecrit : $RelPath"
}

$core = @'
class_name ResumepointKit
extends RefCounted

# ResumePoint : points de reprise d un long travail. Chaque
# point porte une etape et une position. Le dernier point est
# la reprise par defaut. Les points posterieurs a une position
# peuvent etre supprimes (retour arriere). Plafond de points.

const PLAFOND_POINTS: int = 50

var _points: Array = []

func _init() -> void:
	pass

func marque(etape: String, position: int) -> Dictionary:
	if etape.length() < 1 or etape.length() > 40:
		return {"ok": false, "resultat": {}, "error": "etape invalide : " + etape}
	if position < 0:
		return {"ok": false, "resultat": {}, "error": "position negative : " + str(position)}
	if _points.size() >= PLAFOND_POINTS:
		return {"ok": false, "resultat": {}, "error": "plafond de points atteint"}
	_points.append({"etape": etape, "position": position})
	return {"ok": true, "resultat": {"etape": etape, "position": position}, "error": ""}

func dernier() -> Dictionary:
	if _points.size() == 0:
		return {"ok": false, "resultat": {}, "error": "aucun point"}
	var p: Dictionary = _points[_points.size() - 1] as Dictionary
	return {"ok": true, "resultat": {"etape": str(p.get("etape", "")), "position": int(p.get("position", 0))}, "error": ""}

func liste() -> Dictionary:
	return {"ok": true, "resultat": {"total": _points.size(), "points": _points}, "error": ""}

func supprime_apres(position: int) -> Dictionary:
	if position < 0:
		return {"ok": false, "resultat": {}, "error": "position negative : " + str(position)}
	var gardes: Array = []
	for p in _points:
		if int((p as Dictionary).get("position", 0)) <= position:
			gardes.append(p)
	var supprimes: int = _points.size() - gardes.size()
	_points = gardes
	return {"ok": true, "resultat": {"supprimes": supprimes, "total": _points.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["marque(etape: String, position: int) -> Dictionary", "dernier() -> Dictionary", "liste() -> Dictionary", "supprime_apres(position: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "resumepointkit", "version": "1.3", "classe": "ResumepointKit", "fichiers": ["addons/mandelkrafter/ai/core/resume_point.gd", "tests/resume_point_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ResumepointKit = ResumepointKit.new()
	resultats.append({"nom": "dernier_vide", "ok": not bool(k.dernier().get("ok", true))})
	k.marque("scan", 10)
	k.marque("parse", 40)
	k.marque("write", 90)
	var d: Dictionary = k.dernier()
	resultats.append({"nom": "dernier", "ok": str(d.get("resultat", {}).get("etape", "")) == "write" and int(d.get("resultat", {}).get("position", 0)) == 90})
	resultats.append({"nom": "marque", "ok": int(k.liste().get("resultat", {}).get("total", 0)) == 3})
	var s: Dictionary = k.supprime_apres(40)
	resultats.append({"nom": "supprime_apres", "ok": int(s.get("resultat", {}).get("supprimes", 0)) == 1 and str(k.dernier().get("resultat", {}).get("etape", "")) == "parse"})
	resultats.append({"nom": "position_negative", "ok": not bool(k.marque("x", -1).get("ok", true))})
	resultats.append({"nom": "etape_invalide", "ok": not bool(k.marque("", 5).get("ok", true))})
	var gros: ResumepointKit = ResumepointKit.new()
	var i: int = 0
	while i < 50:
		gros.marque("e" + str(i), i)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.marque("de_trop", 99).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour ResumePoint (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/resume_point.gd").new()

func _verifier_marque() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.marque("scan", 10)
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("position", 0)) == 10

func _verifier_dernier() -> bool:
	var r: Object = _fabriquer()
	r.marque("scan", 10)
	r.marque("parse", 40)
	var v: Dictionary = r.dernier()
	return str(v.get("resultat", {}).get("etape", "")) == "parse"

func _verifier_liste() -> bool:
	var r: Object = _fabriquer()
	r.marque("scan", 10)
	r.marque("parse", 40)
	var v: Dictionary = r.liste()
	return int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_supprime_apres() -> bool:
	var r: Object = _fabriquer()
	r.marque("scan", 10)
	r.marque("parse", 40)
	r.marque("write", 90)
	var v: Dictionary = r.supprime_apres(40)
	return int(v.get("resultat", {}).get("supprimes", 0)) == 1

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 50:
		r.marque("e" + str(i), i)
		i += 1
	var v: Dictionary = r.marque("de_trop", 99)
	return not bool(v.get("ok", true))

func _verifier_position_negative() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.marque("x", -1)
	return not bool(v.get("ok", true))

func _verifier_etape_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.marque("", 5)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["marque", _verifier_marque],
		["dernier", _verifier_dernier],
		["liste", _verifier_liste],
		["supprime_apres", _verifier_supprime_apres],
		["plafond", _verifier_plafond],
		["position_negative", _verifier_position_negative],
		["etape_invalide", _verifier_etape_invalide],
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
	print("resumepoint_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/resume_point.gd" $core
Write-FileUtf8 "tests/resume_point_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/resume_point.gd", "tests/resume_point_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[RESUMEPOINTKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[RESUMEPOINTKIT] termine."
