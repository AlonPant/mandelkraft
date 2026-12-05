# ============================================================
# build_mandelkraft_debriefkit.ps1 - MONOLITHE DEBRIEF v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : debriefing de session : points retenus (ce qui a marche,
#        ce qui a echoue, actions a retenir), rendu structure,
#        point vide refuse, plafond de points, comptage.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/debrief.gd    (Debrief, class_name DebriefKit)
#   - tests/debrief_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : debrief_point, debrief_rendu
# Commande : /debrief
# Cles i18n : debrief.titre, debrief.point, debrief.rendu, debrief.action
# Ligne TOOL protocolkit/uidocs :
#   debrief_point(categorie, texte) -> ajoute un point de debrief
#   debrief_rendu() -> rendu structure du debrief
# COMMANDS cmdkit : debrief_point, debrief_rendu ; menu ui : Debrief
# BRANCHE DISPATCH (agentcorekit) :
#   var debrief_path: String = "res://addons/mandelkrafter/ai/core/debrief.gd"
#   if not ResourceLoader.exists(debrief_path):
#       debrief_path = ""
#   "debrief_point": if debrief_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-debriefkit
# title: Mandelkraft - Debrief v1.4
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
		Write-Host "[DEBRIEFKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[DEBRIEFKIT] ecrit : $RelPath"
}

$core = @'
class_name DebriefKit
extends RefCounted

# Debrief : debriefing de session. Points classes en succes /
# echec / action. Rendu structure par categorie dans l ordre
# canonique, comptage, texte vide refuse, plafond de points.

const PLAFOND_POINTS: int = 50

var _points: Array = []

func _init() -> void:
	pass

func ajoute(categorie: String, texte: String) -> Dictionary:
	if categorie != "succes" and categorie != "echec" and categorie != "action":
		return {"ok": false, "resultat": {}, "error": "categorie invalide : " + categorie}
	if texte.length() < 1 or texte.length() > 200:
		return {"ok": false, "resultat": {}, "error": "texte vide ou trop long"}
	if _points.size() >= PLAFOND_POINTS:
		return {"ok": false, "resultat": {}, "error": "plafond de points atteint"}
	_points.append({"categorie": categorie, "texte": texte})
	return {"ok": true, "resultat": {"categorie": categorie, "total": _points.size()}, "error": ""}

func rendu() -> Dictionary:
	var ordre: Array = ["succes", "echec", "action"]
	var lignes: Array = []
	var compte: Dictionary = {}
	for c in ordre:
		compte[c] = 0
	for c in ordre:
		for p in _points:
			if str((p as Dictionary).get("categorie", "")) == str(c):
				lignes.append(str(c) + " : " + str((p as Dictionary).get("texte", "")))
				compte[c] = int(compte[c]) + 1
	return {"ok": true, "resultat": {"lignes": lignes, "compte": compte}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(categorie: String, texte: String) -> Dictionary", "rendu() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "debriefkit", "version": "1.3", "classe": "DebriefKit", "fichiers": ["addons/mandelkrafter/ai/core/debrief.gd", "tests/debrief_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: DebriefKit = DebriefKit.new()
	k.ajoute("echec", "test flaky en integration")
	k.ajoute("succes", "couverture en hausse")
	k.ajoute("action", "isoler le test flaky")
	var r: Dictionary = k.rendu().get("resultat", {})
	var lignes: Array = r.get("lignes", []) as Array
	resultats.append({"nom": "rendu", "ok": str(lignes[0]).begins_with("succes :") and lignes.size() == 3})
	resultats.append({"nom": "point_succes", "ok": int(r.get("compte", {}).get("succes", 0)) == 1})
	resultats.append({"nom": "point_echec", "ok": int(r.get("compte", {}).get("echec", 0)) == 1})
	resultats.append({"nom": "point_action", "ok": int(r.get("compte", {}).get("action", 0)) == 1})
	resultats.append({"nom": "comptage", "ok": int(r.get("compte", {}).get("succes", 0)) + int(r.get("compte", {}).get("echec", 0)) + int(r.get("compte", {}).get("action", 0)) == 3})
	resultats.append({"nom": "categorie_invalide", "ok": not bool(k.ajoute("au_pif", "texte").get("ok", true))})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.ajoute("succes", "").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour Debrief (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/debrief.gd").new()

func _verifier_point_succes() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("succes", "couverture en hausse")
	return bool(v.get("ok", false))

func _verifier_point_echec() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("echec", "test flaky")
	return str(v.get("resultat", {}).get("categorie", "")) == "echec"

func _verifier_point_action() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("action", "isoler le test")
	return str(v.get("resultat", {}).get("categorie", "")) == "action"

func _verifier_rendu() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("echec", "b")
	r.ajoute("succes", "a")
	var lignes: Array = r.rendu().get("resultat", {}).get("lignes", []) as Array
	return str(lignes[0]).begins_with("succes :") and lignes.size() == 2

func _verifier_comptage() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("succes", "a")
	r.ajoute("action", "b")
	r.ajoute("action", "c")
	var compte: Dictionary = r.rendu().get("resultat", {}).get("compte", {})
	return int(compte.get("action", 0)) == 2

func _verifier_categorie_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("au_pif", "texte")
	return not bool(v.get("ok", true))

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("succes", "")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["point_succes", _verifier_point_succes],
		["point_echec", _verifier_point_echec],
		["point_action", _verifier_point_action],
		["rendu", _verifier_rendu],
		["comptage", _verifier_comptage],
		["categorie_invalide", _verifier_categorie_invalide],
		["texte_vide", _verifier_texte_vide],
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
	print("debrief_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/debrief.gd" $core
Write-FileUtf8 "tests/debrief_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/debrief.gd", "tests/debrief_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[DEBRIEFKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[DEBRIEFKIT] termine."
