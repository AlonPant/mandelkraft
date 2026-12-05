# ============================================================
# build_mandelkraft_allowlistkit.ps1 - MONOLITHE ALLOWLIST v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : liste blanche de noms (commandes, chemins, outils) :
#        ajout, retrait, verification exacte ou par prefixe,
#        plafond d entrees, refus des noms invalides et des
#        doublons.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/allowlist.gd    (AllowList, class_name AllowlistKit)
#   - tests/allowlist_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : allowlist_verifie, allowlist_ajoute
# Commande : /allowlist
# Cles i18n : allowlist.titre, allowlist.autorise, allowlist.refuse, allowlist.plafond
# Ligne TOOL protocolkit/uidocs :
#   allowlist_verifie(nom, prefixe) -> verdict (autorise, motif)
#   allowlist_ajoute(nom) -> ajoute une entree a la liste blanche
# COMMANDS cmdkit : allowlist_verifie, allowlist_ajoute ; menu ui : AllowList
# BRANCHE DISPATCH (agentcorekit) :
#   var allowlist_path: String = "res://addons/mandelkrafter/ai/core/allowlist.gd"
#   if not ResourceLoader.exists(allowlist_path):
#       allowlist_path = ""
#   "allowlist_verifie": if allowlist_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-allowlistkit
# title: Mandelkraft - AllowList v1.4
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
		Write-Host "[ALLOWLISTKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[ALLOWLISTKIT] ecrit : $RelPath"
}

$core = @'
class_name AllowlistKit
extends RefCounted

# AllowList : liste blanche de noms. Verification exacte ou par
# prefixe. Plafond d entrees, noms invalides et doublons refuses.

const PLAFOND: int = 200

var _entrees: Array = []

func _init(entrees: Array = []) -> void:
	for e in entrees:
		ajoute(str(e))

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 64:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_./-]+$")
	return regex.search(nom) != null

func ajoute(nom: String) -> Dictionary:
	if not _est_nom_valide(nom):
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if _entrees.find(nom) >= 0:
		return {"ok": false, "resultat": {}, "error": "deja present : " + nom}
	if _entrees.size() >= PLAFOND:
		return {"ok": false, "resultat": {}, "error": "plafond atteint"}
	_entrees.append(nom)
	return {"ok": true, "resultat": {"taille": _entrees.size()}, "error": ""}

func retire(nom: String) -> Dictionary:
	var i: int = _entrees.find(nom)
	if i < 0:
		return {"ok": false, "resultat": {}, "error": "absent : " + nom}
	_entrees.remove_at(i)
	return {"ok": true, "resultat": {"taille": _entrees.size()}, "error": ""}

func verifie(nom: String, prefixe: bool = false) -> Dictionary:
	if _entrees.find(nom) >= 0:
		return {"ok": true, "resultat": {"autorise": true, "motif": "exact"}, "error": ""}
	if prefixe:
		for e in _entrees:
			if nom.begins_with(str(e)):
				return {"ok": true, "resultat": {"autorise": true, "motif": "prefixe"}, "error": ""}
	return {"ok": true, "resultat": {"autorise": false, "motif": "absent"}, "error": ""}

func entrees() -> Dictionary:
	return {"ok": true, "resultat": {"taille": _entrees.size(), "noms": _entrees}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(nom: String) -> Dictionary", "retire(nom: String) -> Dictionary", "verifie(nom: String, prefixe: bool = false) -> Dictionary", "entrees() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "allowlistkit", "version": "1.3", "classe": "AllowlistKit", "fichiers": ["addons/mandelkrafter/ai/core/allowlist.gd", "tests/allowlist_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var a: AllowlistKit = AllowlistKit.new()
	a.ajoute("git")
	a.ajoute("git/status")
	var v1: Dictionary = a.verifie("git")
	resultats.append({"nom": "ajoute_verifie", "ok": bool(v1.get("resultat", {}).get("autorise", false))})
	var v2: Dictionary = a.verifie("curl")
	resultats.append({"nom": "absent", "ok": not bool(v2.get("resultat", {}).get("autorise", true))})
	var v3: Dictionary = a.verifie("git/push", true)
	resultats.append({"nom": "prefixe", "ok": bool(v3.get("resultat", {}).get("autorise", false)) and (v3.get("resultat", {}).get("motif", "") as String) == "prefixe"})
	var v4: Dictionary = a.retire("git")
	resultats.append({"nom": "retire", "ok": bool(v4.get("ok", false)) and int(v4.get("resultat", {}).get("taille", 9)) == 1})
	var v5: Dictionary = a.ajoute("git/status")
	resultats.append({"nom": "doublon", "ok": not bool(v5.get("ok", true))})
	var v6: Dictionary = a.ajoute("mauvais nom!")
	resultats.append({"nom": "nom_invalide", "ok": not bool(v6.get("ok", true))})
	var p: AllowlistKit = AllowlistKit.new()
	var plein: bool = false
	for i in range(201):
		var v: Dictionary = p.ajoute("out_" + str(i))
		if i == 200 and not bool(v.get("ok", true)):
			plein = true
	resultats.append({"nom": "plafond", "ok": plein})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour AllowList (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/allowlist.gd").new()

func _verifier_ajoute_verifie() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("git")
	var v: Dictionary = r.verifie("git")
	return bool(v.get("resultat", {}).get("autorise", false))

func _verifier_absent() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie("curl")
	return not bool(v.get("resultat", {}).get("autorise", true))

func _verifier_prefixe() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("git")
	var v: Dictionary = r.verifie("git/push", true)
	return bool(v.get("resultat", {}).get("autorise", false))

func _verifier_retire() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("git")
	r.retire("git")
	var v: Dictionary = r.verifie("git")
	return not bool(v.get("resultat", {}).get("autorise", true))

func _verifier_doublon() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("git")
	var v: Dictionary = r.ajoute("git")
	return not bool(v.get("ok", true))

func _verifier_nom_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("mauvais nom!")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var dernier: Dictionary = {}
	for i in range(201):
		dernier = r.ajoute("out_" + str(i))
	return not bool(dernier.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajoute_verifie", _verifier_ajoute_verifie],
		["absent", _verifier_absent],
		["prefixe", _verifier_prefixe],
		["retire", _verifier_retire],
		["doublon", _verifier_doublon],
		["nom_invalide", _verifier_nom_invalide],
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
	print("allowlist_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/allowlist.gd" $core
Write-FileUtf8 "tests/allowlist_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/allowlist.gd", "tests/allowlist_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[ALLOWLISTKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[ALLOWLISTKIT] termine."
