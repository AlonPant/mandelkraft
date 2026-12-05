# ============================================================
# build_mandelkraft_deltalogkit.ps1 - MONOLITHE DELTALOG v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : journal de deltas : chaque entree enregistre un
#        changement (cle, valeur avant, valeur apres) ; le journal
#        rejoue les deltas sur un etat initial pour retrouver
#        l etat final, et permet un retour en arriere de N pas.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/delta_log.gd    (DeltaLog, class_name DeltalogKit)
#   - tests/delta_log_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : deltalog_applique, deltalog_rejoue
# Commande : /deltalog
# Cles i18n : deltalog.titre, deltalog.delta, deltalog.rejoue, deltalog.retour
# Ligne TOOL protocolkit/uidocs :
#   deltalog_applique(etat, cle, valeur) -> enregistre un delta
#   deltalog_rejoue(etat, pas) -> rejoue ou annule N deltas
# COMMANDS cmdkit : deltalog_applique, deltalog_rejoue ; menu ui : DeltaLog
# BRANCHE DISPATCH (agentcorekit) :
#   var deltalog_path: String = "res://addons/mandelkrafter/ai/core/delta_log.gd"
#   if not ResourceLoader.exists(deltalog_path):
#       deltalog_path = ""
#   "deltalog_applique": if deltalog_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-deltalogkit
# title: Mandelkraft - DeltaLog v1.4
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
		Write-Host "[DELTALOGKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[DELTALOGKIT] ecrit : $RelPath"
}

$core = @'
class_name DeltalogKit
extends RefCounted

# DeltaLog : journal de deltas. Chaque delta note une cle, la
# valeur avant et la valeur apres. Rejouer les deltas depuis un
# etat initial reconstruit l etat final ; un retour de N pas
# restaure l etat d avant les N derniers deltas. Plafond de
# journal.

const PLAFOND: int = 100

var _deltas: Array = []

func _init() -> void:
	pass

func applique(etat: Dictionary, cle: String, valeur: String) -> Dictionary:
	if cle.length() < 1:
		return {"ok": false, "resultat": {}, "error": "cle vide"}
	var avant: String = str(etat.get(cle, ""))
	_deltas.append({"cle": cle, "avant": avant, "apres": valeur})
	while _deltas.size() > PLAFOND:
		_deltas.pop_front()
	etat[cle] = valeur
	return {"ok": true, "resultat": {"cle": cle, "avant": avant, "apres": valeur, "journal": _deltas.size()}, "error": ""}

func rejoue(etat: Dictionary, depuis_delta: int = 0) -> Dictionary:
	if depuis_delta < 0 or depuis_delta > _deltas.size():
		return {"ok": false, "resultat": {}, "error": "index de delta invalide"}
	var i: int = depuis_delta
	while i < _deltas.size():
		var delta: Dictionary = _deltas[i] as Dictionary
		etat[str(delta.get("cle", ""))] = str(delta.get("apres", ""))
		i += 1
	return {"ok": true, "resultat": {"etat": etat, "rejoues": _deltas.size() - depuis_delta}, "error": ""}

func retour(etat: Dictionary, pas: int) -> Dictionary:
	if pas < 1 or pas > _deltas.size():
		return {"ok": false, "resultat": {}, "error": "nombre de pas invalide"}
	var i: int = 0
	while i < pas:
		var delta: Dictionary = _deltas[_deltas.size() - 1 - i] as Dictionary
		var cle: String = str(delta.get("cle", ""))
		var avant: String = str(delta.get("avant", ""))
		if avant == "" and etat.has(cle) and str(delta.get("apres", "")) == str(etat.get(cle, "")):
			etat.erase(cle)
		else:
			etat[cle] = avant
		i += 1
	var restants: Array = []
	var garde: int = _deltas.size() - pas
	var j: int = 0
	while j < garde:
		restants.append(_deltas[j])
		j += 1
	_deltas = restants
	return {"ok": true, "resultat": {"etat": etat, "annules": pas, "journal": _deltas.size()}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _deltas.size(), "lignes": _deltas}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["applique(etat: Dictionary, cle: String, valeur: String) -> Dictionary", "rejoue(etat: Dictionary, depuis_delta: int = 0) -> Dictionary", "retour(etat: Dictionary, pas: int) -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "deltalogkit", "version": "1.3", "classe": "DeltalogKit", "fichiers": ["addons/mandelkrafter/ai/core/delta_log.gd", "tests/delta_log_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: DeltalogKit = DeltalogKit.new()
	var etat: Dictionary = {"a": "1"}
	var v1: Dictionary = k.applique(etat, "a", "2")
	resultats.append({"nom": "delta_ok", "ok": bool(v1.get("ok", false)) and str(v1.get("resultat", {}).get("avant", "")) == "1" and str(etat.get("a", "")) == "2"})
	var v2: Dictionary = k.applique(etat, "b", "x")
	resultats.append({"nom": "ajout", "ok": bool(v2.get("ok", false)) and str((v2.get("resultat", {}).get("avant", "y") as String)) == "" and str(etat.get("b", "")) == "x"})
	resultats.append({"nom": "valeur_avant", "ok": int(k.journal().get("resultat", {}).get("entrees", 0)) == 2})
	var etat2: Dictionary = {"a": "0", "b": "0"}
	var v3: Dictionary = k.rejoue(etat2, 0)
	var etat3: Dictionary = v3.get("resultat", {}).get("etat", {}) as Dictionary
	resultats.append({"nom": "rejoue", "ok": str(etat3.get("a", "")) == "2" and str(etat3.get("b", "")) == "x"})
	var etat4: Dictionary = {"a": "2", "b": "x"}
	var v4: Dictionary = k.retour(etat4, 1)
	var etat5: Dictionary = v4.get("resultat", {}).get("etat", {}) as Dictionary
	resultats.append({"nom": "retour_arriere", "ok": str(etat5.get("b", "")) == "" and int(v4.get("resultat", {}).get("journal", 0)) == 1})
	var p: DeltalogKit = DeltalogKit.new()
	var gros: Dictionary = {}
	for i in range(105):
		p.applique(gros, "cle" + str(i), "v")
	resultats.append({"nom": "plafond", "ok": int(p.journal().get("resultat", {}).get("entrees", 0)) == 100})
	resultats.append({"nom": "cle_vide", "ok": not bool(k.applique(etat, "", "v").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour DeltaLog (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/delta_log.gd").new()

func _verifier_delta_ok() -> bool:
	var r: Object = _fabriquer()
	var etat: Dictionary = {"a": "1"}
	var v: Dictionary = r.applique(etat, "a", "2")
	return bool(v.get("ok", false)) and str(etat.get("a", "")) == "2"

func _verifier_ajout() -> bool:
	var r: Object = _fabriquer()
	var etat: Dictionary = {}
	var v: Dictionary = r.applique(etat, "b", "x")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return str(res.get("avant", "y")) == "" and str(etat.get("b", "")) == "x"

func _verifier_valeur_avant() -> bool:
	var r: Object = _fabriquer()
	var etat: Dictionary = {"a": "1"}
	r.applique(etat, "a", "2")
	var j: Dictionary = r.journal()
	var lignes: Array = j.get("resultat", {}).get("lignes", []) as Array
	if lignes.size() != 1:
		return false
	return str((lignes[0] as Dictionary).get("avant", "")) == "1"

func _verifier_rejoue() -> bool:
	var r: Object = _fabriquer()
	var etat: Dictionary = {"a": "1"}
	r.applique(etat, "a", "2")
	var cible: Dictionary = {"a": "0"}
	var v: Dictionary = r.rejoue(cible, 0)
	var etat_final: Dictionary = v.get("resultat", {}).get("etat", {}) as Dictionary
	return str(etat_final.get("a", "")) == "2"

func _verifier_retour_arriere() -> bool:
	var r: Object = _fabriquer()
	var etat: Dictionary = {"a": "1"}
	r.applique(etat, "a", "2")
	var v: Dictionary = r.retour(etat, 1)
	var etat_final: Dictionary = v.get("resultat", {}).get("etat", {}) as Dictionary
	return str(etat_final.get("a", "")) == "1"

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: Dictionary = {}
	for i in range(105):
		r.applique(gros, "cle" + str(i), "v")
	var j: Dictionary = r.journal()
	return int(j.get("resultat", {}).get("entrees", 0)) == 100

func _verifier_cle_vide() -> bool:
	var r: Object = _fabriquer()
	var etat: Dictionary = {}
	var v: Dictionary = r.applique(etat, "", "v")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["delta_ok", _verifier_delta_ok],
		["ajout", _verifier_ajout],
		["valeur_avant", _verifier_valeur_avant],
		["rejoue", _verifier_rejoue],
		["retour_arriere", _verifier_retour_arriere],
		["plafond", _verifier_plafond],
		["cle_vide", _verifier_cle_vide],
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
	print("deltalog_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/delta_log.gd" $core
Write-FileUtf8 "tests/delta_log_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/delta_log.gd", "tests/delta_log_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[DELTALOGKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[DELTALOGKIT] termine."
