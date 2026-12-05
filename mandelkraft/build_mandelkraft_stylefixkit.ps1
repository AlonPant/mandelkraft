# ============================================================
# build_mandelkraft_stylefixkit.ps1 - MONOLITHE STYLEFIX v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : harmonisation du style : regles declarables (longueur
#        de phrase, vocabulaire banni avec suggestion),
#        corrections suggerees jamais appliquees sans
#        validation, rapport plafonne.
# Fichiers generes :
#   - addons/mandelkrafter/ai/tools/style_fix.gd      (StyleFix, class_name StyleFixKit)
#   - tests/style_fix_test.gd    (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : stylefix_check, stylefix_rules
# Commande : /stylefix
# Cles i18n : stylefix.titre, stylefix.rules_ok, stylefix.suggestion, stylefix.rapport
# Ligne TOOL protocolkit/uidocs :
#   stylefix_rules(longueur_max, bannis) -> declare les regles de style
#   stylefix_check(texte) -> phrases trop longues et mots bannis, suggestions
# COMMANDS cmdkit : stylefix_check, stylefix_rules ; menu ui : StyleFix
# BRANCHE DISPATCH (agentcorekit) :
#   var stylefix_path: String = "res://addons/mandelkrafter/ai/tools/style_fix.gd"
#   if not ResourceLoader.exists(stylefix_path):
#       stylefix_path = ""
#   "stylefix_check": if stylefix_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-stylefixkit
# title: Mandelkraft - StyleFix v1.4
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
		Write-Host "[STYLEFIXKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[STYLEFIXKIT] ecrit : $RelPath"
}

$core = @'
class_name StyleFixKit
extends RefCounted

# StyleFix : regles de style declarables. Longueur maximale de
# phrase et vocabulaire banni avec suggestion de remplacement.
# Le kit ne propose jamais qu'une suggestion : aucune correction
# n'est appliquee sans validation humaine.

const PLAFOND_BANNIS: int = 64
const TEXTE_MAX: int = 8000
const LONGUEUR_MIN: int = 20
const LONGUEUR_MAX: int = 400

var _bannis: Dictionary = {}
var _longueur_max: int = 200

func rules(longueur_max: int, bannis: Dictionary) -> Dictionary:
	if longueur_max < LONGUEUR_MIN or longueur_max > LONGUEUR_MAX:
		return {"ok": false, "resultat": {}, "error": "longueur hors bornes"}
	if bannis.size() > PLAFOND_BANNIS:
		return {"ok": false, "resultat": {}, "error": "trop de mots bannis"}
	for mot in bannis.keys():
		var cle: String = mot as String
		if cle.length() < 1 or cle.length() > 32:
			return {"ok": false, "resultat": {}, "error": "mot banni invalide"}
		var suggestion: String = bannis[mot] as String
		if suggestion.length() > 64:
			return {"ok": false, "resultat": {}, "error": "suggestion trop longue"}
	_bannis = bannis
	_longueur_max = longueur_max
	return {"ok": true, "resultat": {"bannis": bannis.size(), "longueur_max": longueur_max}, "error": ""}

func check(texte: String) -> Dictionary:
	if texte.length() < 1 or texte.length() > TEXTE_MAX:
		return {"ok": false, "resultat": {}, "error": "texte invalide"}
	var phrases: Array = texte.split(".")
	var trop_longues: int = 0
	for p in phrases:
		var phrase: String = p as String
		if phrase.length() > _longueur_max:
			trop_longues += 1
	var trouve: Array = []
	for mot in _bannis.keys():
		var cle: String = mot as String
		if texte.find(cle) >= 0:
			trouve.append({"mot": cle, "suggestion": _bannis[mot] as String})
	return {"ok": true, "resultat": {"phrases_trop_longues": trop_longues, "bannis_trouves": trouve, "suggestions": trouve.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["rules(longueur_max: int, bannis: Dictionary) -> Dictionary", "check(texte: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "stylefixkit", "version": "1.3", "classe": "StyleFixKit", "fichiers": ["addons/mandelkrafter/ai/tools/style_fix.gd", "tests/style_fix_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var s: StyleFixKit = StyleFixKit.new()
	var v1: Dictionary = s.rules(60, {"rapide": "expedie"})
	resultats.append({"nom": "rules_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = s.rules(5, {})
	resultats.append({"nom": "longueur_invalide_refusee", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = s.check("Une phrase courte. Ici une phrase volontairement tres longue qui depasse largement la limite declaree par les regles de style du kit pour declencher le signalement.")
	var v3_res: Dictionary = v3.get("resultat", {}) as Dictionary
	resultats.append({"nom": "phrase_trop_longue", "ok": int(v3_res.get("phrases_trop_longues", 0)) == 1})
	var v4: Dictionary = s.check("Un traitement rapide du lot.")
	var v4_res: Dictionary = v4.get("resultat", {}) as Dictionary
	var trouves: Array = v4_res.get("bannis_trouves", []) as Array
	resultats.append({"nom": "mot_banni", "ok": trouves.size() == 1})
	var avec_suggestion: bool = false
	if trouves.size() == 1:
		avec_suggestion = ((trouves[0] as Dictionary).get("suggestion", "") as String) == "expedie"
	resultats.append({"nom": "suggestion_associee", "ok": avec_suggestion})
	var v5: Dictionary = s.check("")
	resultats.append({"nom": "texte_vide_refuse", "ok": not bool(v5.get("ok", true))})
	var v6: Dictionary = s.rules(60, {"simple": "direct"})
	var v6_c: Dictionary = s.check("Un traitement rapide du lot.")
	var v6_res: Dictionary = v6_c.get("resultat", {}) as Dictionary
	resultats.append({"nom": "bannis_remplaces", "ok": bool(v6.get("ok", false)) and (v6_res.get("bannis_trouves", []) as Array).size() == 0})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour StyleFix (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var s: Object = load("res://addons/mandelkrafter/ai/tools/style_fix.gd").new()
	s.rules(60, {"rapide": "expedie", "simple": "direct"})
	return s

func _verifier_rules_ok() -> bool:
	var s: Object = _fabriquer()
	var v: Dictionary = s.rules(80, {"lent": "differe"})
	return bool(v.get("ok", false))

func _verifier_longueur_invalide() -> bool:
	var s: Object = load("res://addons/mandelkrafter/ai/tools/style_fix.gd").new()
	var v: Dictionary = s.rules(5, {})
	return not bool(v.get("ok", true))

func _verifier_phrase_trop_longue() -> bool:
	var s: Object = _fabriquer()
	var longue: String = "mot "
	for i in range(20):
		longue = longue + "mot "
	var v: Dictionary = s.check(longue + ".")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("phrases_trop_longues", 0)) >= 1

func _verifier_mot_banni() -> bool:
	var s: Object = _fabriquer()
	var v: Dictionary = s.check("Un traitement rapide du lot.")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("bannis_trouves", []) as Array).size() == 1

func _verifier_suggestion() -> bool:
	var s: Object = _fabriquer()
	var v: Dictionary = s.check("Un traitement rapide du lot.")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var trouves: Array = res.get("bannis_trouves", []) as Array
	if trouves.size() != 1:
		return false
	return ((trouves[0] as Dictionary).get("suggestion", "") as String) == "expedie"

func _verifier_texte_vide() -> bool:
	var s: Object = _fabriquer()
	var v: Dictionary = s.check("")
	return not bool(v.get("ok", true))

func _verifier_bannis_remplaces() -> bool:
	var s: Object = _fabriquer()
	var v: Dictionary = s.rules(60, {"simple": "direct"})
	if not bool(v.get("ok", false)):
		return false
	var c: Dictionary = s.check("Un traitement rapide du lot.")
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	return (res.get("bannis_trouves", []) as Array).size() == 0

func _verifier_self_test() -> bool:
	var s: Object = _fabriquer()
	var st: Dictionary = s.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["rules_ok", _verifier_rules_ok],
		["longueur_invalide", _verifier_longueur_invalide],
		["phrase_trop_longue", _verifier_phrase_trop_longue],
		["mot_banni", _verifier_mot_banni],
		["suggestion", _verifier_suggestion],
		["texte_vide", _verifier_texte_vide],
		["bannis_remplaces", _verifier_bannis_remplaces],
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
	print("stylefix_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/style_fix.gd" $core
Write-FileUtf8 "tests/style_fix_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/tools/style_fix.gd", "tests/style_fix_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[STYLEFIXKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[STYLEFIXKIT] termine."
