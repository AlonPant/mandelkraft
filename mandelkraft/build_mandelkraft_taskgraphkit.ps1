# ============================================================
# build_mandelkraft_taskgraphkit.ps1 - MONOLITHE TASKGRAPH v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : graphe de taches avec dependances : taches nommees,
#        dependances entre taches, tri topologique (dependances
#        d abord), detection de cycle, tache inconnue refusee,
#        plafond de taches.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/task_graph.gd    (TaskGraph, class_name TaskgraphKit)
#   - tests/task_graph_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : taskgraph_ajoute, taskgraph_ordre
# Commande : /taskgraph
# Cles i18n : taskgraph.titre, taskgraph.tache, taskgraph.cycle, taskgraph.ordre
# Ligne TOOL protocolkit/uidocs :
#   taskgraph_ajoute(nom, deps) -> declare une tache et ses dependances
#   taskgraph_ordre() -> ordre d execution sans cycle
# COMMANDS cmdkit : taskgraph_ajoute, taskgraph_ordre ; menu ui : TaskGraph
# BRANCHE DISPATCH (agentcorekit) :
#   var taskgraph_path: String = "res://addons/mandelkrafter/ai/core/task_graph.gd"
#   if not ResourceLoader.exists(taskgraph_path):
#       taskgraph_path = ""
#   "taskgraph_ajoute": if taskgraph_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-taskgraphkit
# title: Mandelkraft - TaskGraph v1.4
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
		Write-Host "[TASKGRAPHKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[TASKGRAPHKIT] ecrit : $RelPath"
}

$core = @'
class_name TaskgraphKit
extends RefCounted

# TaskGraph : taches nommees avec dependances. Le tri
# topologique donne un ordre ou chaque tache vient apres ses
# dependances. Un cycle est detecte et refuse. Plafond de
# taches, tache inconnue refusee, doublon refuse.

const PLAFOND_TACHES: int = 50

var _taches: Dictionary = {}

func _init() -> void:
	pass

func ajoute(nom: String, deps: Array) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if _taches.has(nom):
		return {"ok": false, "resultat": {}, "error": "tache double : " + nom}
	if _taches.size() >= PLAFOND_TACHES:
		return {"ok": false, "resultat": {}, "error": "plafond de taches atteint"}
	for d in deps:
		if not _taches.has(str(d)):
			return {"ok": false, "resultat": {}, "error": "tache inconnue : " + str(d)}
	_taches[nom] = deps.duplicate()
	return {"ok": true, "resultat": {"nom": nom, "deps": deps.size()}, "error": ""}

func ordre() -> Dictionary:
	var ordre: Array = []
	var marques: Dictionary = {}
	var en_cours: Dictionary = {}
	var i: int = 0
	while i < _taches.size() + 1:
		for nom in _taches.keys():
			if not marques.has(nom) and not en_cours.has(nom):
				var deps: Array = _taches[nom] as Array
				var pretes: bool = true
				for d in deps:
					if not marques.has(str(d)):
						pretes = false
				if pretes:
					ordre.append(str(nom))
					marques[nom] = true
		i += 1
	if ordre.size() < _taches.size():
		return {"ok": false, "resultat": {}, "error": "cycle detecte"}
	return {"ok": true, "resultat": {"ordre": ordre}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(nom: String, deps: Array) -> Dictionary", "ordre() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "taskgraphkit", "version": "1.3", "classe": "TaskgraphKit", "fichiers": ["addons/mandelkrafter/ai/core/task_graph.gd", "tests/task_graph_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: TaskgraphKit = TaskgraphKit.new()
	resultats.append({"nom": "tache_sans_dep", "ok": bool(k.ajoute("base", []).get("ok", false))})
	k.ajoute("milieu", ["base"])
	k.ajoute("fin", ["milieu"])
	var o: Dictionary = k.ordre().get("resultat", {}).get("ordre", []) as Array
	resultats.append({"nom": "ordre_dependances", "ok": o.find("base") < o.find("milieu") and o.find("milieu") < o.find("fin")})
	resultats.append({"nom": "ordre_complet", "ok": o.size() == 3})
	resultats.append({"nom": "tache_inconnue", "ok": not bool(k.ajoute("x", ["fantome"]).get("ok", true))})
	resultats.append({"nom": "double", "ok": not bool(k.ajoute("base", []).get("ok", true))})
	var c: TaskgraphKit = TaskgraphKit.new()
	c.ajoute("a", [])
	c.ajoute("b", ["a"])
	c.ajoute("c", ["b"])
	c._taches["a"] = ["c"]
	resultats.append({"nom": "cycle", "ok": not bool(c.ordre().get("ok", true))})
	var gros: TaskgraphKit = TaskgraphKit.new()
	gros.ajoute("t0", [])
	var i: int = 1
	while i <= PLAFOND_TACHES:
		gros.ajoute("t" + str(i), [])
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.ajoute("de_trop", []).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour TaskGraph (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/task_graph.gd").new()

func _verifier_tache_sans_dep() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("base", [])
	return bool(v.get("ok", false))

func _verifier_ordre_dependances() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("base", [])
	r.ajoute("milieu", ["base"])
	r.ajoute("fin", ["milieu"])
	var o: Array = r.ordre().get("resultat", {}).get("ordre", []) as Array
	return o.find("base") < o.find("milieu") and o.find("milieu") < o.find("fin")

func _verifier_cycle() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a", [])
	r.ajoute("b", ["a"])
	r.ajoute("c", ["b"])
	r._taches["a"] = ["c"]
	var v: Dictionary = r.ordre()
	return not bool(v.get("ok", true))

func _verifier_tache_inconnue() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("x", ["fantome"])
	return not bool(v.get("ok", true))

func _verifier_double() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("base", [])
	var v: Dictionary = r.ajoute("base", [])
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 50:
		r.ajoute("t" + str(i), [])
		i += 1
	var v: Dictionary = r.ajoute("de_trop", [])
	return not bool(v.get("ok", true))

func _verifier_ordre_complet() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a", [])
	r.ajoute("b", ["a"])
	var o: Array = r.ordre().get("resultat", {}).get("ordre", []) as Array
	return o.size() == 2

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["tache_sans_dep", _verifier_tache_sans_dep],
		["ordre_dependances", _verifier_ordre_dependances],
		["cycle", _verifier_cycle],
		["tache_inconnue", _verifier_tache_inconnue],
		["double", _verifier_double],
		["plafond", _verifier_plafond],
		["ordre_complet", _verifier_ordre_complet],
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
	print("taskgraph_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/task_graph.gd" $core
Write-FileUtf8 "tests/task_graph_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/task_graph.gd", "tests/task_graph_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[TASKGRAPHKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[TASKGRAPHKIT] termine."
