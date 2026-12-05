# ============================================================
# build_mandelkraft_upgradepathkit.ps1 - MONOLITHE UPGRADEPATH v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : chemin de mise a niveau : versions nommees avec etapes
#        de migration, chemin d une version a une autre (liste
#        ordonnee des etapes), saut direct refuse si version
#        intermediaire manquante, version inconnue refusee,
#        plafond de versions.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/upgrade_path.gd    (UpgradePath, class_name UpgradepathKit)
#   - tests/upgrade_path_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : upgradepath_version, upgradepath_chemin
# Commande : /upgradepath
# Cles i18n : upgradepath.titre, upgradepath.version, upgradepath.chemin, upgradepath.saut
# Ligne TOOL protocolkit/uidocs :
#   upgradepath_version(nom, rang, etape) -> declare une version
#   upgradepath_chemin(de, vers) -> etapes ordonnees de de vers vers
# COMMANDS cmdkit : upgradepath_version, upgradepath_chemin ; menu ui : UpgradePath
# BRANCHE DISPATCH (agentcorekit) :
#   var upgradepath_path: String = "res://addons/mandelkrafter/ai/core/upgrade_path.gd"
#   if not ResourceLoader.exists(upgradepath_path):
#       upgradepath_path = ""
#   "upgradepath_version": if upgradepath_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-upgradepathkit
# title: Mandelkraft - UpgradePath v1.4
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
		Write-Host "[UPGRADEPATHKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[UPGRADEPATHKIT] ecrit : $RelPath"
}

$core = @'
class_name UpgradepathKit
extends RefCounted

# UpgradePath : chemin de mise a niveau. Versions nommees avec
# rang croissant et etape de migration ; le chemin de de vers
# vers liste les etapes des versions intermediaires ; un saut
# (version intermediaire absente) est refuse ; descendre n a
# pas de chemin. Plafond de versions.

const PLAFOND_VERSIONS: int = 20

var _versions: Dictionary = {}

func _init() -> void:
	pass

func version(nom: String, rang: int, etape: String) -> Dictionary:
	if nom.length() < 1 or nom.length() > 20:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if etape.length() < 1 or etape.length() > 100:
		return {"ok": false, "resultat": {}, "error": "etape invalide"}
	if _versions.has(nom):
		return {"ok": false, "resultat": {}, "error": "version double : " + nom}
	if _versions.size() >= PLAFOND_VERSIONS:
		return {"ok": false, "resultat": {}, "error": "plafond de versions atteint"}
	for v in _versions.keys():
		if int((_versions[v] as Dictionary).get("rang", 0)) == rang:
			return {"ok": false, "resultat": {}, "error": "rang deja pris : " + str(rang)}
	_versions[nom] = {"rang": rang, "etape": etape}
	return {"ok": true, "resultat": {"nom": nom, "rang": rang}, "error": ""}

func chemin(de: String, vers: String) -> Dictionary:
	if not _versions.has(de):
		return {"ok": false, "resultat": {}, "error": "version inconnue : " + de}
	if not _versions.has(vers):
		return {"ok": false, "resultat": {}, "error": "version inconnue : " + vers}
	var rang_de: int = int((_versions[de] as Dictionary).get("rang", 0))
	var rang_vers: int = int((_versions[vers] as Dictionary).get("rang", 0))
	if rang_vers <= rang_de:
		return {"ok": false, "resultat": {}, "error": "pas de chemin descendant"}
	var etapes: Array = []
	var rangs: Array = []
	var r: int = rang_de + 1
	while r <= rang_vers:
		rangs.append(r)
		r += 1
	for rang in rangs:
		var trouve: bool = false
		for nom in _versions.keys():
			var v: Dictionary = _versions[nom] as Dictionary
			if int(v.get("rang", 0)) == int(rang):
				etapes.append(str(nom) + " : " + str(v.get("etape", "")))
				trouve = true
		if not trouve:
			return {"ok": false, "resultat": {}, "error": "saut refuse : rang manquant " + str(rang)}
	return {"ok": true, "resultat": {"de": de, "vers": vers, "etapes": etapes}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["version(nom: String, rang: int, etape: String) -> Dictionary", "chemin(de: String, vers: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "upgradepathkit", "version": "1.3", "classe": "UpgradepathKit", "fichiers": ["addons/mandelkrafter/ai/core/upgrade_path.gd", "tests/upgrade_path_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: UpgradepathKit = UpgradepathKit.new()
	k.version("v1", 1, "base installee")
	var k_test: UpgradepathKit = UpgradepathKit.new()
	resultats.append({"nom": "version", "ok": bool(k_test.version("v1", 1, "base installee").get("ok", false))})
	k.version("v2", 2, "migration des donnees")
	k.version("v3", 3, "nouveau format")
	var c1: Dictionary = k.chemin("v1", "v2")
	resultats.append({"nom": "chemin_simple", "ok": (c1.get("resultat", {}).get("etapes", []) as Array).size() == 1})
	var c2: Dictionary = k.chemin("v1", "v3")
	resultats.append({"nom": "chemin_multi", "ok": (c2.get("resultat", {}).get("etapes", []) as Array).size() == 2 and str((c2.get("resultat", {}).get("etapes", []) as Array)[0]).begins_with("v2")})
	var k2: UpgradepathKit = UpgradepathKit.new()
	k2.version("v1", 1, "a")
	k2.version("v3", 3, "c")
	resultats.append({"nom": "saut_refuse", "ok": not bool(k2.chemin("v1", "v3").get("ok", true))})
	resultats.append({"nom": "descendant", "ok": not bool(k.chemin("v3", "v1").get("ok", true))})
	resultats.append({"nom": "inconnue", "ok": not bool(k.chemin("v1", "v99").get("ok", true))})
	resultats.append({"nom": "double", "ok": not bool(k.version("v1", 9, "x").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour UpgradePath (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var r: Object = load("res://addons/mandelkrafter/ai/core/upgrade_path.gd").new()
	r.version("v1", 1, "base")
	r.version("v2", 2, "migration")
	r.version("v3", 3, "format")
	return r

func _verifier_version() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/upgrade_path.gd").new()
	var v: Dictionary = r.version("v1", 1, "base")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("rang", 0)) == 1

func _verifier_chemin_simple() -> bool:
	var r: Object = _fabriquer()
	var c: Dictionary = r.chemin("v1", "v2")
	return (c.get("resultat", {}).get("etapes", []) as Array).size() == 1

func _verifier_chemin_multi() -> bool:
	var r: Object = _fabriquer()
	var c: Dictionary = r.chemin("v1", "v3")
	var etapes: Array = c.get("resultat", {}).get("etapes", []) as Array
	return etapes.size() == 2 and str(etapes[0]).begins_with("v2")

func _verifier_saut_refuse() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/upgrade_path.gd").new()
	r.version("v1", 1, "a")
	r.version("v3", 3, "c")
	var v: Dictionary = r.chemin("v1", "v3")
	return not bool(v.get("ok", true))

func _verifier_descendant() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.chemin("v3", "v1")
	return not bool(v.get("ok", true))

func _verifier_inconnue() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.chemin("v1", "v99")
	return not bool(v.get("ok", true))

func _verifier_double() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.version("v1", 9, "x")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["version", _verifier_version],
		["chemin_simple", _verifier_chemin_simple],
		["chemin_multi", _verifier_chemin_multi],
		["saut_refuse", _verifier_saut_refuse],
		["descendant", _verifier_descendant],
		["inconnue", _verifier_inconnue],
		["double", _verifier_double],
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
	print("upgradepath_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/upgrade_path.gd" $core
Write-FileUtf8 "tests/upgrade_path_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/upgrade_path.gd", "tests/upgrade_path_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[UPGRADEPATHKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[UPGRADEPATHKIT] termine."
