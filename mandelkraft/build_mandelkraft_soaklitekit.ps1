# ============================================================
# build_mandelkraft_soaklitekit.ps1 - MONOLITHE SOAKLITE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : mini test d endurance : N iterations d une action, un
#        compteur de memoire simulee qui grossit a chaque tour si
#        le mode "fuite" est actif, detection de derive (memoire
#        finale au dela d un seuil), verdict stable / derive.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/soak_lite.gd    (SoakLite, class_name SoakliteKit)
#   - tests/soak_lite_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : soaklitelance, soaklite_verdict
# Commande : /soaklite
# Cles i18n : soaklite.titre, soaklite.iterations, soaklite.derive, soaklite.stable
# Ligne TOOL protocolkit/uidocs :
#   soaklite_lance(mode, iterations) -> lance le mini soak
#   soaklite_verdict() -> verdict du dernier passage (stable, derive)
# COMMANDS cmdkit : soaklite_lance, soaklite_verdict ; menu ui : SoakLite
# BRANCHE DISPATCH (agentcorekit) :
#   var soaklite_path: String = "res://addons/mandelkrafter/ai/core/soak_lite.gd"
#   if not ResourceLoader.exists(soaklite_path):
#       soaklite_path = ""
#   "soaklitelance": if soaklite_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-soaklitekit
# title: Mandelkraft - SoakLite v1.4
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
		Write-Host "[SOAKLITEKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[SOAKLITEKIT] ecrit : $RelPath"
}

$core = @'
class_name SoakliteKit
extends RefCounted

# SoakLite : mini test d endurance. N iterations ; en mode
# "fuite" la memoire simulee grossit de 2 unites par tour, en
# mode "propre" elle revient a sa base. Derive detectee si la
# memoire finale depasse la base de SEUIL unites.

const SEUIL: int = 100
const PLAFOND_ITERATIONS: int = 10000

var _dernier_verdict: Dictionary = {}

func _init() -> void:
	pass

func lance(mode: String, iterations: int) -> Dictionary:
	if mode != "propre" and mode != "fuite":
		return {"ok": false, "resultat": {}, "error": "mode inconnu : " + mode}
	if iterations < 1 or iterations > PLAFOND_ITERATIONS:
		return {"ok": false, "resultat": {}, "error": "iterations invalides : " + str(iterations)}
	var memoire: int = 0
	var i: int = 0
	while i < iterations:
		if mode == "fuite":
			memoire += 2
		i += 1
	var derive: bool = memoire > SEUIL
	_dernier_verdict = {"mode": mode, "iterations": iterations, "memoire": memoire, "derive": derive}
	return {"ok": true, "resultat": {"memoire": memoire, "derive": derive, "stable": not derive}, "error": ""}

func verdict() -> Dictionary:
	return {"ok": true, "resultat": _dernier_verdict, "error": ""}

func aide() -> Array:
	var methodes: Array = ["lance(mode: String, iterations: int) -> Dictionary", "verdict() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "soaklitekit", "version": "1.3", "classe": "SoakliteKit", "fichiers": ["addons/mandelkrafter/ai/core/soak_lite.gd", "tests/soak_lite_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: SoakliteKit = SoakliteKit.new()
	var v1: Dictionary = k.lance("propre", 500)
	resultats.append({"nom": "stable_sans_fuite", "ok": bool(v1.get("resultat", {}).get("stable", false)) and int(v1.get("resultat", {}).get("memoire", 9)) == 0})
	var v2: Dictionary = k.lance("fuite", 500)
	resultats.append({"nom": "derive_avec_fuite", "ok": bool(v2.get("resultat", {}).get("derive", false)) and int(v2.get("resultat", {}).get("memoire", 0)) == 1000})
	var v3: Dictionary = k.lance("fuite", 40)
	resultats.append({"nom": "seuil", "ok": not bool(v3.get("resultat", {}).get("derive", true)) and int(v3.get("resultat", {}).get("memoire", 0)) == 80})
	resultats.append({"nom": "compteur_iterations", "ok": int(k.verdict().get("resultat", {}).get("iterations", 0)) == 40})
	resultats.append({"nom": "iterations_invalides", "ok": not bool(k.lance("fuite", 0).get("ok", true))})
	resultats.append({"nom": "mode_inconnu", "ok": not bool(k.lance("mou", 10).get("ok", true))})
	var v4: Dictionary = k.lance("fuite", 10000)
	resultats.append({"nom": "plafond", "ok": bool(v4.get("ok", false)) and int(v4.get("resultat", {}).get("memoire", 0)) == 20000})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour SoakLite (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/soak_lite.gd").new()

func _verifier_stable_sans_fuite() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("propre", 500)
	return bool(v.get("resultat", {}).get("stable", false))

func _verifier_derive_avec_fuite() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("fuite", 500)
	return bool(v.get("resultat", {}).get("derive", false))

func _verifier_seuil() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("fuite", 40)
	return not bool(v.get("resultat", {}).get("derive", true))

func _verifier_compteur_iterations() -> bool:
	var r: Object = _fabriquer()
	r.lance("fuite", 40)
	var v: Dictionary = r.verdict()
	return int(v.get("resultat", {}).get("iterations", 0)) == 40

func _verifier_iterations_invalides() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("fuite", 0)
	return not bool(v.get("ok", true))

func _verifier_mode_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("mou", 10)
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("fuite", 10000)
	return bool(v.get("ok", false))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["stable_sans_fuite", _verifier_stable_sans_fuite],
		["derive_avec_fuite", _verifier_derive_avec_fuite],
		["seuil", _verifier_seuil],
		["compteur_iterations", _verifier_compteur_iterations],
		["iterations_invalides", _verifier_iterations_invalides],
		["mode_inconnu", _verifier_mode_inconnu],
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
	print("soaklite_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/soak_lite.gd" $core
Write-FileUtf8 "tests/soak_lite_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/soak_lite.gd", "tests/soak_lite_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[SOAKLITEKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[SOAKLITEKIT] termine."
