# ============================================================
# build_mandelkraft_queueschedkit.ps1 - MONOLITHE QUEUESCHED v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : planificateur de file de taches : file FIFO priorisee
#        (priorite 1 = urgente, 2 = normale, 3 = basse), retrait
#        de la tache la plus prioritaire la plus ancienne, taille
#        plafonnee, vidage complet, compte par priorite.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/queue_sched.gd    (QueueSched, class_name QueueschedKit)
#   - tests/queue_sched_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : queuesched_pousse, queuesched_tire
# Commande : /queuesched
# Cles i18n : queuesched.titre, queuesched.file, queuesched.priorite, queuesched.vide
# Ligne TOOL protocolkit/uidocs :
#   queuesched_pousse(nom, priorite) -> ajoute une tache dans la file
#   queuesched_tire() -> retire la tache la plus prioritaire la plus ancienne
# COMMANDS cmdkit : queuesched_pousse, queuesched_tire ; menu ui : QueueSched
# BRANCHE DISPATCH (agentcorekit) :
#   var queuesched_path: String = "res://addons/mandelkrafter/ai/core/queue_sched.gd"
#   if not ResourceLoader.exists(queuesched_path):
#       queuesched_path = ""
#   "queuesched_pousse": if queuesched_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-queueschedkit
# title: Mandelkraft - QueueSched v1.4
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
		Write-Host "[QUEUESCHEDKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[QUEUESCHEDKIT] ecrit : $RelPath"
}

$core = @'
class_name QueueschedKit
extends RefCounted

# QueueSched : file de taches priorisee. Priorite 1 urgente,
# 2 normale, 3 basse. Le tirage sort la tache de plus petite
# priorite, et a priorite egale la plus ancienne. Plafond de
# file, vidage complet, compte par priorite.

const PLAFOND_FILE: int = 100

var _file: Array = []
var _horloge: int = 0

func _init() -> void:
	pass

func pousse(nom: String, priorite: int) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if priorite < 1 or priorite > 3:
		return {"ok": false, "resultat": {}, "error": "priorite invalide : " + str(priorite)}
	if _file.size() >= PLAFOND_FILE:
		return {"ok": false, "resultat": {}, "error": "plafond de file atteint"}
	_horloge += 1
	_file.append({"nom": nom, "priorite": priorite, "rang": _horloge})
	return {"ok": true, "resultat": {"nom": nom, "taille": _file.size()}, "error": ""}

func tire() -> Dictionary:
	if _file.size() == 0:
		return {"ok": false, "resultat": {}, "error": "file vide"}
	var meilleur: int = 0
	var i: int = 1
	while i < _file.size():
		var courant: Dictionary = _file[i] as Dictionary
		var actuel: Dictionary = _file[meilleur] as Dictionary
		if int(courant.get("priorite", 9)) < int(actuel.get("priorite", 0)) or (int(courant.get("priorite", 9)) == int(actuel.get("priorite", 0)) and int(courant.get("rang", 0)) < int(actuel.get("rang", 0))):
			meilleur = i
		i += 1
	var tache: Dictionary = _file[meilleur] as Dictionary
	_file.remove_at(meilleur)
	return {"ok": true, "resultat": {"nom": str(tache.get("nom", "")), "priorite": int(tache.get("priorite", 0))}, "error": ""}

func compte() -> Dictionary:
	var p1: int = 0
	var p2: int = 0
	var p3: int = 0
	for t in _file:
		var pr: int = int((t as Dictionary).get("priorite", 0))
		if pr == 1:
			p1 += 1
		elif pr == 2:
			p2 += 1
		else:
			p3 += 1
	return {"ok": true, "resultat": {"taille": _file.size(), "urgentes": p1, "normales": p2, "basses": p3}, "error": ""}

func vide() -> Dictionary:
	_file.clear()
	return {"ok": true, "resultat": {"taille": 0}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["pousse(nom: String, priorite: int) -> Dictionary", "tire() -> Dictionary", "compte() -> Dictionary", "vide() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "queueschedkit", "version": "1.3", "classe": "QueueschedKit", "fichiers": ["addons/mandelkrafter/ai/core/queue_sched.gd", "tests/queue_sched_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: QueueschedKit = QueueschedKit.new()
	resultats.append({"nom": "vide", "ok": not bool(k.tire().get("ok", true))})
	k.pousse("a", 2)
	k.pousse("b", 1)
	k.pousse("c", 3)
	var t1: Dictionary = k.tire()
	resultats.append({"nom": "priorite", "ok": str(t1.get("resultat", {}).get("nom", "")) == "b"})
	var t2: Dictionary = k.tire()
	resultats.append({"nom": "fifo", "ok": str(t2.get("resultat", {}).get("nom", "")) == "a"})
	k.vide()
	k.pousse("x", 2)
	k.pousse("y", 2)
	k.pousse("z", 2)
	var t3: Dictionary = k.tire()
	resultats.append({"nom": "ordre_meme_priorite", "ok": str(t3.get("resultat", {}).get("nom", "")) == "x"})
	resultats.append({"nom": "priorite_invalide", "ok": not bool(k.pousse("m", 5).get("ok", true))})
	k.vide()
	var i: int = 0
	while i < 100:
		k.pousse("t" + str(i), 2)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(k.pousse("de_trop", 2).get("ok", true))})
	k.vide()
	k.pousse("u", 1)
	k.pousse("v", 3)
	k.pousse("w", 1)
	var c: Dictionary = k.compte().get("resultat", {})
	resultats.append({"nom": "compte", "ok": int(c.get("urgentes", 0)) == 2 and int(c.get("basses", 0)) == 1 and int(c.get("taille", 0)) == 3})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour QueueSched (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/queue_sched.gd").new()

func _verifier_fifo() -> bool:
	var r: Object = _fabriquer()
	r.pousse("a", 2)
	r.pousse("b", 2)
	var v: Dictionary = r.tire()
	return str(v.get("resultat", {}).get("nom", "")) == "a"

func _verifier_priorite() -> bool:
	var r: Object = _fabriquer()
	r.pousse("a", 2)
	r.pousse("b", 1)
	var v: Dictionary = r.tire()
	return str(v.get("resultat", {}).get("nom", "")) == "b"

func _verifier_ordre_meme_priorite() -> bool:
	var r: Object = _fabriquer()
	r.pousse("x", 2)
	r.pousse("y", 2)
	r.pousse("z", 2)
	var v: Dictionary = r.tire()
	return str(v.get("resultat", {}).get("nom", "")) == "x"

func _verifier_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.tire()
	return not bool(v.get("ok", true))

func _verifier_priorite_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.pousse("m", 5)
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 100:
		r.pousse("t" + str(i), 2)
		i += 1
	var v: Dictionary = r.pousse("de_trop", 2)
	return not bool(v.get("ok", true))

func _verifier_compte() -> bool:
	var r: Object = _fabriquer()
	r.pousse("u", 1)
	r.pousse("v", 3)
	var c: Dictionary = r.compte().get("resultat", {})
	return int(c.get("urgentes", 0)) == 1 and int(c.get("basses", 0)) == 1

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["fifo", _verifier_fifo],
		["priorite", _verifier_priorite],
		["ordre_meme_priorite", _verifier_ordre_meme_priorite],
		["vide", _verifier_vide],
		["priorite_invalide", _verifier_priorite_invalide],
		["plafond", _verifier_plafond],
		["compte", _verifier_compte],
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
	print("queuesched_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/queue_sched.gd" $core
Write-FileUtf8 "tests/queue_sched_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/queue_sched.gd", "tests/queue_sched_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[QUEUESCHEDKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[QUEUESCHEDKIT] termine."
