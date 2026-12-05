# ============================================================
# build_mandelkraft_pinpanelkit.ps1 - MONOLITHE PINPANEL v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : panneaux epingles : epingler un panneau par
#        identifiant, ordre d epinglage conserve, retirer,
#        liste ordonnee, doublon refuse, plafond d epingles.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/pin_panel.gd    (PinPanel, class_name PinpanelKit)
#   - tests/pin_panel_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : pinpanel_epingle, pinpanel_liste
# Commande : /pinpanel
# Cles i18n : pinpanel.titre, pinpanel.epingle, pinpanel.retire, pinpanel.plafond
# Ligne TOOL protocolkit/uidocs :
#   pinpanel_epingle(identifiant) -> epingle un panneau
#   pinpanel_liste() -> panneaux epingles dans l ordre
# COMMANDS cmdkit : pinpanel_epingle, pinpanel_liste ; menu ui : PinPanel
# BRANCHE DISPATCH (agentcorekit) :
#   var pinpanel_path: String = "res://addons/mandelkrafter/ai/core/pin_panel.gd"
#   if not ResourceLoader.exists(pinpanel_path):
#       pinpanel_path = ""
#   "pinpanel_epingle": if pinpanel_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-pinpanelkit
# title: Mandelkraft - PinPanel v1.4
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
		Write-Host "[PINPANELKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[PINPANELKIT] ecrit : $RelPath"
}

$core = @'
class_name PinpanelKit
extends RefCounted

# PinPanel : panneaux epingles. L ordre d epinglage est conserve ;
# deplacer en fin de pile possible ; doublons refuses ; plafond
# d epingles.

const PLAFOND: int = 12

var _epingles: Array = []

func _init() -> void:
	pass

func _est_identifiant_valide(identifiant: String) -> bool:
	if identifiant.length() < 1 or identifiant.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(identifiant) != null

func epingle(identifiant: String) -> Dictionary:
	if not _est_identifiant_valide(identifiant):
		return {"ok": false, "resultat": {}, "error": "identifiant invalide : " + identifiant}
	if _epingles.has(identifiant):
		return {"ok": false, "resultat": {}, "error": "deja epingle : " + identifiant}
	if _epingles.size() >= PLAFOND:
		return {"ok": false, "resultat": {}, "error": "plafond d epingles atteint"}
	_epingles.append(identifiant)
	return {"ok": true, "resultat": {"identifiant": identifiant, "total": _epingles.size()}, "error": ""}

func retire(identifiant: String) -> Dictionary:
	var i: int = _epingles.find(identifiant)
	if i < 0:
		return {"ok": false, "resultat": {}, "error": "non epingle : " + identifiant}
	_epingles.remove_at(i)
	return {"ok": true, "resultat": {"identifiant": identifiant, "total": _epingles.size()}, "error": ""}

func deplace(identifiant: String) -> Dictionary:
	var i: int = _epingles.find(identifiant)
	if i < 0:
		return {"ok": false, "resultat": {}, "error": "non epingle : " + identifiant}
	_epingles.remove_at(i)
	_epingles.append(identifiant)
	return {"ok": true, "resultat": {"identifiant": identifiant, "total": _epingles.size()}, "error": ""}

func liste() -> Dictionary:
	return {"ok": true, "resultat": {"epingles": _epingles, "total": _epingles.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["epingle(identifiant: String) -> Dictionary", "retire(identifiant: String) -> Dictionary", "deplace(identifiant: String) -> Dictionary", "liste() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "pinpanelkit", "version": "1.3", "classe": "PinpanelKit", "fichiers": ["addons/mandelkrafter/ai/core/pin_panel.gd", "tests/pin_panel_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: PinpanelKit = PinpanelKit.new()
	k.epingle("explorateur")
	var v1: Dictionary = k.epingle("journal")
	resultats.append({"nom": "epingle_ok", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("total", 0)) == 2})
	resultats.append({"nom": "ordre", "ok": str((k.liste().get("resultat", {}).get("epingles", [])[0] as String)) == "explorateur"})
	var v2: Dictionary = k.retire("explorateur")
	resultats.append({"nom": "retire", "ok": bool(v2.get("ok", false)) and not (k.liste().get("resultat", {}).get("epingles", []) as Array).has("explorateur")})
	k.epingle("journal")
	var v3: Dictionary = k.epingle("journal")
	resultats.append({"nom": "doublon", "ok": not bool(v3.get("ok", true))})
	k.epingle("terminal")
	k.deplace("journal")
	resultats.append({"nom": "deplace", "ok": str((k.liste().get("resultat", {}).get("epingles", [])[1] as String)) == "journal"})
	var p: PinpanelKit = PinpanelKit.new()
	var plein: bool = false
	for i in range(13):
		var v: Dictionary = p.epingle("p" + str(i))
		if i == 12 and not bool(v.get("ok", true)):
			plein = true
	resultats.append({"nom": "plafond", "ok": plein})
	resultats.append({"nom": "identifiant_invalide", "ok": not bool(k.epingle("mauvais id").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour PinPanel (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/pin_panel.gd").new()

func _verifier_epingle_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.epingle("explorateur")
	return bool(v.get("ok", false))

func _verifier_ordre() -> bool:
	var r: Object = _fabriquer()
	r.epingle("explorateur")
	r.epingle("journal")
	var v: Dictionary = r.liste()
	var epingles: Array = v.get("resultat", {}).get("epingles", []) as Array
	return str(epingles[0]) == "explorateur" and str(epingles[1]) == "journal"

func _verifier_retire() -> bool:
	var r: Object = _fabriquer()
	r.epingle("explorateur")
	var v: Dictionary = r.retire("explorateur")
	return bool(v.get("ok", false))

func _verifier_doublon() -> bool:
	var r: Object = _fabriquer()
	r.epingle("explorateur")
	var v: Dictionary = r.epingle("explorateur")
	return not bool(v.get("ok", true))

func _verifier_deplace() -> bool:
	var r: Object = _fabriquer()
	r.epingle("a")
	r.epingle("b")
	var v: Dictionary = r.deplace("a")
	var epingles: Array = r.liste().get("resultat", {}).get("epingles", []) as Array
	return bool(v.get("ok", false)) and str(epingles[1]) == "a"

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var dernier: Dictionary = {}
	for i in range(13):
		dernier = r.epingle("p" + str(i))
	return not bool(dernier.get("ok", true))

func _verifier_identifiant_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.epingle("mauvais id")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["epingle_ok", _verifier_epingle_ok],
		["ordre", _verifier_ordre],
		["retire", _verifier_retire],
		["doublon", _verifier_doublon],
		["deplace", _verifier_deplace],
		["plafond", _verifier_plafond],
		["identifiant_invalide", _verifier_identifiant_invalide],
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
	print("pinpanel_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/pin_panel.gd" $core
Write-FileUtf8 "tests/pin_panel_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/pin_panel.gd", "tests/pin_panel_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[PINPANELKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[PINPANELKIT] termine."
