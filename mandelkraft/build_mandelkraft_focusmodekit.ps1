# ============================================================
# build_mandelkraft_focusmodekit.ps1 - MONOLITHE FOCUSMODE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : mode concentration : bloque les notifications des
#        categories non prioritaires pendant une fenetre de
#        duree, met les bloquees en file d attente, liberation
#        a la fin de la fenetre (horloge interne).
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/focus_mode.gd    (FocusMode, class_name FocusmodeKit)
#   - tests/focus_mode_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : focusmode_active, focusmode_notifie
# Commande : /focusmode
# Cles i18n : focusmode.titre, focusmode.bloque, focusmode.passe, focusmode.libere
# Ligne TOOL protocolkit/uidocs :
#   focusmode_active(duree) -> active le mode concentration
#   focusmode_notifie(categorie, message) -> passe ou met en file
# COMMANDS cmdkit : focusmode_active, focusmode_notifie ; menu ui : FocusMode
# BRANCHE DISPATCH (agentcorekit) :
#   var focusmode_path: String = "res://addons/mandelkrafter/ai/core/focus_mode.gd"
#   if not ResourceLoader.exists(focusmode_path):
#       focusmode_path = ""
#   "focusmode_notifie": if focusmode_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-focusmodekit
# title: Mandelkraft - FocusMode v1.4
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
		Write-Host "[FOCUSMODEKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[FOCUSMODEKIT] ecrit : $RelPath"
}

$core = @'
class_name FocusmodeKit
extends RefCounted

# FocusMode : mode concentration. Pendant la fenetre (duree
# declaree, horloge interne), seules les categories prioritaires
# passent ; les autres vont en file d attente et sont liberees a
# la fin de la fenetre.

const PLAFOND_FILE: int = 100
const CATEGORIES_PRIORITAIRES: Array = ["erreur", "securite"]

var _actif_jusqu_a: int = -1
var _maintenant: int = 0
var _file: Array = []

func _init() -> void:
	pass

func avancer(secondes: int) -> void:
	if secondes > 0:
		_maintenant += secondes

func active(duree: int) -> Dictionary:
	if duree < 1 or duree > 3600:
		return {"ok": false, "resultat": {}, "error": "duree invalide : " + str(duree)}
	_actif_jusqu_a = _maintenant + duree
	return {"ok": true, "resultat": {"actif_jusqu_a": _actif_jusqu_a}, "error": ""}

func _est_actif() -> bool:
	return _maintenant < _actif_jusqu_a

func notifie(categorie: String, message: String) -> Dictionary:
	if categorie.length() < 1:
		return {"ok": false, "resultat": {}, "error": "categorie vide"}
	if message.length() < 1:
		return {"ok": false, "resultat": {}, "error": "message vide"}
	if not _est_actif():
		return {"ok": true, "resultat": {"passe": true, "file": 0}, "error": ""}
	for c in CATEGORIES_PRIORITAIRES:
		if str(c) == categorie:
			return {"ok": true, "resultat": {"passe": true, "file": _file.size()}, "error": ""}
	if _file.size() >= PLAFOND_FILE:
		return {"ok": false, "resultat": {}, "error": "file de diffusion pleine"}
	_file.append({"categorie": categorie, "message": message, "quand": _maintenant})
	return {"ok": true, "resultat": {"passe": false, "file": _file.size()}, "error": ""}

func libere() -> Dictionary:
	var en_attente: Array = _file
	_file = []
	return {"ok": true, "resultat": {"liberees": en_attente.size(), "messages": en_attente}, "error": ""}

func etat() -> Dictionary:
	return {"ok": true, "resultat": {"actif": _est_actif(), "restant": maxi(0, _actif_jusqu_a - _maintenant), "file": _file.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["avancer(secondes: int) -> void", "active(duree: int) -> Dictionary", "notifie(categorie: String, message: String) -> Dictionary", "libere() -> Dictionary", "etat() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "focusmodekit", "version": "1.3", "classe": "FocusmodeKit", "fichiers": ["addons/mandelkrafter/ai/core/focus_mode.gd", "tests/focus_mode_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: FocusmodeKit = FocusmodeKit.new()
	k.active(100)
	resultats.append({"nom": "active", "ok": bool(k.etat().get("resultat", {}).get("actif", false))})
	var v1: Dictionary = k.notifie("erreur", "disque plein")
	resultats.append({"nom": "prioritaire_passe", "ok": bool(v1.get("resultat", {}).get("passe", false))})
	var v2: Dictionary = k.notifie("info", "build termine")
	resultats.append({"nom": "non_prioritaire_bloquee", "ok": not bool(v2.get("resultat", {}).get("passe", true)) and int(v2.get("resultat", {}).get("file", 0)) == 1})
	k.avancer(100)
	var v3: Dictionary = k.notifie("info", "apres la fenetre")
	resultats.append({"nom": "expire", "ok": bool(v3.get("resultat", {}).get("passe", false))})
	var d: FocusmodeKit = FocusmodeKit.new()
	d.active(10)
	d.notifie("info", "a")
	d.notifie("info", "b")
	d.avancer(10)
	var v4: Dictionary = d.libere()
	resultats.append({"nom": "file_liberation", "ok": int(v4.get("resultat", {}).get("liberees", 0)) == 2})
	resultats.append({"nom": "categorie_vide", "ok": not bool(k.notifie("", "x").get("ok", true))})
	resultats.append({"nom": "duree_invalide", "ok": not bool(k.active(0).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour FocusMode (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/focus_mode.gd").new()

func _verifier_active() -> bool:
	var r: Object = _fabriquer()
	r.active(100)
	var v: Dictionary = r.etat()
	return bool(v.get("resultat", {}).get("actif", false))

func _verifier_prioritaire_passe() -> bool:
	var r: Object = _fabriquer()
	r.active(100)
	var v: Dictionary = r.notifie("erreur", "disque plein")
	return bool(v.get("resultat", {}).get("passe", false))

func _verifier_non_prioritaire_bloquee() -> bool:
	var r: Object = _fabriquer()
	r.active(100)
	var v: Dictionary = r.notifie("info", "build termine")
	return not bool(v.get("resultat", {}).get("passe", true)) and int(v.get("resultat", {}).get("file", 0)) == 1

func _verifier_file_liberation() -> bool:
	var r: Object = _fabriquer()
	r.active(10)
	r.notifie("info", "a")
	r.notifie("info", "b")
	r.avancer(10)
	var v: Dictionary = r.libere()
	return int(v.get("resultat", {}).get("liberees", 0)) == 2

func _verifier_expire() -> bool:
	var r: Object = _fabriquer()
	r.active(10)
	r.avancer(10)
	var v: Dictionary = r.notifie("info", "apres")
	return bool(v.get("resultat", {}).get("passe", false))

func _verifier_categorie_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.notifie("", "x")
	return not bool(v.get("ok", true))

func _verifier_duree_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.active(0)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["active", _verifier_active],
		["prioritaire_passe", _verifier_prioritaire_passe],
		["non_prioritaire_bloquee", _verifier_non_prioritaire_bloquee],
		["file_liberation", _verifier_file_liberation],
		["expire", _verifier_expire],
		["categorie_vide", _verifier_categorie_vide],
		["duree_invalide", _verifier_duree_invalide],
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
	print("focusmode_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/focus_mode.gd" $core
Write-FileUtf8 "tests/focus_mode_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/focus_mode.gd", "tests/focus_mode_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[FOCUSMODEKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[FOCUSMODEKIT] termine."
