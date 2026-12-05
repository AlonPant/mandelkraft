# ============================================================
# build_mandelkraft_loadstepkit.ps1 - MONOLITHE LOADSTEP v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : montee en charge pas a pas : paliers declares (1, 10,
#        50, 100 requetes), chaque palier mesure un cout (unites
#        de travail declarees par le harnais), verdict par palier
#        (cout sous budget), historique des paliers, plafond.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/load_step.gd    (LoadStep, class_name LoadstepKit)
#   - tests/load_step_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : loadstep_palier, loadstep_historique
# Commande : /loadstep
# Cles i18n : loadstep.titre, loadstep.palier, loadstep.budget, loadstep.depasse
# Ligne TOOL protocolkit/uidocs :
#   loadstep_palier(requetes, cout) -> mesure un palier
#   loadstep_historique() -> historique des paliers mesures
# COMMANDS cmdkit : loadstep_palier, loadstep_historique ; menu ui : LoadStep
# BRANCHE DISPATCH (agentcorekit) :
#   var loadstep_path: String = "res://addons/mandelkrafter/ai/core/load_step.gd"
#   if not ResourceLoader.exists(loadstep_path):
#       loadstep_path = ""
#   "loadstep_palier": if loadstep_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-loadstepkit
# title: Mandelkraft - LoadStep v1.4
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
		Write-Host "[LOADSTEPKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[LOADSTEPKIT] ecrit : $RelPath"
}

$core = @'
class_name LoadstepKit
extends RefCounted

# LoadStep : montee en charge pas a pas. Chaque palier declare un
# nombre de requetes et un cout mesure ; le budget est un cout
# maximal par requete. Verdict par palier, historique plafonne.

const PLAFOND_PALIERS: int = 20
const BUDGET_DEFAUT: float = 1.0

var _historique: Array = []
var _budget: float = BUDGET_DEFAUT

func _init(budget: float = BUDGET_DEFAUT) -> void:
	if budget > 0.0:
		_budget = budget

func palier(requetes: int, cout: float) -> Dictionary:
	if requetes < 1 or requetes > 1000000:
		return {"ok": false, "resultat": {}, "error": "nombre de requetes invalide : " + str(requetes)}
	if cout < 0.0:
		return {"ok": false, "resultat": {}, "error": "cout negatif"}
	var par_requete: float = cout / float(requetes)
	var conforme: bool = par_requete <= _budget
	_historique.append({"requetes": requetes, "cout": cout, "par_requete": par_requete, "conforme": conforme})
	while _historique.size() > PLAFOND_PALIERS:
		_historique.pop_front()
	return {"ok": true, "resultat": {"requetes": requetes, "par_requete": par_requete, "conforme": conforme}, "error": ""}

func historique() -> Dictionary:
	return {"ok": true, "resultat": {"paliers": _historique.size(), "lignes": _historique}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["palier(requetes: int, cout: float) -> Dictionary", "historique() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "loadstepkit", "version": "1.3", "classe": "LoadstepKit", "fichiers": ["addons/mandelkrafter/ai/core/load_step.gd", "tests/load_step_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: LoadstepKit = LoadstepKit.new()
	var v1: Dictionary = k.palier(10, 5.0)
	resultats.append({"nom": "palier_sous_budget", "ok": bool(v1.get("resultat", {}).get("conforme", false))})
	var v2: Dictionary = k.palier(10, 50.0)
	resultats.append({"nom": "palier_depasse", "ok": not bool(v2.get("resultat", {}).get("conforme", true))})
	var s: LoadstepKit = LoadstepKit.new(0.5)
	var v3: Dictionary = s.palier(100, 40.0)
	resultats.append({"nom": "budget_par_requete", "ok": bool(v3.get("resultat", {}).get("conforme", false)) and int(v3.get("resultat", {}).get("par_requete", 0) * 100) == 40})
	resultats.append({"nom": "historique", "ok": int(k.historique().get("resultat", {}).get("paliers", 0)) == 2})
	k.palier(100, 50.0)
	k.palier(1000, 400.0)
	var lignes: Array = k.historique().get("resultat", {}).get("lignes", []) as Array
	var croissants: bool = int((lignes[1] as Dictionary).get("requetes", 0)) < int((lignes[2] as Dictionary).get("requetes", 0)) and int((lignes[2] as Dictionary).get("requetes", 0)) < int((lignes[3] as Dictionary).get("requetes", 0))
	resultats.append({"nom": "paliers_croissants", "ok": croissants})
	resultats.append({"nom": "cout_negatif", "ok": not bool(k.palier(10, -1.0).get("ok", true))})
	var p: LoadstepKit = LoadstepKit.new()
	for i in range(21):
		p.palier(10, 1.0)
	resultats.append({"nom": "plafond", "ok": int(p.historique().get("resultat", {}).get("paliers", 0)) == 20})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour LoadStep (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/load_step.gd").new()

func _verifier_palier_sous_budget() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.palier(10, 5.0)
	return bool(v.get("resultat", {}).get("conforme", false))

func _verifier_palier_depasse() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.palier(10, 50.0)
	return not bool(v.get("resultat", {}).get("conforme", true))

func _verifier_budget_par_requete() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/load_step.gd").new(0.5)
	var v: Dictionary = r.palier(100, 40.0)
	return bool(v.get("resultat", {}).get("conforme", false))

func _verifier_historique() -> bool:
	var r: Object = _fabriquer()
	r.palier(10, 1.0)
	var v: Dictionary = r.historique()
	return int(v.get("resultat", {}).get("paliers", 0)) == 1

func _verifier_paliers_croissants() -> bool:
	var r: Object = _fabriquer()
	r.palier(1, 1.0)
	r.palier(10, 1.0)
	r.palier(100, 1.0)
	var lignes: Array = r.historique().get("resultat", {}).get("lignes", []) as Array
	return int((lignes[0] as Dictionary).get("requetes", 0)) == 1 and int((lignes[2] as Dictionary).get("requetes", 0)) == 100

func _verifier_cout_negatif() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.palier(10, -1.0)
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	for i in range(21):
		r.palier(10, 1.0)
	var v: Dictionary = r.historique()
	return int(v.get("resultat", {}).get("paliers", 0)) == 20

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["palier_sous_budget", _verifier_palier_sous_budget],
		["palier_depasse", _verifier_palier_depasse],
		["budget_par_requete", _verifier_budget_par_requete],
		["historique", _verifier_historique],
		["paliers_croissants", _verifier_paliers_croissants],
		["cout_negatif", _verifier_cout_negatif],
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
	print("loadstep_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/load_step.gd" $core
Write-FileUtf8 "tests/load_step_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/load_step.gd", "tests/load_step_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[LOADSTEPKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[LOADSTEPKIT] termine."
