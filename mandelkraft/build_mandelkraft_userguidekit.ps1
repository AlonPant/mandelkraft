# ============================================================
# build_mandelkraft_userguidekit.ps1 - MONOLITHE USERGUIDE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : guide utilisateur : sections nommees avec contenu,
#        table des matieres, lecture d une section, section
#        inconnue refusee, plafond de sections, rendu ordonne.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/user_guide.gd    (UserGuide, class_name UserguideKit)
#   - tests/user_guide_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : userguide_section, userguide_tdm
# Commande : /userguide
# Cles i18n : userguide.titre, userguide.section, userguide.tdm, userguide.contenu
# Ligne TOOL protocolkit/uidocs :
#   userguide_section(titre, contenu) -> ajoute une section
#   userguide_tdm() -> table des matieres
# COMMANDS cmdkit : userguide_section, userguide_tdm ; menu ui : UserGuide
# BRANCHE DISPATCH (agentcorekit) :
#   var userguide_path: String = "res://addons/mandelkrafter/ai/core/user_guide.gd"
#   if not ResourceLoader.exists(userguide_path):
#       userguide_path = ""
#   "userguide_section": if userguide_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-userguidekit
# title: Mandelkraft - UserGuide v1.4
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
		Write-Host "[USERGUIDEKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[USERGUIDEKIT] ecrit : $RelPath"
}

$core = @'
class_name UserguideKit
extends RefCounted

# UserGuide : guide utilisateur. Sections nommees ajoutees dans
# l ordre ; table des matieres ; lecture d une section ; rendu
# ordonne ; section inconnue refusee ; plafond de sections.

const PLAFOND_SECTIONS: int = 30

var _sections: Array = []

func _init() -> void:
	pass

func section(titre: String, contenu: String) -> Dictionary:
	if titre.length() < 1 or titre.length() > 60:
		return {"ok": false, "resultat": {}, "error": "titre invalide : " + titre}
	if contenu.length() < 1 or contenu.length() > 2000:
		return {"ok": false, "resultat": {}, "error": "contenu invalide"}
	if _sections.size() >= PLAFOND_SECTIONS:
		return {"ok": false, "resultat": {}, "error": "plafond de sections atteint"}
	var i: int = 0
	while i < _sections.size():
		if str((_sections[i] as Dictionary).get("titre", "")) == titre:
			return {"ok": false, "resultat": {}, "error": "section double : " + titre}
		i += 1
	_sections.append({"titre": titre, "contenu": contenu})
	return {"ok": true, "resultat": {"titre": titre, "position": _sections.size()}, "error": ""}

func lit(titre: String) -> Dictionary:
	for s in _sections:
		if str((s as Dictionary).get("titre", "")) == titre:
			return {"ok": true, "resultat": {"titre": titre, "contenu": str((s as Dictionary).get("contenu", ""))}, "error": ""}
	return {"ok": false, "resultat": {}, "error": "section inconnue : " + titre}

func tdm() -> Dictionary:
	var titres: Array = []
	var i: int = 1
	for s in _sections:
		titres.append(str(i) + ". " + str((s as Dictionary).get("titre", "")))
		i += 1
	return {"ok": true, "resultat": {"tdm": titres, "total": _sections.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["section(titre: String, contenu: String) -> Dictionary", "lit(titre: String) -> Dictionary", "tdm() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "userguidekit", "version": "1.3", "classe": "UserguideKit", "fichiers": ["addons/mandelkrafter/ai/core/user_guide.gd", "tests/user_guide_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: UserguideKit = UserguideKit.new()
	k.section("Demarrage", "Ouvrir le projet puis lancer la scene principale.")
	resultats.append({"nom": "section", "ok": bool(k.lit("Demarrage").get("ok", false))})
	resultats.append({"nom": "lit", "ok": str(k.lit("Demarrage").get("resultat", {}).get("contenu", "")).begins_with("Ouvrir")})
	k.section("Diagnostics", "Panneau de diagnostic accessible depuis le menu.")
	var t: Array = k.tdm().get("resultat", {}).get("tdm", []) as Array
	resultats.append({"nom": "tdm", "ok": str(t[0]) == "1. Demarrage" and str(t[1]) == "2. Diagnostics"})
	resultats.append({"nom": "rendu_ordonne", "ok": int(k.tdm().get("resultat", {}).get("total", 0)) == 2})
	resultats.append({"nom": "inconnue", "ok": not bool(k.lit("fantome").get("ok", true))})
	resultats.append({"nom": "double", "ok": not bool(k.section("Demarrage", "autre").get("ok", true))})
	var gros: UserguideKit = UserguideKit.new()
	var i: int = 0
	while i < 30:
		gros.section("s" + str(i), "x")
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.section("de_trop", "x").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour UserGuide (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/user_guide.gd").new()

func _verifier_section() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.section("Demarrage", "contenu")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("position", 0)) == 1

func _verifier_lit() -> bool:
	var r: Object = _fabriquer()
	r.section("Demarrage", "contenu")
	var v: Dictionary = r.lit("Demarrage")
	return str(v.get("resultat", {}).get("contenu", "")) == "contenu"

func _verifier_tdm() -> bool:
	var r: Object = _fabriquer()
	r.section("Demarrage", "a")
	r.section("Diagnostics", "b")
	var t: Array = r.tdm().get("resultat", {}).get("tdm", []) as Array
	return str(t[0]) == "1. Demarrage" and str(t[1]) == "2. Diagnostics"

func _verifier_rendu_ordonne() -> bool:
	var r: Object = _fabriquer()
	r.section("b", "1")
	r.section("a", "2")
	var t: Array = r.tdm().get("resultat", {}).get("tdm", []) as Array
	return str(t[0]) == "1. b" and str(t[1]) == "2. a"

func _verifier_inconnue() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("fantome")
	return not bool(v.get("ok", true))

func _verifier_double() -> bool:
	var r: Object = _fabriquer()
	r.section("Demarrage", "a")
	var v: Dictionary = r.section("Demarrage", "b")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 30:
		r.section("s" + str(i), "x")
		i += 1
	var v: Dictionary = r.section("de_trop", "x")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["section", _verifier_section],
		["lit", _verifier_lit],
		["tdm", _verifier_tdm],
		["rendu_ordonne", _verifier_rendu_ordonne],
		["inconnue", _verifier_inconnue],
		["double", _verifier_double],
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
	print("userguide_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/user_guide.gd" $core
Write-FileUtf8 "tests/user_guide_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/user_guide.gd", "tests/user_guide_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[USERGUIDEKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[USERGUIDEKIT] termine."
