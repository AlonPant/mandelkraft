# ============================================================
# build_mandelkraft_effortlogkit.ps1 - MONOLITHE EFFORTLOG v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : journal d effort : entrees (tache, minutes), total par
#        tache, total global, entree invalide refusee, plafond
#        d entrees, top des taches (tri manuel sans lambda).
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/effort_log.gd    (EffortLog, class_name EffortlogKit)
#   - tests/effort_log_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : effortlog_ajoute, effortlog_total
# Commande : /effortlog
# Cles i18n : effortlog.titre, effortlog.entree, effortlog.total, effortlog.top
# Ligne TOOL protocolkit/uidocs :
#   effortlog_ajoute(tache, minutes) -> enregistre du temps
#   effortlog_total(tache) -> total de minutes pour une tache
# COMMANDS cmdkit : effortlog_ajoute, effortlog_total ; menu ui : EffortLog
# BRANCHE DISPATCH (agentcorekit) :
#   var effortlog_path: String = "res://addons/mandelkrafter/ai/core/effort_log.gd"
#   if not ResourceLoader.exists(effortlog_path):
#       effortlog_path = ""
#   "effortlog_ajoute": if effortlog_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-effortlogkit
# title: Mandelkraft - EffortLog v1.4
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
		Write-Host "[EFFORTLOGKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[EFFORTLOGKIT] ecrit : $RelPath"
}

$core = @'
class_name EffortlogKit
extends RefCounted

# EffortLog : journal d effort. Entrees (tache, minutes) ;
# total par tache, total global ; top des taches triees par
# temps decroissant (tri manuel par insertion, sans lambda) ;
# plafond d entrees, entree invalide refusee.

const PLAFOND_ENTREES: int = 100

var _entrees: Dictionary = {}

func _init() -> void:
	pass

func ajoute(tache: String, minutes: int) -> Dictionary:
	if tache.length() < 1 or tache.length() > 40:
		return {"ok": false, "resultat": {}, "error": "tache invalide : " + tache}
	if minutes < 1 or minutes > 1440:
		return {"ok": false, "resultat": {}, "error": "minutes invalides : " + str(minutes)}
	if _entrees.size() >= PLAFOND_ENTREES and not _entrees.has(tache):
		return {"ok": false, "resultat": {}, "error": "plafond d entrees atteint"}
	var actuel: int = 0
	if _entrees.has(tache):
		actuel = int(_entrees[tache])
	_entrees[tache] = actuel + minutes
	return {"ok": true, "resultat": {"tache": tache, "total": actuel + minutes}, "error": ""}

func total(tache: String) -> Dictionary:
	if not _entrees.has(tache):
		return {"ok": false, "resultat": {}, "error": "tache inconnue : " + tache}
	return {"ok": true, "resultat": {"tache": tache, "minutes": int(_entrees[tache])}, "error": ""}

func total_global() -> Dictionary:
	var somme: int = 0
	for t in _entrees.keys():
		somme += int(_entrees[t])
	return {"ok": true, "resultat": {"minutes": somme, "taches": _entrees.size()}, "error": ""}

func top() -> Dictionary:
	var paires: Array = []
	for t in _entrees.keys():
		paires.append({"tache": str(t), "minutes": int(_entrees[t])})
	var trie: Array = []
	for p in paires:
		var insere: bool = false
		var i: int = 0
		while i < trie.size() and not insere:
			if int((p as Dictionary).get("minutes", 0)) > int((trie[i] as Dictionary).get("minutes", 0)):
				trie.insert(i, p)
				insere = true
			i += 1
		if not insere:
			trie.append(p)
	return {"ok": true, "resultat": {"classement": trie}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(tache: String, minutes: int) -> Dictionary", "total(tache: String) -> Dictionary", "total_global() -> Dictionary", "top() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "effortlogkit", "version": "1.3", "classe": "EffortlogKit", "fichiers": ["addons/mandelkrafter/ai/core/effort_log.gd", "tests/effort_log_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: EffortlogKit = EffortlogKit.new()
	k.ajoute("scan", 30)
	resultats.append({"nom": "ajoute", "ok": bool(k.total("scan").get("ok", false))})
	k.ajoute("scan", 20)
	k.ajoute("parse", 60)
	resultats.append({"nom": "total_par_tache", "ok": int(k.total("scan").get("resultat", {}).get("minutes", 0)) == 50})
	resultats.append({"nom": "total_global", "ok": int(k.total_global().get("resultat", {}).get("minutes", 0)) == 110 and int(k.total_global().get("resultat", {}).get("taches", 0)) == 2})
	resultats.append({"nom": "invalide", "ok": not bool(k.ajoute("", 10).get("ok", true)) and not bool(k.ajoute("x", 0).get("ok", true))})
	var t: Array = k.top().get("resultat", {}).get("classement", []) as Array
	resultats.append({"nom": "top", "ok": str((t[0] as Dictionary).get("tache", "")) == "parse" and str((t[1] as Dictionary).get("tache", "")) == "scan"})
	k.ajoute("scan", 30)
	k.ajoute("scan", 30)
	resultats.append({"nom": "entrees_multiples", "ok": int(k.total("scan").get("resultat", {}).get("minutes", 0)) == 130})
	var gros: EffortlogKit = EffortlogKit.new()
	var i: int = 0
	while i < 100:
		gros.ajoute("t" + str(i), 1)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.ajoute("de_trop", 1).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour EffortLog (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/effort_log.gd").new()

func _verifier_ajoute() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("scan", 30)
	var v: Dictionary = r.total("scan")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("minutes", 0)) == 30

func _verifier_total_par_tache() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("scan", 30)
	r.ajoute("scan", 20)
	var v: Dictionary = r.total("scan")
	return int(v.get("resultat", {}).get("minutes", 0)) == 50

func _verifier_total_global() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("scan", 30)
	r.ajoute("parse", 60)
	var v: Dictionary = r.total_global()
	return int(v.get("resultat", {}).get("minutes", 0)) == 90

func _verifier_invalide() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.ajoute("", 10)
	var b: Dictionary = r.ajoute("x", 0)
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_top() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("scan", 30)
	r.ajoute("parse", 60)
	var t: Array = r.top().get("resultat", {}).get("classement", []) as Array
	return str((t[0] as Dictionary).get("tache", "")) == "parse"

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 100:
		r.ajoute("t" + str(i), 1)
		i += 1
	var v: Dictionary = r.ajoute("de_trop", 1)
	return not bool(v.get("ok", true))

func _verifier_entrees_multiples() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("scan", 10)
	r.ajoute("scan", 10)
	r.ajoute("scan", 10)
	var v: Dictionary = r.total("scan")
	return int(v.get("resultat", {}).get("minutes", 0)) == 30

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajoute", _verifier_ajoute],
		["total_par_tache", _verifier_total_par_tache],
		["total_global", _verifier_total_global],
		["invalide", _verifier_invalide],
		["plafond", _verifier_plafond],
		["top", _verifier_top],
		["entrees_multiples", _verifier_entrees_multiples],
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
	print("effortlog_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/effort_log.gd" $core
Write-FileUtf8 "tests/effort_log_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/effort_log.gd", "tests/effort_log_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[EFFORTLOGKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[EFFORTLOGKIT] termine."
