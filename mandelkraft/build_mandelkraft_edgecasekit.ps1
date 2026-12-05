# ============================================================
# build_mandelkraft_edgecasekit.ps1 - MONOLITHE EDGECASE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : catalogue de cas limites pour une valeur entiere : vide
#        (taille 0), un element, taille maximale, zero, negatif,
#        extreme ; chaque cas est joue contre une fonction cible
#        declaree (tolerante ou stricte), rapport des cas refuses.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/edgecase.gd    (EdgeCase, class_name EdgecaseKit)
#   - tests/edgecase_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : edgecase_joue, edgecase_rapport
# Commande : /edgecase
# Cles i18n : edgecase.titre, edgecase.cas, edgecase.refuse, edgecase.rapport
# Ligne TOOL protocolkit/uidocs :
#   edgecase_joue(mode) -> joue les cas limites sur un mode
#   edgecase_rapport() -> rapport des cas refuses
# COMMANDS cmdkit : edgecase_joue, edgecase_rapport ; menu ui : EdgeCase
# BRANCHE DISPATCH (agentcorekit) :
#   var edgecase_path: String = "res://addons/mandelkrafter/ai/core/edgecase.gd"
#   if not ResourceLoader.exists(edgecase_path):
#       edgecase_path = ""
#   "edgecase_joue": if edgecase_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-edgecasekit
# title: Mandelkraft - EdgeCase v1.4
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
		Write-Host "[EDGECASEKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[EDGECASEKIT] ecrit : $RelPath"
}

$core = @'
class_name EdgecaseKit
extends RefCounted

# EdgeCase : cas limites pour une valeur entiere (taille). Cas
# joues : 0, 1, taille maximale (1000), -1, 999999. Le mode
# cible "tolerant" accepte tout ; "strict" refuse 0 et les
# negatifs et au dela de 1000. Rapport des cas refuses.

const TAILLE_NORMALE_MAX: int = 1000

var _derniers_refuses: Array = []

func _init() -> void:
	pass

func _cas() -> Array:
	return [
		{"nom": "taille_zero", "valeur": 0},
		{"nom": "un_element", "valeur": 1},
		{"nom": "taille_max", "valeur": TAILLE_NORMALE_MAX},
		{"nom": "negatif", "valeur": -1},
		{"nom": "extreme", "valeur": 999999}
	]

func _accepte(mode: String, valeur: int) -> bool:
	if mode == "tolerant":
		return true
	if valeur < 1 or valeur > TAILLE_NORMALE_MAX:
		return false
	return true

func joue(mode: String) -> Dictionary:
	if mode != "tolerant" and mode != "strict":
		return {"ok": false, "resultat": {}, "error": "mode inconnu : " + mode}
	_derniers_refuses = []
	var joues: int = 0
	for c in _cas():
		var cas: Dictionary = c as Dictionary
		joues += 1
		if not _accepte(mode, int(cas.get("valeur", 0))):
			_derniers_refuses.append(str(cas.get("nom", "")))
	return {"ok": true, "resultat": {"mode": mode, "joues": joues, "refuses": _derniers_refuses.size()}, "error": ""}

func rapport() -> Dictionary:
	return {"ok": true, "resultat": {"refuses": _derniers_refuses}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["joue(mode: String) -> Dictionary", "rapport() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "edgecasekit", "version": "1.3", "classe": "EdgecaseKit", "fichiers": ["addons/mandelkrafter/ai/core/edgecase.gd", "tests/edgecase_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: EdgecaseKit = EdgecaseKit.new()
	var v1: Dictionary = k.joue("tolerant")
	resultats.append({"nom": "cas_tolerant", "ok": int(v1.get("resultat", {}).get("refuses", 1)) == 0 and int(v1.get("resultat", {}).get("joues", 0)) == 5})
	var v2: Dictionary = k.joue("strict")
	resultats.append({"nom": "cas_strict", "ok": int(v2.get("resultat", {}).get("refuses", 0)) == 3})
	resultats.append({"nom": "taille_zero", "ok": (k.rapport().get("resultat", {}).get("refuses", []) as Array).has("taille_zero")})
	resultats.append({"nom": "un_element", "ok": not (k.rapport().get("resultat", {}).get("refuses", []) as Array).has("un_element")})
	resultats.append({"nom": "taille_max", "ok": not (k.rapport().get("resultat", {}).get("refuses", []) as Array).has("taille_max")})
	resultats.append({"nom": "negatif", "ok": (k.rapport().get("resultat", {}).get("refuses", []) as Array).has("negatif")})
	resultats.append({"nom": "rapport", "ok": int((k.rapport().get("resultat", {}).get("refuses", []) as Array).size()) == 3})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour EdgeCase (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/edgecase.gd").new()

func _verifier_cas_tolerant() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue("tolerant")
	return int(v.get("resultat", {}).get("refuses", 1)) == 0

func _verifier_cas_strict() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue("strict")
	return int(v.get("resultat", {}).get("refuses", 0)) == 3

func _verifier_taille_zero() -> bool:
	var r: Object = _fabriquer()
	r.joue("strict")
	var refuses: Array = r.rapport().get("resultat", {}).get("refuses", []) as Array
	return refuses.has("taille_zero")

func _verifier_un_element() -> bool:
	var r: Object = _fabriquer()
	r.joue("strict")
	var refuses: Array = r.rapport().get("resultat", {}).get("refuses", []) as Array
	return not refuses.has("un_element")

func _verifier_taille_max() -> bool:
	var r: Object = _fabriquer()
	r.joue("strict")
	var refuses: Array = r.rapport().get("resultat", {}).get("refuses", []) as Array
	return not refuses.has("taille_max")

func _verifier_negatif() -> bool:
	var r: Object = _fabriquer()
	r.joue("strict")
	var refuses: Array = r.rapport().get("resultat", {}).get("refuses", []) as Array
	return refuses.has("negatif")

func _verifier_rapport() -> bool:
	var r: Object = _fabriquer()
	r.joue("strict")
	var refuses: Array = r.rapport().get("resultat", {}).get("refuses", []) as Array
	return refuses.size() == 3

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["cas_tolerant", _verifier_cas_tolerant],
		["cas_strict", _verifier_cas_strict],
		["taille_zero", _verifier_taille_zero],
		["un_element", _verifier_un_element],
		["taille_max", _verifier_taille_max],
		["negatif", _verifier_negatif],
		["rapport", _verifier_rapport],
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
	print("edgecase_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/edgecase.gd" $core
Write-FileUtf8 "tests/edgecase_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/edgecase.gd", "tests/edgecase_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[EDGECASEKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[EDGECASEKIT] termine."
