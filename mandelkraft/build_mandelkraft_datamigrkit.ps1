# ============================================================
# build_mandelkraft_datamigrkit.ps1 - MONOLITHE DATAMIGR v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : migration de donnees par etapes declarees : chaque etape
#        transforme un enregistrement (renommage de champ,
#        valeur par defaut, suppression de champ), plan joue
#        enregistrement par enregistrement, bilan par etape.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/data_migr.gd    (DataMigr, class_name DatamigrKit)
#   - tests/data_migr_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : datamigr_joue, datamigr_bilan
# Commande : /datamigr
# Cles i18n : datamigr.titre, datamigr.joue, datamigr.etape, datamigr.bilan
# Ligne TOOL protocolkit/uidocs :
#   datamigr_joue(enregistrements) -> joue le plan de migration
#   datamigr_bilan() -> bilan par etape du dernier passage
# COMMANDS cmdkit : datamigr_joue, datamigr_bilan ; menu ui : DataMigr
# BRANCHE DISPATCH (agentcorekit) :
#   var datamigr_path: String = "res://addons/mandelkrafter/ai/core/data_migr.gd"
#   if not ResourceLoader.exists(datamigr_path):
#       datamigr_path = ""
#   "datamigr_joue": if datamigr_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-datamigrkit
# title: Mandelkraft - DataMigr v1.4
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
		Write-Host "[DATAMIGRKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[DATAMIGRKIT] ecrit : $RelPath"
}

$core = @'
class_name DatamigrKit
extends RefCounted

# DataMigr : migration par etapes declarees. Chaque etape est
# {"action": "renomme"|"defaut"|"supprime", "champ": ..., "vers":
# ..., "valeur": ...}. Le plan joue dans l ordre sur chaque
# enregistrement, bilan comptable par etape.

const PLAFOND: int = 500

var _plan: Array = []
var _bilan: Array = []

func _init(plan: Array = []) -> void:
	for e in plan:
		_plan.append(e as Dictionary)

func _applique_etape(enregistrement: Dictionary, etape: Dictionary) -> Dictionary:
	var action: String = str(etape.get("action", ""))
	var champ: String = str(etape.get("champ", ""))
	var sortie: Dictionary = enregistrement.duplicate(true)
	if action == "renomme":
		if sortie.has(champ):
			sortie[str(etape.get("vers", ""))] = sortie[champ]
			sortie.erase(champ)
	elif action == "defaut":
		if not sortie.has(champ):
			sortie[champ] = etape.get("valeur", "")
	elif action == "supprime":
		sortie.erase(champ)
	return sortie

func joue(enregistrements: Array) -> Dictionary:
	if enregistrements.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucun enregistrement"}
	if _plan.is_empty():
		return {"ok": false, "resultat": {}, "error": "plan vide"}
	if enregistrements.size() > PLAFOND:
		return {"ok": false, "resultat": {}, "error": "plafond d enregistrements depasse"}
	_bilan = []
	var i: int = 0
	for etape in _plan:
		_bilan.append({"etape": i, "action": str((etape as Dictionary).get("action", "")), "passes": enregistrements.size()})
		i += 1
	var sorties: Array = []
	for e in enregistrements:
		var courant: Dictionary = e as Dictionary
		for etape in _plan:
			courant = _applique_etape(courant, etape as Dictionary)
		sorties.append(courant)
	return {"ok": true, "resultat": {"sorties": sorties, "total": sorties.size()}, "error": ""}

func bilan() -> Dictionary:
	return {"ok": true, "resultat": {"etapes": _bilan}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["joue(enregistrements: Array) -> Dictionary", "bilan() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "datamigrkit", "version": "1.3", "classe": "DatamigrKit", "fichiers": ["addons/mandelkrafter/ai/core/data_migr.gd", "tests/data_migr_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var plan: Array = [
		{"action": "renomme", "champ": "nom", "vers": "identite"},
		{"action": "defaut", "champ": "statut", "valeur": "nouveau"},
		{"action": "supprime", "champ": "vieux"}
	]
	var k: DatamigrKit = DatamigrKit.new(plan)
	var v1: Dictionary = k.joue([{"nom": "alice", "vieux": true}])
	var sorties: Array = v1.get("resultat", {}).get("sorties", []) as Array
	var sortie: Dictionary = sorties[0] as Dictionary
	resultats.append({"nom": "renomme_champ", "ok": sortie.has("identite") and not sortie.has("nom")})
	resultats.append({"nom": "valeur_defaut", "ok": str(sortie.get("statut", "")) == "nouveau"})
	resultats.append({"nom": "supprime_champ", "ok": not sortie.has("vieux")})
	var v2: Dictionary = k.joue([{"nom": "a", "vieux": 1}, {"nom": "b", "vieux": 2}])
	resultats.append({"nom": "ordre_etapes", "ok": int(v2.get("resultat", {}).get("total", 0)) == 2 and int((v2.get("resultat", {}).get("sorties", [])[0] as Dictionary).get("vieux", 9)) == 1})
	var sortie2: Dictionary = (v2.get("resultat", {}).get("sorties", [])[1] as Dictionary)
	resultats.append({"nom": "enregistrement_vide", "ok": str(sortie2.get("statut", "")) == "nouveau"})
	resultats.append({"nom": "bilan", "ok": int(k.bilan().get("resultat", {}).get("etapes", []).size()) == 3})
	var vide: DatamigrKit = DatamigrKit.new()
	resultats.append({"nom": "plan_vide", "ok": not bool(vide.joue([{"a": 1}]).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour DataMigr (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var plan: Array = [
		{"action": "renomme", "champ": "nom", "vers": "identite"},
		{"action": "defaut", "champ": "statut", "valeur": "nouveau"},
		{"action": "supprime", "champ": "vieux"}
	]
	return load("res://addons/mandelkrafter/ai/core/data_migr.gd").new(plan)

func _verifier_renomme_champ() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue([{"nom": "alice"}])
	var sorties: Array = v.get("resultat", {}).get("sorties", []) as Array
	var sortie: Dictionary = sorties[0] as Dictionary
	return sortie.has("identite") and not sortie.has("nom")

func _verifier_valeur_defaut() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue([{"nom": "alice"}])
	var sorties: Array = v.get("resultat", {}).get("sorties", []) as Array
	return str((sorties[0] as Dictionary).get("statut", "")) == "nouveau"

func _verifier_supprime_champ() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue([{"nom": "alice", "vieux": 1}])
	var sorties: Array = v.get("resultat", {}).get("sorties", []) as Array
	return not (sorties[0] as Dictionary).has("vieux")

func _verifier_ordre_etapes() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue([{"nom": "a", "vieux": 1}])
	var sorties: Array = v.get("resultat", {}).get("sorties", []) as Array
	var sortie: Dictionary = sorties[0] as Dictionary
	return sortie.has("identite") and str(sortie.get("statut", "")) == "nouveau" and not sortie.has("vieux")

func _verifier_enregistrement_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue([{}])
	var sorties: Array = v.get("resultat", {}).get("sorties", []) as Array
	return str((sorties[0] as Dictionary).get("statut", "")) == "nouveau"

func _verifier_bilan() -> bool:
	var r: Object = _fabriquer()
	r.joue([{"nom": "a"}])
	var b: Dictionary = r.bilan()
	var etapes: Array = b.get("resultat", {}).get("etapes", []) as Array
	return etapes.size() == 3

func _verifier_plan_vide() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/data_migr.gd").new()
	var v: Dictionary = r.joue([{"a": 1}])
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["renomme_champ", _verifier_renomme_champ],
		["valeur_defaut", _verifier_valeur_defaut],
		["supprime_champ", _verifier_supprime_champ],
		["ordre_etapes", _verifier_ordre_etapes],
		["enregistrement_vide", _verifier_enregistrement_vide],
		["bilan", _verifier_bilan],
		["plan_vide", _verifier_plan_vide],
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
	print("datamigr_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/data_migr.gd" $core
Write-FileUtf8 "tests/data_migr_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/data_migr.gd", "tests/data_migr_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[DATAMIGRKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[DATAMIGRKIT] termine."
