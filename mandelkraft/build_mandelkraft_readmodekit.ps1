# ============================================================
# build_mandelkraft_readmodekit.ps1 - MONOLITHE READMODE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : mode lecture : etat actif / inactif, largeur de colonne
#        reglable et plafonnee, liste declaree de panneaux
#        secondaires a masquer quand le mode est actif, etat
#        exporte pour l interface.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/read_mode.gd    (ReadMode, class_name ReadmodeKit)
#   - tests/read_mode_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : readmode_etat, readmode_bascule
# Commande : /readmode
# Cles i18n : readmode.titre, readmode.actif, readmode.inactif, readmode.largeur
# Ligne TOOL protocolkit/uidocs :
#   readmode_etat() -> etat du mode lecture (actif, largeur, masques)
#   readmode_bascule() -> active ou desactive le mode lecture
# COMMANDS cmdkit : readmode_etat, readmode_bascule ; menu ui : ReadMode
# BRANCHE DISPATCH (agentcorekit) :
#   var readmode_path: String = "res://addons/mandelkrafter/ai/core/read_mode.gd"
#   if not ResourceLoader.exists(readmode_path):
#       readmode_path = ""
#   "readmode_etat": if readmode_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-readmodekit
# title: Mandelkraft - ReadMode v1.4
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
		Write-Host "[READMODEKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[READMODEKIT] ecrit : $RelPath"
}

$core = @'
class_name ReadmodeKit
extends RefCounted

# ReadMode : mode lecture. Largeur de colonne reglable (plage
# 40 a 120 colonnes), liste declaree de panneaux secondaires
# masques quand le mode est actif, etat exporte pour l interface.

const LARGEUR_MIN: int = 40
const LARGEUR_MAX: int = 120
const LARGEUR_DEFAUT: int = 80

var _actif: bool = false
var _largeur: int = LARGEUR_DEFAUT
var _panneaux: Array = []

func _init(panneaux: Array = []) -> void:
	for p in panneaux:
		_panneaux.append(str(p))

func bascule() -> Dictionary:
	_actif = not _actif
	return {"ok": true, "resultat": {"actif": _actif}, "error": ""}

func largeur(valeur: int) -> Dictionary:
	if valeur < LARGEUR_MIN or valeur > LARGEUR_MAX:
		return {"ok": false, "resultat": {}, "error": "largeur hors plage : " + str(valeur)}
	_largeur = valeur
	return {"ok": true, "resultat": {"largeur": _largeur}, "error": ""}

func etat() -> Dictionary:
	var masques: Array = []
	if _actif:
		for p in _panneaux:
			masques.append(p)
	return {"ok": true, "resultat": {"actif": _actif, "largeur": _largeur, "masques": masques}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["bascule() -> Dictionary", "largeur(valeur: int) -> Dictionary", "etat() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "readmodekit", "version": "1.3", "classe": "ReadmodeKit", "fichiers": ["addons/mandelkrafter/ai/core/read_mode.gd", "tests/read_mode_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ReadmodeKit = ReadmodeKit.new(["explorateur", "journal"])
	var v1: Dictionary = k.bascule()
	resultats.append({"nom": "activation", "ok": bool(v1.get("resultat", {}).get("actif", false))})
	var v2: Dictionary = k.bascule()
	resultats.append({"nom": "desactivation", "ok": not bool(v2.get("resultat", {}).get("actif", true))})
	var v3: Dictionary = k.largeur(200)
	resultats.append({"nom": "largeur_plafonnee", "ok": not bool(v3.get("ok", true))})
	k.bascule()
	var v4: Dictionary = k.etat()
	var masques: Array = v4.get("resultat", {}).get("masques", []) as Array
	resultats.append({"nom": "panneaux_masques", "ok": masques.has("explorateur") and masques.has("journal")})
	resultats.append({"nom": "etat_exporte", "ok": bool(v4.get("resultat", {}).get("actif", false)) and int(v4.get("resultat", {}).get("largeur", 0)) == 80})
	var v5: Dictionary = k.largeur(10)
	resultats.append({"nom": "largeur_invalide", "ok": not bool(v5.get("ok", true))})
	k.bascule()
	var v6: Dictionary = k.etat()
	resultats.append({"nom": "panneaux_visibles", "ok": int((v6.get("resultat", {}).get("masques", []) as Array).size()) == 0})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour ReadMode (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/read_mode.gd").new(["explorateur", "journal"])

func _verifier_activation() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.bascule()
	return bool(v.get("resultat", {}).get("actif", false))

func _verifier_desactivation() -> bool:
	var r: Object = _fabriquer()
	r.bascule()
	var v: Dictionary = r.bascule()
	return not bool(v.get("resultat", {}).get("actif", true))

func _verifier_largeur_plafonnee() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.largeur(200)
	return not bool(v.get("ok", true))

func _verifier_panneaux_masques() -> bool:
	var r: Object = _fabriquer()
	r.bascule()
	var v: Dictionary = r.etat()
	var masques: Array = v.get("resultat", {}).get("masques", []) as Array
	return masques.has("explorateur") and masques.has("journal")

func _verifier_etat_exporte() -> bool:
	var r: Object = _fabriquer()
	r.bascule()
	var v: Dictionary = r.etat()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(res.get("actif", false)) and int(res.get("largeur", 0)) == 80

func _verifier_largeur_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.largeur(10)
	return not bool(v.get("ok", true))

func _verifier_panneaux_visibles() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.etat()
	return int((v.get("resultat", {}).get("masques", []) as Array).size()) == 0

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["activation", _verifier_activation],
		["desactivation", _verifier_desactivation],
		["largeur_plafonnee", _verifier_largeur_plafonnee],
		["panneaux_masques", _verifier_panneaux_masques],
		["etat_exporte", _verifier_etat_exporte],
		["largeur_invalide", _verifier_largeur_invalide],
		["panneaux_visibles", _verifier_panneaux_visibles],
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
	print("readmode_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/read_mode.gd" $core
Write-FileUtf8 "tests/read_mode_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/read_mode.gd", "tests/read_mode_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[READMODEKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[READMODEKIT] termine."
