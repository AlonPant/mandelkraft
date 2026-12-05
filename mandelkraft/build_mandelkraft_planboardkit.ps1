# ============================================================
# build_mandelkraft_planboardkit.ps1 - MONOLITHE PLANBOARD v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : tableau de planification : entrees nommees avec statut
#        (a_faire, en_cours, fait, bloque), changement de statut
#        avec transitions validees, compte par statut, entree
#        inconnue refusee, plafond d entrees.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/plan_board.gd    (PlanBoard, class_name PlanboardKit)
#   - tests/plan_board_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : planboard_ajoute, planboard_statut
# Commande : /planboard
# Cles i18n : planboard.titre, planboard.entree, planboard.statut, planboard.compte
# Ligne TOOL protocolkit/uidocs :
#   planboard_ajoute(nom) -> ajoute une entree a faire
#   planboard_statut(nom, statut) -> change le statut d une entree
# COMMANDS cmdkit : planboard_ajoute, planboard_statut ; menu ui : PlanBoard
# BRANCHE DISPATCH (agentcorekit) :
#   var planboard_path: String = "res://addons/mandelkrafter/ai/core/plan_board.gd"
#   if not ResourceLoader.exists(planboard_path):
#       planboard_path = ""
#   "planboard_ajoute": if planboard_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-planboardkit
# title: Mandelkraft - PlanBoard v1.4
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
		Write-Host "[PLANBOARDKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[PLANBOARDKIT] ecrit : $RelPath"
}

$core = @'
class_name PlanboardKit
extends RefCounted

# PlanBoard : tableau de planification. Entrees nommees avec
# statut parmi a_faire, en_cours, fait, bloque. Transitions
# validees : a_faire -> en_cours, en_cours -> fait ou bloque,
# bloque -> en_cours. Toute autre transition est refusee.
# Compte par statut, plafond d entrees.

const PLAFOND_ENTREES: int = 100

var _entrees: Dictionary = {}

func _init() -> void:
	pass

func ajoute(nom: String) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if _entrees.has(nom):
		return {"ok": false, "resultat": {}, "error": "entree double : " + nom}
	if _entrees.size() >= PLAFOND_ENTREES:
		return {"ok": false, "resultat": {}, "error": "plafond d entrees atteint"}
	_entrees[nom] = "a_faire"
	return {"ok": true, "resultat": {"nom": nom, "statut": "a_faire"}, "error": ""}

func statut(nom: String, statut: String) -> Dictionary:
	if not _entrees.has(nom):
		return {"ok": false, "resultat": {}, "error": "entree inconnue : " + nom}
	var actuel: String = str(_entrees[nom])
	var valide: bool = false
	if actuel == "a_faire" and statut == "en_cours":
		valide = true
	elif actuel == "en_cours" and (statut == "fait" or statut == "bloque"):
		valide = true
	elif actuel == "bloque" and statut == "en_cours":
		valide = true
	if not valide:
		return {"ok": false, "resultat": {}, "error": "transition invalide : " + actuel + " -> " + statut}
	_entrees[nom] = statut
	return {"ok": true, "resultat": {"nom": nom, "statut": statut}, "error": ""}

func compte() -> Dictionary:
	var a_faire: int = 0
	var en_cours: int = 0
	var fait: int = 0
	var bloque: int = 0
	for nom in _entrees.keys():
		var s: String = str(_entrees[nom])
		if s == "a_faire":
			a_faire += 1
		elif s == "en_cours":
			en_cours += 1
		elif s == "fait":
			fait += 1
		else:
			bloque += 1
	return {"ok": true, "resultat": {"a_faire": a_faire, "en_cours": en_cours, "fait": fait, "bloque": bloque}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(nom: String) -> Dictionary", "statut(nom: String, statut: String) -> Dictionary", "compte() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "planboardkit", "version": "1.3", "classe": "PlanboardKit", "fichiers": ["addons/mandelkrafter/ai/core/plan_board.gd", "tests/plan_board_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: PlanboardKit = PlanboardKit.new()
	k.ajoute("tache_a")
	resultats.append({"nom": "ajoute", "ok": int(k.compte().get("resultat", {}).get("a_faire", 0)) == 1})
	resultats.append({"nom": "transition_valide", "ok": bool(k.statut("tache_a", "en_cours").get("ok", false)) and bool(k.statut("tache_a", "fait").get("ok", false))})
	resultats.append({"nom": "transition_invalide", "ok": not bool(k.statut("tache_a", "en_cours").get("ok", true))})
	k.ajoute("tache_b")
	k.ajoute("tache_c")
	k.statut("tache_b", "en_cours")
	k.statut("tache_b", "bloque")
	k.statut("tache_b", "en_cours")
	var c: Dictionary = k.compte().get("resultat", {})
	resultats.append({"nom": "compte", "ok": int(c.get("fait", 0)) == 1 and int(c.get("en_cours", 0)) == 1 and int(c.get("a_faire", 0)) == 1})
	resultats.append({"nom": "inconnu", "ok": not bool(k.statut("fantome", "en_cours").get("ok", true))})
	resultats.append({"nom": "double", "ok": not bool(k.ajoute("tache_a").get("ok", true))})
	var gros: PlanboardKit = PlanboardKit.new()
	var i: int = 0
	while i < 100:
		gros.ajoute("e" + str(i))
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.ajoute("de_trop").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour PlanBoard (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/plan_board.gd").new()

func _verifier_ajoute() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("tache_a")
	var v: Dictionary = r.compte()
	return int(v.get("resultat", {}).get("a_faire", 0)) == 1

func _verifier_transition_valide() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("tache_a")
	var a: Dictionary = r.statut("tache_a", "en_cours")
	var b: Dictionary = r.statut("tache_a", "fait")
	return bool(a.get("ok", false)) and bool(b.get("ok", false))

func _verifier_transition_invalide() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("tache_a")
	r.statut("tache_a", "fait")
	var v: Dictionary = r.statut("tache_a", "en_cours")
	return not bool(v.get("ok", true))

func _verifier_compte() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a")
	r.ajoute("b")
	r.ajoute("c")
	r.statut("a", "en_cours")
	r.statut("a", "fait")
	var v: Dictionary = r.compte()
	return int(v.get("resultat", {}).get("fait", 0)) == 1 and int(v.get("resultat", {}).get("a_faire", 0)) == 2

func _verifier_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.statut("fantome", "en_cours")
	return not bool(v.get("ok", true))

func _verifier_double() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a")
	var v: Dictionary = r.ajoute("a")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 100:
		r.ajoute("e" + str(i))
		i += 1
	var v: Dictionary = r.ajoute("de_trop")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajoute", _verifier_ajoute],
		["transition_valide", _verifier_transition_valide],
		["transition_invalide", _verifier_transition_invalide],
		["compte", _verifier_compte],
		["inconnu", _verifier_inconnu],
		["double", _verifier_double],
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
	print("planboard_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/plan_board.gd" $core
Write-FileUtf8 "tests/plan_board_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/plan_board.gd", "tests/plan_board_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[PLANBOARDKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[PLANBOARDKIT] termine."
