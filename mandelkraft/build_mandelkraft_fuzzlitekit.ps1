# ============================================================
# build_mandelkraft_fuzzlitekit.ps1 - MONOLITHE FUZZLITE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : mini fuzzing deterministe : entrees hostiles tirees
#        d une graine (chaine longue, caracteres speciaux, vide,
#        entier extreme), comportement cible declare ("tolerant"
#        ou "strict"), N iterations, echecs enregistres avec
#        l entree fautive, plafond d echecs.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/fuzz_lite.gd    (FuzzLite, class_name FuzzliteKit)
#   - tests/fuzz_lite_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : fuzzlite_lance, fuzzlite_rechecs
# Commande : /fuzzlite
# Cles i18n : fuzzlite.titre, fuzzlite.lance, fuzzlite.echec, fuzzlite.rechecs
# Ligne TOOL protocolkit/uidocs :
#   fuzzlite_lance(mode, iterations) -> lance le fuzzing d un mode
#   fuzzlite_rechecs() -> echecs enregistres avec entree fautive
# COMMANDS cmdkit : fuzzlite_lance, fuzzlite_rechecs ; menu ui : FuzzLite
# BRANCHE DISPATCH (agentcorekit) :
#   var fuzzlite_path: String = "res://addons/mandelkrafter/ai/core/fuzz_lite.gd"
#   if not ResourceLoader.exists(fuzzlite_path):
#       fuzzlite_path = ""
#   "fuzzlite_lance": if fuzzlite_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-fuzzlitekit
# title: Mandelkraft - FuzzLite v1.4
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
		Write-Host "[FUZZLITEKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[FUZZLITEKIT] ecrit : $RelPath"
}

$core = @'
class_name FuzzliteKit
extends RefCounted

# FuzzLite : mini fuzzing deterministe. Entrees hostiles tirees
# d une graine : chaine longue, caracteres speciaux, chaine vide,
# entier extreme. La cible est un comportement declare :
# "tolerant" accepte tout, "strict" refuse les entrees de plus de
# 100 caracteres, vides ou avec un entier extreme. Les echecs
# sont enregistres avec l entree fautive (tronquee).

const PLAFOND_ECHECS: int = 50
const ENTREES_PAR_TOUR: int = 4

var _graine: int
var _rechecs: Array = []

func _init(graine: int = 1) -> void:
	_graine = graine

func _suivant() -> int:
	_graine = (_graine * 1103515245 + 12345) % 2147483648
	return _graine

func _entree_hostile(index: int) -> Array:
	var classe: int = index % ENTREES_PAR_TOUR
	if classe == 0:
		var longue: String = ""
		var i: int = 0
		while i < 200:
			longue += "x"
			i += 1
		return [longue, 0]
	if classe == 1:
		return ["<>{}|;!*", 0]
	if classe == 2:
		return ["", 0]
	return ["normal", 2147483647]

func _cible_accepte(mode: String, entree: String, nombre: int) -> bool:
	if mode == "tolerant":
		return true
	if entree.length() > 100 or entree.length() == 0 or nombre > 1000:
		return false
	return true

func lance(mode: String, iterations: int) -> Dictionary:
	if mode != "tolerant" and mode != "strict":
		return {"ok": false, "resultat": {}, "error": "mode inconnu : " + mode}
	if iterations < 1 or iterations > 100:
		return {"ok": false, "resultat": {}, "error": "iterations invalides : " + str(iterations)}
	var i: int = 0
	var echecs: int = 0
	while i < iterations:
		var entree: Array = _entree_hostile(_suivant() % 1000)
		var texte: String = str(entree[0])
		var nombre: int = int(entree[1])
		if not _cible_accepte(mode, texte, nombre):
			echecs += 1
			if _rechecs.size() < PLAFOND_ECHECS:
				var extrait: String = texte
				if extrait.length() > 20:
					extrait = extrait.substr(0, 20)
				_rechecs.append({"iteration": i, "entree": extrait, "nombre": nombre})
		i += 1
	return {"ok": true, "resultat": {"iterations": iterations, "echecs": echecs}, "error": ""}

func rechecs() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _rechecs.size(), "lignes": _rechecs}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["lance(mode: String, iterations: int) -> Dictionary", "rechecs() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "fuzzlitekit", "version": "1.3", "classe": "FuzzliteKit", "fichiers": ["addons/mandelkrafter/ai/core/fuzz_lite.gd", "tests/fuzz_lite_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: FuzzliteKit = FuzzliteKit.new(7)
	var v1: Dictionary = k.lance("tolerant", 40)
	resultats.append({"nom": "cible_tolerante", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("echecs", 1)) == 0})
	var v2: Dictionary = k.lance("strict", 40)
	resultats.append({"nom": "cible_stricte", "ok": int(v2.get("resultat", {}).get("echecs", 0)) > 0})
	var trouve_vide: bool = false
	for e in k.rechecs().get("resultat", {}).get("lignes", []) as Array:
		if (e as Dictionary).get("entree", "") == "":
			trouve_vide = true
	resultats.append({"nom": "entree_vide", "ok": trouve_vide})
	var trouve_longue: bool = false
	for e in k.rechecs().get("resultat", {}).get("lignes", []) as Array:
		if (e as Dictionary).get("entree", "").find("x") >= 0:
			trouve_longue = true
	resultats.append({"nom": "chaine_longue", "ok": trouve_longue})
	var trouve_extreme: bool = false
	for e in k.rechecs().get("resultat", {}).get("lignes", []) as Array:
		if int((e as Dictionary).get("nombre", 0)) == 2147483647:
			trouve_extreme = true
	resultats.append({"nom": "entier_extreme", "ok": trouve_extreme})
	resultats.append({"nom": "echecs_enregistres", "ok": int(k.rechecs().get("resultat", {}).get("entrees", 0)) <= 50})
	resultats.append({"nom": "iterations_invalides", "ok": not bool(k.lance("strict", 0).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour FuzzLite (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/fuzz_lite.gd").new(7)

func _verifier_cible_tolerante() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("tolerant", 40)
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("echecs", 1)) == 0

func _verifier_cible_stricte() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("strict", 40)
	return int(v.get("resultat", {}).get("echecs", 0)) > 0

func _verifier_entree_vide() -> bool:
	var r: Object = _fabriquer()
	r.lance("strict", 40)
	var lignes: Array = r.rechecs().get("resultat", {}).get("lignes", []) as Array
	for e in lignes:
		if (e as Dictionary).get("entree", "") == "":
			return true
	return false

func _verifier_chaine_longue() -> bool:
	var r: Object = _fabriquer()
	r.lance("strict", 40)
	var lignes: Array = r.rechecs().get("resultat", {}).get("lignes", []) as Array
	for e in lignes:
		if (e as Dictionary).get("entree", "").find("x") >= 0:
			return true
	return false

func _verifier_entier_extreme() -> bool:
	var r: Object = _fabriquer()
	r.lance("strict", 40)
	var lignes: Array = r.rechecs().get("resultat", {}).get("lignes", []) as Array
	for e in lignes:
		if int((e as Dictionary).get("nombre", 0)) == 2147483647:
			return true
	return false

func _verifier_echecs_enregistres() -> bool:
	var r: Object = _fabriquer()
	r.lance("strict", 100)
	var v: Dictionary = r.rechecs()
	return int(v.get("resultat", {}).get("entrees", 0)) <= 50

func _verifier_iterations_invalides() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("strict", 0)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["cible_tolerante", _verifier_cible_tolerante],
		["cible_stricte", _verifier_cible_stricte],
		["entree_vide", _verifier_entree_vide],
		["chaine_longue", _verifier_chaine_longue],
		["entier_extreme", _verifier_entier_extreme],
		["echecs_enregistres", _verifier_echecs_enregistres],
		["iterations_invalides", _verifier_iterations_invalides],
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
	print("fuzzlite_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/fuzz_lite.gd" $core
Write-FileUtf8 "tests/fuzz_lite_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/fuzz_lite.gd", "tests/fuzz_lite_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[FUZZLITEKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[FUZZLITEKIT] termine."
