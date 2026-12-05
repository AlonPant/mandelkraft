# ============================================================
# build_mandelkraft_checklistkit.ps1 - MONOLITHE CHECKLIST v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : liste de verification : items nommes, coche / decoche,
#        progression (cochees / total), tout coche, item inconnu
#        refuse, plafond d items.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/checklist.gd    (Checklist, class_name ChecklistKit)
#   - tests/checklist_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : checklist_coche, checklist_progression
# Commande : /checklist
# Cles i18n : checklist.titre, checklist.item, checklist.progression, checklist.termine
# Ligne TOOL protocolkit/uidocs :
#   checklist_coche(item, coche) -> coche ou decoche un item
#   checklist_progression() -> items coches sur total
# COMMANDS cmdkit : checklist_coche, checklist_progression ; menu ui : Checklist
# BRANCHE DISPATCH (agentcorekit) :
#   var checklist_path: String = "res://addons/mandelkrafter/ai/core/checklist.gd"
#   if not ResourceLoader.exists(checklist_path):
#       checklist_path = ""
#   "checklist_coche": if checklist_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-checklistkit
# title: Mandelkraft - Checklist v1.4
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
		Write-Host "[CHECKLISTKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[CHECKLISTKIT] ecrit : $RelPath"
}

$core = @'
class_name ChecklistKit
extends RefCounted

# Checklist : liste de verification. Items nommes ajoutes non
# coches ; coche / decoche ; progression = cochees sur total ;
# tout coche = liste terminee. Item inconnu refuse, plafond.

const PLAFOND_ITEMS: int = 50

var _items: Dictionary = {}

func _init() -> void:
	pass

func ajoute(item: String) -> Dictionary:
	if item.length() < 1 or item.length() > 60:
		return {"ok": false, "resultat": {}, "error": "item invalide : " + item}
	if _items.has(item):
		return {"ok": false, "resultat": {}, "error": "item double : " + item}
	if _items.size() >= PLAFOND_ITEMS:
		return {"ok": false, "resultat": {}, "error": "plafond d items atteint"}
	_items[item] = false
	return {"ok": true, "resultat": {"item": item}, "error": ""}

func coche(item: String, valeur: bool) -> Dictionary:
	if not _items.has(item):
		return {"ok": false, "resultat": {}, "error": "item inconnu : " + item}
	_items[item] = valeur
	return {"ok": true, "resultat": {"item": item, "coche": valeur}, "error": ""}

func progression() -> Dictionary:
	var cochees: int = 0
	for item in _items.keys():
		if bool(_items[item]):
			cochees += 1
	var total: int = _items.size()
	var pourcent: int = 0
	if total > 0:
		pourcent = int(cochees * 100 / total)
	return {"ok": true, "resultat": {"cochees": cochees, "total": total, "pourcent": pourcent, "termine": cochees == total and total > 0}, "error": ""}

func liste() -> Dictionary:
	var non_coches: Array = []
	for item in _items.keys():
		if not bool(_items[item]):
			non_coches.append(str(item))
	return {"ok": true, "resultat": {"non_coches": non_coches}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(item: String) -> Dictionary", "coche(item: String, valeur: bool) -> Dictionary", "progression() -> Dictionary", "liste() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "checklistkit", "version": "1.3", "classe": "ChecklistKit", "fichiers": ["addons/mandelkrafter/ai/core/checklist.gd", "tests/checklist_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ChecklistKit = ChecklistKit.new()
	k.ajoute("a")
	resultats.append({"nom": "ajoute", "ok": int(k.progression().get("resultat", {}).get("total", 0)) == 1})
	k.coche("a", true)
	resultats.append({"nom": "coche", "ok": int(k.progression().get("resultat", {}).get("cochees", 0)) == 1})
	k.coche("a", false)
	resultats.append({"nom": "decoche", "ok": int(k.progression().get("resultat", {}).get("cochees", 9)) == 0})
	k.ajoute("b")
	k.coche("a", true)
	k.coche("b", true)
	resultats.append({"nom": "tout_coche", "ok": bool(k.progression().get("resultat", {}).get("termine", false)) and int(k.progression().get("resultat", {}).get("pourcent", 0)) == 100})
	resultats.append({"nom": "inconnu", "ok": not bool(k.coche("fantome", true).get("ok", true))})
	resultats.append({"nom": "double", "ok": not bool(k.ajoute("a").get("ok", true))})
	var gros: ChecklistKit = ChecklistKit.new()
	var i: int = 0
	while i < 50:
		gros.ajoute("i" + str(i))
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

# Harnais headless pour Checklist (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/checklist.gd").new()

func _verifier_ajoute() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a")
	var v: Dictionary = r.progression()
	return int(v.get("resultat", {}).get("total", 0)) == 1

func _verifier_coche() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a")
	var v: Dictionary = r.coche("a", true)
	return bool(v.get("ok", false)) and bool(v.get("resultat", {}).get("coche", false))

func _verifier_decoche() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a")
	r.coche("a", true)
	r.coche("a", false)
	var v: Dictionary = r.progression()
	return int(v.get("resultat", {}).get("cochees", 9)) == 0

func _verifier_progression() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a")
	r.ajoute("b")
	r.coche("a", true)
	var v: Dictionary = r.progression()
	return int(v.get("resultat", {}).get("pourcent", 0)) == 50

func _verifier_tout_coche() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a")
	r.ajoute("b")
	r.coche("a", true)
	r.coche("b", true)
	var v: Dictionary = r.progression()
	return bool(v.get("resultat", {}).get("termine", false))

func _verifier_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.coche("fantome", true)
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 50:
		r.ajoute("i" + str(i))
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
		["coche", _verifier_coche],
		["decoche", _verifier_decoche],
		["progression", _verifier_progression],
		["tout_coche", _verifier_tout_coche],
		["inconnu", _verifier_inconnu],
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
	print("checklist_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/checklist.gd" $core
Write-FileUtf8 "tests/checklist_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/checklist.gd", "tests/checklist_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[CHECKLISTKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[CHECKLISTKIT] termine."
