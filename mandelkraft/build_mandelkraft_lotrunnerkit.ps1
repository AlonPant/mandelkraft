# ============================================================
# build_mandelkraft_lotrunnerkit.ps1 - MONOLITHE LOTRUNNER v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : executeur de lots de taches : prend une liste de noms,
#        execute chaque tache via une action injectable, compte
#        les succes et les echecs, arret a la premiere erreur si
#        mode strict, rapport final, plafond de lot.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/lot_runner.gd    (LotRunner, class_name LotrunnerKit)
#   - tests/lot_runner_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : lotrunner_execute, lotrunner_rapport
# Commande : /lotrunner
# Cles i18n : lotrunner.titre, lotrunner.lot, lotrunner.succes, lotrunner.echec
# Ligne TOOL protocolkit/uidocs :
#   lotrunner_execute(lot, strict) -> execute un lot de taches
#   lotrunner_rapport() -> rapport du dernier lot execute
# COMMANDS cmdkit : lotrunner_execute, lotrunner_rapport ; menu ui : LotRunner
# BRANCHE DISPATCH (agentcorekit) :
#   var lotrunner_path: String = "res://addons/mandelkrafter/ai/core/lot_runner.gd"
#   if not ResourceLoader.exists(lotrunner_path):
#       lotrunner_path = ""
#   "lotrunner_execute": if lotrunner_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-lotrunnerkit
# title: Mandelkraft - LotRunner v1.4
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
		Write-Host "[LOTRUNNERKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[LOTRUNNERKIT] ecrit : $RelPath"
}

$core = @'
class_name LotrunnerKit
extends RefCounted

# LotRunner : executeur de lots. Une action injectable (objet
# avec la methode executer(nom) -> bool) traite chaque tache du
# lot. Mode strict : arret a la premiere erreur. Rapport du
# dernier lot : total, succes, echecs, arret.

const PLAFOND_LOT: int = 50

var _rapport: Dictionary = {}

func _init() -> void:
	pass

func execute(lot: Array, action: Object, strict: bool) -> Dictionary:
	if lot.size() < 1:
		return {"ok": false, "resultat": {}, "error": "lot vide"}
	if lot.size() > PLAFOND_LOT:
		return {"ok": false, "resultat": {}, "error": "plafond de lot : " + str(lot.size())}
	if action == null or not action.has_method("executer"):
		return {"ok": false, "resultat": {}, "error": "action injectee invalide"}
	var succes: int = 0
	var echecs: int = 0
	var arret: bool = false
	var i: int = 0
	while i < lot.size():
		var nom: String = str(lot[i])
		var reussi: bool = bool(action.executer(nom))
		if reussi:
			succes += 1
		else:
			echecs += 1
			if strict:
				arret = true
				break
		i += 1
	_rapport = {"total": lot.size(), "succes": succes, "echecs": echecs, "arret": arret}
	return {"ok": true, "resultat": _rapport, "error": ""}

func rapport() -> Dictionary:
	return {"ok": true, "resultat": _rapport, "error": ""}

func aide() -> Array:
	var methodes: Array = ["execute(lot: Array, action: Object, strict: bool) -> Dictionary", "rapport() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "lotrunnerkit", "version": "1.3", "classe": "LotrunnerKit", "fichiers": ["addons/mandelkrafter/ai/core/lot_runner.gd", "tests/lot_runner_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: LotrunnerKit = LotrunnerKit.new()
	var action_tout_ok: LotAction = LotAction.new(true)
	var v1: Dictionary = k.execute(["a", "b", "c"], action_tout_ok, false)
	resultats.append({"nom": "lot_simple", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("succes", 0)) == 3})
	var action_mitige: LotAction = LotAction.new(false)
	var v2: Dictionary = k.execute(["a", "b", "c"], action_mitige, false)
	resultats.append({"nom": "lots_avec_echec", "ok": int(v2.get("resultat", {}).get("succes", 9)) == 2 and int(v2.get("resultat", {}).get("echecs", 9)) == 1})
	var v3: Dictionary = k.execute(["a", "b", "c"], action_mitige, true)
	resultats.append({"nom": "strict_arret", "ok": bool(v3.get("resultat", {}).get("arret", false)) and int(v3.get("resultat", {}).get("succes", 9)) == 1})
	resultats.append({"nom": "rapport", "ok": int(k.rapport().get("resultat", {}).get("echecs", 9)) == 1})
	resultats.append({"nom": "lot_vide", "ok": not bool(k.execute([], action_tout_ok, false).get("ok", true))})
	resultats.append({"nom": "action_injectee", "ok": not bool(k.execute(["a"], null, false).get("ok", true))})
	var gros: Array = []
	var i: int = 0
	while i <= PLAFOND_LOT:
		gros.append("t" + str(i))
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(k.execute(gros, action_tout_ok, false).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}

class LotAction:
	extends RefCounted

	var _mode: bool

	func _init(tout_ok: bool) -> void:
		_mode = tout_ok

	func executer(nom: String) -> bool:
		if _mode:
			return true
		return nom != "b"
'@

$test = @'

extends SceneTree

# Harnais headless pour LotRunner (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/lot_runner.gd").new()

func _verifier_lot_simple() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.execute(["a", "b", "c"], LotActionOk.new(), false)
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("succes", 0)) == 3

func _verifier_lots_avec_echec() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.execute(["a", "b", "c"], LotActionEchecB.new(), false)
	return int(v.get("resultat", {}).get("succes", 9)) == 2 and int(v.get("resultat", {}).get("echecs", 9)) == 1

func _verifier_strict_arret() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.execute(["a", "b", "c"], LotActionEchecB.new(), true)
	return bool(v.get("resultat", {}).get("arret", false)) and int(v.get("resultat", {}).get("succes", 9)) == 1

func _verifier_rapport() -> bool:
	var r: Object = _fabriquer()
	r.execute(["a", "b"], LotActionEchecB.new(), false)
	var v: Dictionary = r.rapport()
	return int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_lot_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.execute([], LotActionOk.new(), false)
	return not bool(v.get("ok", true))

func _verifier_action_injectee() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.execute(["a"], null, false)
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: Array = []
	var i: int = 0
	while i <= 50:
		gros.append("t" + str(i))
		i += 1
	var v: Dictionary = r.execute(gros, LotActionOk.new(), false)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

class LotActionOk:
	extends RefCounted

	var echecs: int = 0
	func executer(nom: String) -> bool:
		return true

class LotActionEchecB:
	extends RefCounted

	func executer(nom: String) -> bool:
		return nom != "b"

func _initialize() -> void:
	var tests: Array = [
		["lot_simple", _verifier_lot_simple],
		["lots_avec_echec", _verifier_lots_avec_echec],
		["strict_arret", _verifier_strict_arret],
		["rapport", _verifier_rapport],
		["lot_vide", _verifier_lot_vide],
		["plafond", _verifier_plafond],
		["action_injectee", _verifier_action_injectee],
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
	print("lotrunner_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/lot_runner.gd" $core
Write-FileUtf8 "tests/lot_runner_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/lot_runner.gd", "tests/lot_runner_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[LOTRUNNERKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[LOTRUNNERKIT] termine."
