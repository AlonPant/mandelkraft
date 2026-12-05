# ============================================================
# build_mandelkraft_retryplankit.ps1 - MONOLITHE RETRYPLAN v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : plan de retents : delais croissants (backoff lineaire
#        ou exponentiel), nombre max d essais, delai apres N
#        echecs, plafond de delai, plan invalide refuse.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/retry_plan.gd    (RetryPlan, class_name Retryplankit)
#   - tests/retry_plan_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : retryplan_delai, retryplan_plan
# Commande : /retryplan
# Cles i18n : retryplan.titre, retryplan.essai, retryplan.delai, retryplan.max
# Ligne TOOL protocolkit/uidocs :
#   retryplan_delai(echecs) -> delai a attendre apres N echecs
#   retryplan_plan() -> plan complet des delais
# COMMANDS cmdkit : retryplan_delai, retryplan_plan ; menu ui : RetryPlan
# BRANCHE DISPATCH (agentcorekit) :
#   var retryplan_path: String = "res://addons/mandelkrafter/ai/core/retry_plan.gd"
#   if not ResourceLoader.exists(retryplan_path):
#       retryplan_path = ""
#   "retryplan_delai": if retryplan_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-retryplankit
# title: Mandelkraft - RetryPlan v1.4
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
		Write-Host "[RETRYPLANKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[RETRYPLANKIT] ecrit : $RelPath"
}

$core = @'
class_name Retryplankit
extends RefCounted

# RetryPlan : plan de retents. Delai apres N echecs : mode
# lineaire (base * N) ou exponentiel (base * 2^(N-1)), plafonne
# par PLAFOND_DELAI. Au dela du nombre max d essais, delai 0
# (on abandonne). Plafond de delai, plan invalide refuse.

const PLAFOND_DELAI: int = 3600
const MAX_ESSAIS: int = 5

var _mode: String = "lineaire"
var _base: int = 10

func _init() -> void:
	pass

func configure(mode: String, base: int) -> Dictionary:
	if mode != "lineaire" and mode != "exponentiel":
		return {"ok": false, "resultat": {}, "error": "plan invalide : " + mode}
	if base < 1 or base > 600:
		return {"ok": false, "resultat": {}, "error": "base invalide : " + str(base)}
	_mode = mode
	_base = base
	return {"ok": true, "resultat": {"mode": mode, "base": base}, "error": ""}

func delai(echecs: int) -> Dictionary:
	if echecs < 0:
		return {"ok": false, "resultat": {}, "error": "echecs negatifs"}
	if echecs >= MAX_ESSAIS:
		return {"ok": true, "resultat": {"delai": 0, "abandon": true}, "error": ""}
	var d: int = 0
	if _mode == "lineaire":
		d = _base * (echecs + 1)
	else:
		d = _base
		var i: int = 0
		while i < echecs:
			d = d * 2
			i += 1
	if d > PLAFOND_DELAI:
		d = PLAFOND_DELAI
	return {"ok": true, "resultat": {"delai": d, "abandon": false}, "error": ""}

func plan() -> Dictionary:
	var delais: Array = []
	var i: int = 0
	while i < MAX_ESSAIS:
		delais.append(int(delai(i).get("resultat", {}).get("delai", 0)))
		i += 1
	return {"ok": true, "resultat": {"mode": _mode, "base": _base, "delais": delais}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["configure(mode: String, base: int) -> Dictionary", "delai(echecs: int) -> Dictionary", "plan() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "retryplankit", "version": "1.3", "classe": "Retryplankit", "fichiers": ["addons/mandelkrafter/ai/core/retry_plan.gd", "tests/retry_plan_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var lin: Retryplankit = Retryplankit.new()
	lin.configure("lineaire", 10)
	resultats.append({"nom": "lineaire", "ok": int(lin.delai(0).get("resultat", {}).get("delai", 0)) == 10 and int(lin.delai(2).get("resultat", {}).get("delai", 0)) == 30})
	var exp: Retryplankit = Retryplankit.new()
	exp.configure("exponentiel", 10)
	resultats.append({"nom": "exponentiel", "ok": int(exp.delai(0).get("resultat", {}).get("delai", 0)) == 10 and int(exp.delai(3).get("resultat", {}).get("delai", 0)) == 80})
	var grand: Retryplankit = Retryplankit.new()
	grand.configure("exponentiel", 600)
	resultats.append({"nom": "plafond_delai", "ok": int(grand.delai(4).get("resultat", {}).get("delai", 0)) == 3600})
	resultats.append({"nom": "max_echecs", "ok": bool(lin.delai(5).get("resultat", {}).get("abandon", false)) and int(lin.delai(5).get("resultat", {}).get("delai", 9)) == 0})
	resultats.append({"nom": "echecs_zero", "ok": int(lin.delai(0).get("resultat", {}).get("delai", 0)) == 10})
	resultats.append({"nom": "plan_invalide", "ok": not bool(lin.configure("au_pif", 10).get("ok", true)) and not bool(lin.configure("lineaire", 0).get("ok", true))})
	var p: Dictionary = lin.plan().get("resultat", {})
	resultats.append({"nom": "plan_complet", "ok": (p.get("delais", []) as Array).size() == MAX_ESSAIS and int((p.get("delais", []) as Array)[4]) == 0})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour RetryPlan (8 tests). Sans class_name. Sans reseau.
func _fabriquer_lineaire() -> Object:
	var r: Object = load("res://addons/mandelkrafter/ai/core/retry_plan.gd").new()
	r.configure("lineaire", 10)
	return r

func _verifier_lineaire() -> bool:
	var r: Object = _fabriquer_lineaire()
	var a: Dictionary = r.delai(0)
	var b: Dictionary = r.delai(2)
	return int(a.get("resultat", {}).get("delai", 0)) == 10 and int(b.get("resultat", {}).get("delai", 0)) == 30

func _verifier_exponentiel() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/retry_plan.gd").new()
	r.configure("exponentiel", 10)
	var a: Dictionary = r.delai(0)
	var b: Dictionary = r.delai(3)
	return int(a.get("resultat", {}).get("delai", 0)) == 10 and int(b.get("resultat", {}).get("delai", 0)) == 80

func _verifier_plafond_delai() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/retry_plan.gd").new()
	r.configure("exponentiel", 600)
	var v: Dictionary = r.delai(4)
	return int(v.get("resultat", {}).get("delai", 0)) == 3600

func _verifier_max_echecs() -> bool:
	var r: Object = _fabriquer_lineaire()
	var v: Dictionary = r.delai(5)
	return bool(v.get("resultat", {}).get("abandon", false)) and int(v.get("resultat", {}).get("delai", 9)) == 0

func _verifier_echecs_zero() -> bool:
	var r: Object = _fabriquer_lineaire()
	var v: Dictionary = r.delai(0)
	return int(v.get("resultat", {}).get("delai", 0)) == 10

func _verifier_plan_invalide() -> bool:
	var r: Object = _fabriquer_lineaire()
	var a: Dictionary = r.configure("au_pif", 10)
	var b: Dictionary = r.configure("lineaire", 0)
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_plan_complet() -> bool:
	var r: Object = _fabriquer_lineaire()
	var delais: Array = r.plan().get("resultat", {}).get("delais", []) as Array
	return delais.size() == 5 and int(delais[4]) == 0

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer_lineaire()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["lineaire", _verifier_lineaire],
		["exponentiel", _verifier_exponentiel],
		["plafond_delai", _verifier_plafond_delai],
		["max_echecs", _verifier_max_echecs],
		["echecs_zero", _verifier_echecs_zero],
		["plan_invalide", _verifier_plan_invalide],
		["plan_complet", _verifier_plan_complet],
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
	print("retryplan_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/retry_plan.gd" $core
Write-FileUtf8 "tests/retry_plan_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/retry_plan.gd", "tests/retry_plan_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[RETRYPLANKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[RETRYPLANKIT] termine."
