# ============================================================
# build_mandelkraft_releasenoteskit.ps1 - MONOLITHE RELEASENOTES v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : notes de version : entrees (type, texte) avec types
#        ajoute / modifie / corrige / retire, rendu texte trie
#        par type, entree vide refusee, plafond d entrees,
#        comptage par type.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/release_notes.gd    (ReleaseNotes, class_name ReleasenotesKit)
#   - tests/release_notes_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : releasenotes_ajoute, releasenotes_rendu
# Commande : /releasenotes
# Cles i18n : releasenotes.titre, releasenotes.entree, releasenotes.rendu, releasenotes.version
# Ligne TOOL protocolkit/uidocs :
#   releasenotes_ajoute(type, texte) -> ajoute une entree de notes
#   releasenotes_rendu() -> rendu texte trie par type
# COMMANDS cmdkit : releasenotes_ajoute, releasenotes_rendu ; menu ui : ReleaseNotes
# BRANCHE DISPATCH (agentcorekit) :
#   var releasenotes_path: String = "res://addons/mandelkrafter/ai/core/release_notes.gd"
#   if not ResourceLoader.exists(releasenotes_path):
#       releasenotes_path = ""
#   "releasenotes_ajoute": if releasenotes_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-releasenoteskit
# title: Mandelkraft - ReleaseNotes v1.4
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
		Write-Host "[RELEASENOTESKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[RELEASENOTESKIT] ecrit : $RelPath"
}

$core = @'
class_name ReleasenotesKit
extends RefCounted

# ReleaseNotes : notes de version. Entrees (type, texte) avec
# types ajoute / modifie / corrige / retire. Rendu texte trie
# par type dans l ordre canonique. Comptage par type, plafond.

const PLAFOND_ENTREES: int = 100

var _entrees: Array = []

func _init() -> void:
	pass

func ajoute(type: String, texte: String) -> Dictionary:
	if type != "ajoute" and type != "modifie" and type != "corrige" and type != "retire":
		return {"ok": false, "resultat": {}, "error": "type invalide : " + type}
	if texte.length() < 1 or texte.length() > 200:
		return {"ok": false, "resultat": {}, "error": "texte vide ou trop long"}
	if _entrees.size() >= PLAFOND_ENTREES:
		return {"ok": false, "resultat": {}, "error": "plafond d entrees atteint"}
	_entrees.append({"type": type, "texte": texte})
	return {"ok": true, "resultat": {"type": type, "total": _entrees.size()}, "error": ""}

func rendu() -> Dictionary:
	var ordre: Array = ["ajoute", "modifie", "corrige", "retire"]
	var lignes: Array = []
	var compte: Dictionary = {}
	for t in ordre:
		compte[t] = 0
	for t in ordre:
		for e in _entrees:
			if str((e as Dictionary).get("type", "")) == str(t):
				lignes.append(str(t) + " : " + str((e as Dictionary).get("texte", "")))
				compte[t] = int(compte[t]) + 1
	return {"ok": true, "resultat": {"lignes": lignes, "compte": compte}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(type: String, texte: String) -> Dictionary", "rendu() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "releasenoteskit", "version": "1.3", "classe": "ReleasenotesKit", "fichiers": ["addons/mandelkrafter/ai/core/release_notes.gd", "tests/release_notes_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ReleasenotesKit = ReleasenotesKit.new()
	k.ajoute("corrige", "plantage a la sauvegarde")
	k.ajoute("ajoute", "nouveau panneau de diagnostics")
	k.ajoute("modifie", "rendu plus rapide")
	var r: Dictionary = k.rendu().get("resultat", {})
	var lignes: Array = r.get("lignes", []) as Array
	resultats.append({"nom": "rendu", "ok": str(lignes[0]).begins_with("ajoute :") and lignes.size() == 3})
	resultats.append({"nom": "ajoute", "ok": int(k.rendu().get("resultat", {}).get("compte", {}).get("ajoute", 0)) == 1})
	resultats.append({"nom": "comptage", "ok": int(r.get("compte", {}).get("corrige", 0)) == 1 and int(r.get("compte", {}).get("retire", 0)) == 0})
	resultats.append({"nom": "type_valide", "ok": bool(k.ajoute("retire", "ancien panneau").get("ok", false))})
	resultats.append({"nom": "type_invalide", "ok": not bool(k.ajoute("au_pif", "texte").get("ok", true))})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.ajoute("ajoute", "").get("ok", true))})
	var gros: ReleasenotesKit = ReleasenotesKit.new()
	var i: int = 0
	while i < 100:
		gros.ajoute("ajoute", "entree " + str(i))
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.ajoute("ajoute", "de trop").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour ReleaseNotes (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/release_notes.gd").new()

func _verifier_ajoute() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("ajoute", "nouveau panneau")
	return bool(v.get("ok", false))

func _verifier_type_valide() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.ajoute("modifie", "x")
	var b: Dictionary = r.ajoute("corrige", "y")
	var c: Dictionary = r.ajoute("retire", "z")
	return bool(a.get("ok", false)) and bool(b.get("ok", false)) and bool(c.get("ok", false))

func _verifier_rendu() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("corrige", "plantage")
	r.ajoute("ajoute", "panneau")
	var lignes: Array = r.rendu().get("resultat", {}).get("lignes", []) as Array
	return str(lignes[0]).begins_with("ajoute :") and lignes.size() == 2

func _verifier_comptage() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("ajoute", "a")
	r.ajoute("ajoute", "b")
	r.ajoute("corrige", "c")
	var compte: Dictionary = r.rendu().get("resultat", {}).get("compte", {})
	return int(compte.get("ajoute", 0)) == 2 and int(compte.get("corrige", 0)) == 1

func _verifier_type_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("au_pif", "texte")
	return not bool(v.get("ok", true))

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("ajoute", "")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 100:
		r.ajoute("ajoute", "entree " + str(i))
		i += 1
	var v: Dictionary = r.ajoute("ajoute", "de trop")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajoute", _verifier_ajoute],
		["type_valide", _verifier_type_valide],
		["rendu", _verifier_rendu],
		["comptage", _verifier_comptage],
		["type_invalide", _verifier_type_invalide],
		["texte_vide", _verifier_texte_vide],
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
	print("releasenotes_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/release_notes.gd" $core
Write-FileUtf8 "tests/release_notes_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/release_notes.gd", "tests/release_notes_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[RELEASENOTESKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[RELEASENOTESKIT] termine."
