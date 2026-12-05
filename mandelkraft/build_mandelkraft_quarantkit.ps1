# ============================================================
# build_mandelkraft_quarantkit.ps1 - MONOLITHE QUARANT v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : mise en quarantaine de fichiers suspects : index des
#        fichiers isoles avec motif de quarantaine obligatoire,
#        liberation, purge, listing, plafond d index.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/quarant.gd    (Quarant, class_name QuarantKit)
#   - tests/quarant_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : quarant_mets, quarant_liste
# Commande : /quarant
# Cles i18n : quarant.titre, quarant.isole, quarant.libere, quarant.purge
# Ligne TOOL protocolkit/uidocs :
#   quarant_mets(chemin, motif) -> isole un fichier avec son motif
#   quarant_liste() -> index des fichiers en quarantaine
# COMMANDS cmdkit : quarant_mets, quarant_liste ; menu ui : Quarant
# BRANCHE DISPATCH (agentcorekit) :
#   var quarant_path: String = "res://addons/mandelkrafter/ai/core/quarant.gd"
#   if not ResourceLoader.exists(quarant_path):
#       quarant_path = ""
#   "quarant_mets": if quarant_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-quarantkit
# title: Mandelkraft - Quarant v1.4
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
		Write-Host "[QUARANTKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[QUARANTKIT] ecrit : $RelPath"
}

$core = @'
class_name QuarantKit
extends RefCounted

# Quarant : quarantaine logique de fichiers suspects. Un fichier
# isole porte un motif obligatoire (raison de la quarantaine).
# Liberation, purge, listing, plafond d index.

const PLAFOND: int = 100

var _index: Dictionary = {}
var _horloge: int = 500

func _init() -> void:
	pass

func avancer(secondes: int) -> void:
	if secondes > 0:
		_horloge += secondes

func _est_chemin_valide(chemin: String) -> bool:
	if chemin.length() < 1 or chemin.length() > 128:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_./-]+$")
	return regex.search(chemin) != null

func mets(chemin: String, motif: String) -> Dictionary:
	if not _est_chemin_valide(chemin):
		return {"ok": false, "resultat": {}, "error": "chemin invalide : " + chemin}
	if motif.length() < 3:
		return {"ok": false, "resultat": {}, "error": "motif obligatoire (3 caracteres minimum)"}
	if _index.has(chemin):
		return {"ok": false, "resultat": {}, "error": "deja isole : " + chemin}
	if _index.size() >= PLAFOND:
		return {"ok": false, "resultat": {}, "error": "plafond atteint"}
	_index[chemin] = {"motif": motif, "quand": _horloge}
	return {"ok": true, "resultat": {"chemin": chemin, "total": _index.size()}, "error": ""}

func libere(chemin: String) -> Dictionary:
	if not _index.has(chemin):
		return {"ok": false, "resultat": {}, "error": "non isole : " + chemin}
	_index.erase(chemin)
	return {"ok": true, "resultat": {"chemin": chemin}, "error": ""}

func purge() -> Dictionary:
	var n: int = _index.size()
	_index.clear()
	return {"ok": true, "resultat": {"purges": n}, "error": ""}

func liste() -> Dictionary:
	return {"ok": true, "resultat": {"total": _index.size(), "fichiers": _index.keys()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["avancer(secondes: int) -> void", "mets(chemin: String, motif: String) -> Dictionary", "libere(chemin: String) -> Dictionary", "purge() -> Dictionary", "liste() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "quarantkit", "version": "1.3", "classe": "QuarantKit", "fichiers": ["addons/mandelkrafter/ai/core/quarant.gd", "tests/quarant_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var q: QuarantKit = QuarantKit.new()
	var v1: Dictionary = q.mets("tmp/suspect.gd", "signature inconnue")
	resultats.append({"nom": "isole_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = q.mets("tmp/suspect.gd", "autre raison")
	resultats.append({"nom": "deja_isole", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = q.mets("tmp/autre.gd", "x")
	resultats.append({"nom": "motif_obligatoire", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = q.libere("tmp/suspect.gd")
	resultats.append({"nom": "libere", "ok": bool(v4.get("ok", false)) and int(q.liste().get("resultat", {}).get("total", 9)) == 0})
	q.mets("a.gd", "raison un")
	q.mets("b.gd", "raison deux")
	var v5: Dictionary = q.purge()
	resultats.append({"nom": "purge", "ok": int(v5.get("resultat", {}).get("purges", 0)) == 2})
	q.mets("c.gd", "raison trois")
	resultats.append({"nom": "liste", "ok": int(q.liste().get("resultat", {}).get("total", 9)) == 1})
	var p: QuarantKit = QuarantKit.new()
	var plein: bool = false
	for i in range(101):
		var v: Dictionary = p.mets("f" + str(i) + ".gd", "raison")
		if i == 100 and not bool(v.get("ok", true)):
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

# Harnais headless pour Quarant (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/quarant.gd").new()

func _verifier_isole_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.mets("tmp/suspect.gd", "signature inconnue")
	return bool(v.get("ok", false))

func _verifier_deja_isole() -> bool:
	var r: Object = _fabriquer()
	r.mets("tmp/suspect.gd", "raison")
	var v: Dictionary = r.mets("tmp/suspect.gd", "autre")
	return not bool(v.get("ok", true))

func _verifier_motif_obligatoire() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.mets("tmp/autre.gd", "x")
	return not bool(v.get("ok", true))

func _verifier_libere() -> bool:
	var r: Object = _fabriquer()
	r.mets("tmp/suspect.gd", "raison")
	var v: Dictionary = r.libere("tmp/suspect.gd")
	return bool(v.get("ok", false))

func _verifier_purge() -> bool:
	var r: Object = _fabriquer()
	r.mets("a.gd", "raison un")
	r.mets("b.gd", "raison deux")
	var v: Dictionary = r.purge()
	return int(v.get("resultat", {}).get("purges", 0)) == 2

func _verifier_liste() -> bool:
	var r: Object = _fabriquer()
	r.mets("c.gd", "raison trois")
	var v: Dictionary = r.liste()
	return int(v.get("resultat", {}).get("total", 9)) == 1

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var dernier: Dictionary = {}
	for i in range(101):
		dernier = r.mets("f" + str(i) + ".gd", "raison")
	return not bool(dernier.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["isole_ok", _verifier_isole_ok],
		["deja_isole", _verifier_deja_isole],
		["motif_obligatoire", _verifier_motif_obligatoire],
		["libere", _verifier_libere],
		["purge", _verifier_purge],
		["liste", _verifier_liste],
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
	print("quarant_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/quarant.gd" $core
Write-FileUtf8 "tests/quarant_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/quarant.gd", "tests/quarant_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[QUARANTKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[QUARANTKIT] termine."
