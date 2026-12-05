# ============================================================
# build_mandelkraft_scratchpadkit.ps1 - MONOLITHE SCRATCHPAD v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : bloc-notes temporaire : notes nommees, ecriture et
#        lecture, suppression, liste des notes, note inconnue
#        refusee, plafond de notes et de taille.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/scratchpad.gd    (Scratchpad, class_name ScratchpadKit)
#   - tests/scratchpad_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : scratchpad_ecrit, scratchpad_lit
# Commande : /scratchpad
# Cles i18n : scratchpad.titre, scratchpad.note, scratchpad.ecrit, scratchpad.supprime
# Ligne TOOL protocolkit/uidocs :
#   scratchpad_ecrit(nom, contenu) -> ecrit une note
#   scratchpad_lit(nom) -> lit une note
# COMMANDS cmdkit : scratchpad_ecrit, scratchpad_lit ; menu ui : Scratchpad
# BRANCHE DISPATCH (agentcorekit) :
#   var scratchpad_path: String = "res://addons/mandelkrafter/ai/core/scratchpad.gd"
#   if not ResourceLoader.exists(scratchpad_path):
#       scratchpad_path = ""
#   "scratchpad_ecrit": if scratchpad_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-scratchpadkit
# title: Mandelkraft - Scratchpad v1.4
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
		Write-Host "[SCRATCHPADKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[SCRATCHPADKIT] ecrit : $RelPath"
}

$core = @'
class_name ScratchpadKit
extends RefCounted

# Scratchpad : bloc-notes temporaire. Notes nommees ecrites et
# relues ; ecrasement possible ; suppression ; liste des notes ;
# note inconnue refusee ; plafond de notes et de taille.

const PLAFOND_NOTES: int = 20
const PLAFOND_TAILLE: int = 2000

var _notes: Dictionary = {}

func _init() -> void:
	pass

func ecrit(nom: String, contenu: String) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if contenu.length() > PLAFOND_TAILLE:
		return {"ok": false, "resultat": {}, "error": "note trop longue : " + str(contenu.length())}
	if not _notes.has(nom) and _notes.size() >= PLAFOND_NOTES:
		return {"ok": false, "resultat": {}, "error": "plafond de notes atteint"}
	_notes[nom] = contenu
	return {"ok": true, "resultat": {"nom": nom, "taille": contenu.length()}, "error": ""}

func lit(nom: String) -> Dictionary:
	if not _notes.has(nom):
		return {"ok": false, "resultat": {}, "error": "note inconnue : " + nom}
	return {"ok": true, "resultat": {"nom": nom, "contenu": str(_notes[nom])}, "error": ""}

func supprime(nom: String) -> Dictionary:
	if not _notes.has(nom):
		return {"ok": false, "resultat": {}, "error": "note inconnue : " + nom}
	_notes.erase(nom)
	return {"ok": true, "resultat": {"nom": nom}, "error": ""}

func liste() -> Dictionary:
	var noms: Array = []
	for nom in _notes.keys():
		noms.append(str(nom))
	return {"ok": true, "resultat": {"total": noms.size(), "noms": noms}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ecrit(nom: String, contenu: String) -> Dictionary", "lit(nom: String) -> Dictionary", "supprime(nom: String) -> Dictionary", "liste() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "scratchpadkit", "version": "1.3", "classe": "ScratchpadKit", "fichiers": ["addons/mandelkrafter/ai/core/scratchpad.gd", "tests/scratchpad_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ScratchpadKit = ScratchpadKit.new()
	k.ecrit("brouillon", "premiere idee")
	var l1: Dictionary = k.lit("brouillon")
	resultats.append({"nom": "ecrit", "ok": bool(l1.get("ok", false))})
	resultats.append({"nom": "lit", "ok": str(l1.get("resultat", {}).get("contenu", "")) == "premiere idee"})
	k.ecrit("brouillon", "seconde idee")
	resultats.append({"nom": "ecrase", "ok": str(k.lit("brouillon").get("resultat", {}).get("contenu", "")) == "seconde idee"})
	k.ecrit("autre", "note b")
	resultats.append({"nom": "liste", "ok": int(k.liste().get("resultat", {}).get("total", 0)) == 2})
	k.supprime("autre")
	resultats.append({"nom": "supprime", "ok": int(k.liste().get("resultat", {}).get("total", 9)) == 1 and not bool(k.lit("autre").get("ok", true))})
	resultats.append({"nom": "inconnu", "ok": not bool(k.lit("fantome").get("ok", true))})
	var longue: String = ""
	var i: int = 0
	while i <= PLAFOND_TAILLE:
		longue += "x"
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(k.ecrit("longue", longue).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour Scratchpad (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/scratchpad.gd").new()

func _verifier_ecrit() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ecrit("brouillon", "idee")
	return bool(v.get("ok", false))

func _verifier_lit() -> bool:
	var r: Object = _fabriquer()
	r.ecrit("brouillon", "idee")
	var v: Dictionary = r.lit("brouillon")
	return str(v.get("resultat", {}).get("contenu", "")) == "idee"

func _verifier_ecrase() -> bool:
	var r: Object = _fabriquer()
	r.ecrit("brouillon", "premiere")
	r.ecrit("brouillon", "seconde")
	var v: Dictionary = r.lit("brouillon")
	return str(v.get("resultat", {}).get("contenu", "")) == "seconde"

func _verifier_supprime() -> bool:
	var r: Object = _fabriquer()
	r.ecrit("brouillon", "idee")
	var v: Dictionary = r.supprime("brouillon")
	return bool(v.get("ok", false)) and not bool(r.lit("brouillon").get("ok", true))

func _verifier_liste() -> bool:
	var r: Object = _fabriquer()
	r.ecrit("a", "1")
	r.ecrit("b", "2")
	var v: Dictionary = r.liste()
	return int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("fantome")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 20:
		r.ecrit("n" + str(i), "x")
		i += 1
	var v: Dictionary = r.ecrit("de_trop", "x")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ecrit", _verifier_ecrit],
		["lit", _verifier_lit],
		["ecrase", _verifier_ecrase],
		["supprime", _verifier_supprime],
		["liste", _verifier_liste],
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
	print("scratchpad_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/scratchpad.gd" $core
Write-FileUtf8 "tests/scratchpad_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/scratchpad.gd", "tests/scratchpad_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[SCRATCHPADKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[SCRATCHPADKIT] termine."
