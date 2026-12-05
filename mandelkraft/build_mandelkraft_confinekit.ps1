# ============================================================
# build_mandelkraft_confinekit.ps1 - MONOLITHE CONFINE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : confinement des actions de l'agent : chaque chemin
#        propose doit tomber sous une racine autorisee et ne
#        contenir aucun motif interdit. Verdict motive, journal
#        plafonne des verdicts.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/confine.gd    (Confine, class_name ConfineKit)
#   - tests/confine_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : confine_verdict, confine_journal
# Commande : /confine
# Cles i18n : confine.titre, confine.autorise, confine.refuse, confine.journal
# Ligne TOOL protocolkit/uidocs :
#   confine_verdict(chemin) -> verdict motive (autorise, motif)
#   confine_journal() -> journal des verdicts plafonne
# COMMANDS cmdkit : confine_verdict, confine_journal ; menu ui : Confine
# BRANCHE DISPATCH (agentcorekit) :
#   var confine_path: String = "res://addons/mandelkrafter/ai/core/confine.gd"
#   if not ResourceLoader.exists(confine_path):
#       confine_path = ""
#   "confine_verdict": if confine_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-confinekit
# title: Mandelkraft - Confine v1.4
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
		Write-Host "[CONFINEKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[CONFINEKIT] ecrit : $RelPath"
}

$core = @'
class_name ConfineKit
extends RefCounted

# Confine : confinement des actions. Un chemin n est acceptable
# que s il tombe sous une racine autorisee et ne contient aucun
# motif interdit. Verdict motive, journal plafonne.

const PLAFOND_JOURNAL: int = 100
const SEPARATEUR: String = "/"

var _racines: Array = []
var _interdits: Array = []
var _journal: Array = []

func _init(racines: Array = [], interdits: Array = []) -> void:
	for r in racines:
		_racines.append(_normalise(str(r)))
	for m in interdits:
		_interdits.append(str(m))

func _normalise(chemin: String) -> String:
	var c: String = chemin.replace("\\", SEPARATEUR)
	while c.length() > 1 and c.ends_with(SEPARATEUR):
		c = c.substr(0, c.length() - 1)
	return c

func _dans_perimetre(chemin: String) -> bool:
	for r in _racines:
		var racine: String = str(r)
		if chemin == racine or chemin.begins_with(racine + SEPARATEUR):
			return true
	return false

func _est_interdit(chemin: String) -> bool:
	for m in _interdits:
		if chemin.find(str(m)) >= 0:
			return true
	return false

func verdict(chemin: String) -> Dictionary:
	if chemin.length() < 1:
		return {"ok": false, "resultat": {}, "error": "chemin vide"}
	var c: String = _normalise(chemin)
	var autorise: bool = false
	var motif: String = "hors perimetre"
	if _est_interdit(c):
		autorise = false
		motif = "motif interdit"
	elif _dans_perimetre(c):
		autorise = true
		motif = ""
	_journal.append({"chemin": c, "autorise": autorise, "motif": motif})
	while _journal.size() > PLAFOND_JOURNAL:
		_journal.pop_front()
	return {"ok": true, "resultat": {"autorise": autorise, "motif": motif}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["verdict(chemin: String) -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "confinekit", "version": "1.3", "classe": "ConfineKit", "fichiers": ["addons/mandelkrafter/ai/core/confine.gd", "tests/confine_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ConfineKit = ConfineKit.new(["projet/src"], ["secret", ".tmp"])
	var v1: Dictionary = k.verdict("projet/src/main.gd")
	resultats.append({"nom": "autorise", "ok": bool(v1.get("resultat", {}).get("autorise", false))})
	var v2: Dictionary = k.verdict("autre/main.gd")
	resultats.append({"nom": "hors_perimetre", "ok": not bool(v2.get("resultat", {}).get("autorise", true))})
	var v3: Dictionary = k.verdict("projet/src/secret.gd")
	resultats.append({"nom": "pattern_interdit", "ok": (v3.get("resultat", {}).get("motif", "") as String) == "motif interdit"})
	var v4: Dictionary = k.verdict("projet\\src\\main.gd")
	resultats.append({"nom": "chemin_normalise", "ok": bool(v4.get("resultat", {}).get("autorise", false))})
	var v5: Dictionary = k.verdict("projet/src")
	resultats.append({"nom": "racine_exacte", "ok": bool(v5.get("resultat", {}).get("autorise", false))})
	var vide: ConfineKit = ConfineKit.new()
	var v6: Dictionary = vide.verdict("libre.gd")
	resultats.append({"nom": "perimetre_vide", "ok": not bool(v6.get("resultat", {}).get("autorise", true))})
	resultats.append({"nom": "journal", "ok": int(k.journal().get("resultat", {}).get("entrees", 0)) == 5})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour Confine (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/confine.gd").new(["projet/src"], ["secret", ".tmp"])

func _verifier_autorise() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("projet/src/main.gd")
	return bool(v.get("resultat", {}).get("autorise", false))

func _verifier_hors_perimetre() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("autre/main.gd")
	return not bool(v.get("resultat", {}).get("autorise", true))

func _verifier_pattern_interdit() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("projet/src/secret.gd")
	return (v.get("resultat", {}).get("motif", "") as String) == "motif interdit"

func _verifier_chemin_normalise() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("projet\\src\\main.gd")
	return bool(v.get("resultat", {}).get("autorise", false))

func _verifier_racine_exacte() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("projet/src")
	return bool(v.get("resultat", {}).get("autorise", false))

func _verifier_perimetre_vide() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/confine.gd").new()
	var v: Dictionary = r.verdict("libre.gd")
	return not bool(v.get("resultat", {}).get("autorise", true))

func _verifier_journal() -> bool:
	var r: Object = _fabriquer()
	r.verdict("projet/src/main.gd")
	var v: Dictionary = r.journal()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 1

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["autorise", _verifier_autorise],
		["hors_perimetre", _verifier_hors_perimetre],
		["pattern_interdit", _verifier_pattern_interdit],
		["chemin_normalise", _verifier_chemin_normalise],
		["racine_exacte", _verifier_racine_exacte],
		["perimetre_vide", _verifier_perimetre_vide],
		["journal", _verifier_journal],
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
	print("confine_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/confine.gd" $core
Write-FileUtf8 "tests/confine_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/confine.gd", "tests/confine_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[CONFINEKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[CONFINEKIT] termine."
