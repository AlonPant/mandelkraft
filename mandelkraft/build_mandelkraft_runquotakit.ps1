# ============================================================
# build_mandelkraft_runquotakit.ps1 - MONOLITHE RUNQUOTA v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : quota d execution : budget d operations par fenetre,
#        consommation declaree, quota depasse refuse, remise a
#        zero du budget, quota restant, quota invalide refuse.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/run_quota.gd    (RunQuota, class_name Runquotakit)
#   - tests/run_quota_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : runquota_consomme, runquota_restant
# Commande : /runquota
# Cles i18n : runquota.titre, runquota.quota, runquota.restant, runquota.depasse
# Ligne TOOL protocolkit/uidocs :
#   runquota_consomme(n) -> consomme n unites du quota
#   runquota_restant() -> unites restantes
# COMMANDS cmdkit : runquota_consomme, runquota_restant ; menu ui : RunQuota
# BRANCHE DISPATCH (agentcorekit) :
#   var runquota_path: String = "res://addons/mandelkrafter/ai/core/run_quota.gd"
#   if not ResourceLoader.exists(runquota_path):
#       runquota_path = ""
#   "runquota_consomme": if runquota_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-runquotakit
# title: Mandelkraft - RunQuota v1.4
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
		Write-Host "[RUNQUOTAKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[RUNQUOTAKIT] ecrit : $RelPath"
}

$core = @'
class_name Runquotakit
extends RefCounted

# RunQuota : budget d operations. Consommation declaree unite
# par unite ou par lots ; refusee si le quota serait depasse ;
# remise a zero possible ; restant consultable a tout moment.

var _quota: int = 100
var _consomme: int = 0

func _init() -> void:
	pass

func configure(quota: int) -> Dictionary:
	if quota < 1 or quota > 100000:
		return {"ok": false, "resultat": {}, "error": "quota invalide : " + str(quota)}
	_quota = quota
	_consomme = 0
	return {"ok": true, "resultat": {"quota": quota}, "error": ""}

func consomme(n: int) -> Dictionary:
	if n < 1 or n > 10000:
		return {"ok": false, "resultat": {}, "error": "consommation invalide : " + str(n)}
	if _consomme + n > _quota:
		return {"ok": false, "resultat": {}, "error": "quota depasse : " + str(_consomme + n) + "/" + str(_quota)}
	_consomme += n
	return {"ok": true, "resultat": {"consomme": _consomme, "restant": _quota - _consomme}, "error": ""}

func restant() -> Dictionary:
	return {"ok": true, "resultat": {"quota": _quota, "consomme": _consomme, "restant": _quota - _consomme}, "error": ""}

func remise_zero() -> Dictionary:
	_consomme = 0
	return {"ok": true, "resultat": {"restant": _quota}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["configure(quota: int) -> Dictionary", "consomme(n: int) -> Dictionary", "restant() -> Dictionary", "remise_zero() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "runquotakit", "version": "1.3", "classe": "Runquotakit", "fichiers": ["addons/mandelkrafter/ai/core/run_quota.gd", "tests/run_quota_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: Runquotakit = Runquotakit.new()
	k.configure(100)
	var v1: Dictionary = k.consomme(30)
	resultats.append({"nom": "consomme", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("consomme", 0)) == 30})
	resultats.append({"nom": "restant", "ok": int(k.restant().get("resultat", {}).get("restant", 0)) == 70})
	k.consomme(50)
	resultats.append({"nom": "depasse", "ok": not bool(k.consomme(30).get("ok", true))})
	resultats.append({"nom": "consommations_cumulees", "ok": int(k.restant().get("resultat", {}).get("consomme", 0)) == 80})
	k.remise_zero()
	resultats.append({"nom": "remise_zero", "ok": int(k.restant().get("resultat", {}).get("restant", 9)) == 100})
	resultats.append({"nom": "negative", "ok": not bool(k.consomme(-1).get("ok", true))})
	resultats.append({"nom": "quota_invalide", "ok": not bool(k.configure(0).get("ok", true)) and not bool(k.configure(200000).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour RunQuota (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var r: Object = load("res://addons/mandelkrafter/ai/core/run_quota.gd").new()
	r.configure(100)
	return r

func _verifier_consomme() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.consomme(30)
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("consomme", 0)) == 30

func _verifier_depasse() -> bool:
	var r: Object = _fabriquer()
	r.consomme(80)
	var v: Dictionary = r.consomme(30)
	return not bool(v.get("ok", true))

func _verifier_restant() -> bool:
	var r: Object = _fabriquer()
	r.consomme(30)
	var v: Dictionary = r.restant()
	return int(v.get("resultat", {}).get("restant", 0)) == 70

func _verifier_remise_zero() -> bool:
	var r: Object = _fabriquer()
	r.consomme(50)
	r.remise_zero()
	var v: Dictionary = r.restant()
	return int(v.get("resultat", {}).get("restant", 9)) == 100

func _verifier_quota_invalide() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/run_quota.gd").new()
	var a: Dictionary = r.configure(0)
	var b: Dictionary = r.configure(200000)
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_negative() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.consomme(-1)
	return not bool(v.get("ok", true))

func _verifier_consommations_cumulees() -> bool:
	var r: Object = _fabriquer()
	r.consomme(10)
	r.consomme(20)
	r.consomme(30)
	var v: Dictionary = r.restant()
	return int(v.get("resultat", {}).get("consomme", 0)) == 60

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["consomme", _verifier_consomme],
		["depasse", _verifier_depasse],
		["restant", _verifier_restant],
		["remise_zero", _verifier_remise_zero],
		["quota_invalide", _verifier_quota_invalide],
		["negative", _verifier_negative],
		["consommations_cumulees", _verifier_consommations_cumulees],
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
	print("runquota_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/run_quota.gd" $core
Write-FileUtf8 "tests/run_quota_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/run_quota.gd", "tests/run_quota_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[RUNQUOTAKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[RUNQUOTAKIT] termine."
