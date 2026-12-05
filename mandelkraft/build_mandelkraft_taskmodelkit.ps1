# ============================================================
# build_mandelkraft_taskmodelkit.ps1 - MONOLITHE TASKMODEL v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : choix du modele par tache : table de routage declaree
#        (type de tache -> modele local avec repli), repli en
#        cas d'indisponibilite, journal des choix plafonne.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/task_model.gd      (TaskModel, class_name TaskModelKit)
#   - tests/task_model_test.gd   (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : taskmodel_route, taskmodel_set
# Commande : /taskmodel
# Cles i18n : taskmodel.titre, taskmodel.set_ok, taskmodel.repli, taskmodel.journal
# Ligne TOOL protocolkit/uidocs :
#   taskmodel_set(type, modele, repli) -> declare la route d'un type de tache
#   taskmodel_route(type, disponibles) -> modele choisi avec repli si besoin
# COMMANDS cmdkit : taskmodel_route, taskmodel_set ; menu ui : TaskModel
# BRANCHE DISPATCH (agentcorekit) :
#   var taskmodel_path: String = "res://addons/mandelkrafter/ai/core/task_model.gd"
#   if not ResourceLoader.exists(taskmodel_path):
#       taskmodel_path = ""
#   "taskmodel_route": if taskmodel_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-taskmodelkit
# title: Mandelkraft - TaskModel v1.4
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
		Write-Host "[TASKMODELKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[TASKMODELKIT] ecrit : $RelPath"
}

$core = @'
class_name TaskModelKit
extends RefCounted

# TaskModel : routage des taches vers les modeles locaux. Une
# table declaree (type de tache -> modele prefere + repli) ; a
# chaque routage, le modele prefere est choisi s'il est
# disponible, sinon le repli ; journal des choix plafonne.

const PLAFOND_TYPES: int = 32
const PLAFOND_JOURNAL: int = 100

var _table: Dictionary = {}
var _journal: Array = []

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func set_route(type: String, modele: String, repli: String) -> Dictionary:
	if not _est_nom_valide(type) or not _est_nom_valide(modele) or not _est_nom_valide(repli):
		return {"ok": false, "resultat": {}, "error": "identifiants invalides"}
	if _table.size() >= PLAFOND_TYPES and not _table.has(type):
		return {"ok": false, "resultat": {}, "error": "plafond de types atteint"}
	_table[type] = {"modele": modele, "repli": repli}
	return {"ok": true, "resultat": {"type": type, "modele": modele, "repli": repli}, "error": ""}

func route(type: String, disponibles: Array) -> Dictionary:
	if not _table.has(type):
		return {"ok": false, "resultat": {}, "error": "type sans route : " + type}
	var t: Dictionary = _table[type] as Dictionary
	var prefere: String = t.get("modele", "") as String
	var repli: String = t.get("repli", "") as String
	var choix: String = ""
	var repli_utilise: bool = false
	if disponibles.has(prefere):
		choix = prefere
	elif disponibles.has(repli):
		choix = repli
		repli_utilise = true
	else:
		return {"ok": false, "resultat": {}, "error": "ni modele ni repli disponibles"}
	_journal.append({"type": type, "choix": choix, "repli": repli_utilise})
	while _journal.size() > PLAFOND_JOURNAL:
		_journal.pop_front()
	return {"ok": true, "resultat": {"choix": choix, "repli_utilise": repli_utilise}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["set_route(type: String, modele: String, repli: String) -> Dictionary", "route(type: String, disponibles: Array) -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "taskmodelkit", "version": "1.3", "classe": "TaskModelKit", "fichiers": ["addons/mandelkrafter/ai/core/task_model.gd", "tests/task_model_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var t: TaskModelKit = TaskModelKit.new()
	var v1: Dictionary = t.set_route("resume", "mini", "nano")
	resultats.append({"nom": "set_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = t.set_route("x invalide", "mini", "nano")
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = t.route("inconnu", ["mini"])
	resultats.append({"nom": "type_inconnu_refuse", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = t.route("resume", ["mini", "nano"])
	var v4_res: Dictionary = v4.get("resultat", {}) as Dictionary
	resultats.append({"nom": "route_directe", "ok": (v4_res.get("choix", "") as String) == "mini" and not bool(v4_res.get("repli_utilise", true))})
	var v5: Dictionary = t.route("resume", ["nano"])
	var v5_res: Dictionary = v5.get("resultat", {}) as Dictionary
	resultats.append({"nom": "route_repli", "ok": (v5_res.get("choix", "") as String) == "nano" and bool(v5_res.get("repli_utilise", false))})
	var v6: Dictionary = t.route("resume", ["autre"])
	resultats.append({"nom": "rien_disponible_refuse", "ok": not bool(v6.get("ok", true))})
	resultats.append({"nom": "journal_ok", "ok": int(t.journal().get("resultat", {}).get("entrees", 0)) == 2})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour TaskModel (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var t: Object = load("res://addons/mandelkrafter/ai/core/task_model.gd").new()
	t.set_route("resume", "mini", "nano")
	return t

func _verifier_set_ok() -> bool:
	var t: Object = _fabriquer()
	var v: Dictionary = t.set_route("traduction", "mini", "nano")
	return bool(v.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var t: Object = _fabriquer()
	var v: Dictionary = t.set_route("x invalide", "mini", "nano")
	return not bool(v.get("ok", true))

func _verifier_type_inconnu() -> bool:
	var t: Object = _fabriquer()
	var v: Dictionary = t.route("inconnu", ["mini"])
	return not bool(v.get("ok", true))

func _verifier_route_directe() -> bool:
	var t: Object = _fabriquer()
	var v: Dictionary = t.route("resume", ["mini", "nano"])
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("choix", "") as String) == "mini"

func _verifier_route_repli() -> bool:
	var t: Object = _fabriquer()
	var v: Dictionary = t.route("resume", ["nano"])
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("choix", "") as String) == "nano" and bool(res.get("repli_utilise", false))

func _verifier_rien_disponible() -> bool:
	var t: Object = _fabriquer()
	var v: Dictionary = t.route("resume", ["autre"])
	return not bool(v.get("ok", true))

func _verifier_journal() -> bool:
	var t: Object = _fabriquer()
	t.route("resume", ["mini"])
	var v: Dictionary = t.journal()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 1

func _verifier_self_test() -> bool:
	var t: Object = _fabriquer()
	var st: Dictionary = t.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["set_ok", _verifier_set_ok],
		["nom_invalide", _verifier_nom_invalide],
		["type_inconnu", _verifier_type_inconnu],
		["route_directe", _verifier_route_directe],
		["route_repli", _verifier_route_repli],
		["rien_disponible", _verifier_rien_disponible],
		["journal", _verifier_journal],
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
	print("taskmodel_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/task_model.gd" $core
Write-FileUtf8 "tests/task_model_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/task_model.gd", "tests/task_model_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[TASKMODELKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[TASKMODELKIT] termine."
