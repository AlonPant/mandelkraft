# ============================================================
# build_mandelkraft_mockclockkit.ps1 - MONOLITHE MOCKCLOCK v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : horloge factice pour les tests : temps courant en
#        secondes, avance manuelle, minuteurs nommes avec
#        echeance, expiration quand le temps depasse l echeance,
#        annulation, liste des minutes expirees.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/mock_clock.gd    (MockClock, class_name MockclockKit)
#   - tests/mock_clock_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : mockclock_maintenant, mockclock_programme
# Commande : /mockclock
# Cles i18n : mockclock.titre, mockclock.minuteur, mockclock.expire, mockclock.annule
# Ligne TOOL protocolkit/uidocs :
#   mockclock_maintenant() -> temps courant de l horloge factice
#   mockclock_programme(nom, duree) -> programme un minuteur
# COMMANDS cmdkit : mockclock_maintenant, mockclock_programme ; menu ui : MockClock
# BRANCHE DISPATCH (agentcorekit) :
#   var mockclock_path: String = "res://addons/mandelkrafter/ai/core/mock_clock.gd"
#   if not ResourceLoader.exists(mockclock_path):
#       mockclock_path = ""
#   "mockclock_maintenant": if mockclock_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-mockclockkit
# title: Mandelkraft - MockClock v1.4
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
		Write-Host "[MOCKCLOCKKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[MOCKCLOCKKIT] ecrit : $RelPath"
}

$core = @'
class_name MockclockKit
extends RefCounted

# MockClock : horloge factice pour les tests. Temps courant en
# secondes avance a la main ; minuteurs nommes avec echeance ;
# expiration verifiee a la demande ; annulation ; liste des
# minuteurs expires.

var _maintenant: int = 0
var _minuteurs: Dictionary = {}

func _init() -> void:
	pass

func avance(secondes: int) -> Dictionary:
	if secondes < 0:
		return {"ok": false, "resultat": {}, "error": "avance negative"}
	_maintenant += secondes
	return {"ok": true, "resultat": {"maintenant": _maintenant}, "error": ""}

func maintenant() -> Dictionary:
	return {"ok": true, "resultat": {"maintenant": _maintenant}, "error": ""}

func programme(nom: String, duree: int) -> Dictionary:
	if nom.length() < 1 or nom.length() > 32:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if duree < 1:
		return {"ok": false, "resultat": {}, "error": "duree invalide : " + str(duree)}
	if _minuteurs.has(nom):
		return {"ok": false, "resultat": {}, "error": "minuteurs dupliques : " + nom}
	_minuteurs[nom] = {"echeance": _maintenant + duree}
	return {"ok": true, "resultat": {"nom": nom, "echeance": _maintenant + duree}, "error": ""}

func annule(nom: String) -> Dictionary:
	if not _minuteurs.has(nom):
		return {"ok": false, "resultat": {}, "error": "minuteur inconnu : " + nom}
	_minuteurs.erase(nom)
	return {"ok": true, "resultat": {"nom": nom}, "error": ""}

func expirees() -> Dictionary:
	var liste: Array = []
	for nom in _minuteurs.keys():
		var minuteur: Dictionary = _minuteurs[nom] as Dictionary
		if _maintenant >= int(minuteur.get("echeance", 0)):
			liste.append(str(nom))
	return {"ok": true, "resultat": {"expirees": liste, "total": liste.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["avance(secondes: int) -> Dictionary", "maintenant() -> Dictionary", "programme(nom: String, duree: int) -> Dictionary", "annule(nom: String) -> Dictionary", "expirees() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "mockclockkit", "version": "1.3", "classe": "MockclockKit", "fichiers": ["addons/mandelkrafter/ai/core/mock_clock.gd", "tests/mock_clock_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: MockclockKit = MockclockKit.new()
	resultats.append({"nom": "temps_zero", "ok": int(k.maintenant().get("resultat", {}).get("maintenant", 9)) == 0})
	k.avance(30)
	resultats.append({"nom": "avance", "ok": int(k.maintenant().get("resultat", {}).get("maintenant", 0)) == 30})
	k.programme("sync", 100)
	resultats.append({"nom": "minuteur_pas_encore", "ok": int(k.expirees().get("resultat", {}).get("total", 9)) == 0})
	k.avance(70)
	resultats.append({"nom": "minuteur_expire", "ok": (k.expirees().get("resultat", {}).get("expirees", []) as Array).has("sync")})
	k.avance(-1)
	resultats.append({"nom": "avance_negative", "ok": not bool(k.avance(-1).get("ok", true))})
	k.programme("purge", 50)
	var v1: Dictionary = k.annule("purge")
	resultats.append({"nom": "annule", "ok": bool(v1.get("ok", false)) and not (k.expirees().get("resultat", {}).get("expirees", []) as Array).has("purge")})
	resultats.append({"nom": "minuteurs_dupliques", "ok": not bool(k.programme("sync", 10).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour MockClock (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/mock_clock.gd").new()

func _verifier_temps_zero() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.maintenant()
	return int(v.get("resultat", {}).get("maintenant", 9)) == 0

func _verifier_avance() -> bool:
	var r: Object = _fabriquer()
	r.avance(30)
	var v: Dictionary = r.maintenant()
	return int(v.get("resultat", {}).get("maintenant", 0)) == 30

func _verifier_minuteur_expire() -> bool:
	var r: Object = _fabriquer()
	r.programme("sync", 10)
	r.avance(10)
	var v: Dictionary = r.expirees()
	return (v.get("resultat", {}).get("expirees", []) as Array).has("sync")

func _verifier_minuteurs_pas_encore() -> bool:
	var r: Object = _fabriquer()
	r.programme("sync", 10)
	r.avance(5)
	var v: Dictionary = r.expirees()
	return int(v.get("resultat", {}).get("total", 9)) == 0

func _verifier_annule() -> bool:
	var r: Object = _fabriquer()
	r.programme("sync", 10)
	var v: Dictionary = r.annule("sync")
	return bool(v.get("ok", false))

func _verifier_minuteurs_dupliques() -> bool:
	var r: Object = _fabriquer()
	r.programme("sync", 10)
	var v: Dictionary = r.programme("sync", 10)
	return not bool(v.get("ok", true))

func _verifier_expirees() -> bool:
	var r: Object = _fabriquer()
	r.programme("a", 5)
	r.programme("b", 50)
	r.avance(10)
	var v: Dictionary = r.expirees()
	return int(v.get("resultat", {}).get("total", 0)) == 1 and str((v.get("resultat", {}).get("expirees", [])[0] as String)) == "a"

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["temps_zero", _verifier_temps_zero],
		["avance", _verifier_avance],
		["minuteur_expire", _verifier_minuteur_expire],
		["minuteur_pas_encore", _verifier_minuteurs_pas_encore],
		["annule", _verifier_annule],
		["minuteurs_dupliques", _verifier_minuteurs_dupliques],
		["expirees", _verifier_expirees],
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
	print("mockclock_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/mock_clock.gd" $core
Write-FileUtf8 "tests/mock_clock_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/mock_clock.gd", "tests/mock_clock_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[MOCKCLOCKKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[MOCKCLOCKKIT] termine."
