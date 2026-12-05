# ============================================================
# build_mandelkraft_randpickkit.ps1 - MONOLITHE RANDPICK v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : tirage pseudo aleatoire reproductible : generateur a
#        graine (LCG simple), tirage d un entier dans un
#        intervalle, tirage d un element d une liste, meme
#        graine = meme sequence, intervalle invalide refuse.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/rand_pick.gd    (RandPick, class_name RandpickKit)
#   - tests/rand_pick_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : randpick_entier, randpick_element
# Commande : /randpick
# Cles i18n : randpick.titre, randpick.tirage, randpick.graine, randpick.sequence
# Ligne TOOL protocolkit/uidocs :
#   randpick_entier(min, max) -> entier pseudo aleatoire dans [min, max]
#   randpick_element(liste) -> element tire d une liste
# COMMANDS cmdkit : randpick_entier, randpick_element ; menu ui : RandPick
# BRANCHE DISPATCH (agentcorekit) :
#   var randpick_path: String = "res://addons/mandelkrafter/ai/core/rand_pick.gd"
#   if not ResourceLoader.exists(randpick_path):
#       randpick_path = ""
#   "randpick_entier": if randpick_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-randpickkit
# title: Mandelkraft - RandPick v1.4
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
		Write-Host "[RANDPICKKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[RANDPICKKIT] ecrit : $RelPath"
}

$core = @'
class_name RandpickKit
extends RefCounted

# RandPick : tirages pseudo aleatoires reproductibles. LCG
# simple : etat = (etat * 1103515245 + 12345) modulo 2^31.
# Meme graine = meme sequence. Tirage d un entier dans un
# intervalle ferme, tirage d un element d une liste.

const MODULO: int = 2147483648

var _etat: int

func _init(graine: int = 1) -> void:
	_etat = graine % MODULO
	if _etat == 0:
		_etat = 1

func entier(mini: int, maxi: int) -> Dictionary:
	if maxi < mini:
		return {"ok": false, "resultat": {}, "error": "intervalle invalide : " + str(mini) + "-" + str(maxi)}
	if maxi - mini > 1000000:
		return {"ok": false, "resultat": {}, "error": "intervalle trop grand"}
	_etat = (_etat * 1103515245 + 12345) % MODULO
	var valeur: int = mini + (_etat % (maxi - mini + 1))
	return {"ok": true, "resultat": {"valeur": valeur}, "error": ""}

func element(liste: Array) -> Dictionary:
	if liste.size() == 0:
		return {"ok": false, "resultat": {}, "error": "liste vide"}
	var t: Dictionary = entier(0, liste.size() - 1)
	var valeur: String = str(liste[int(t.get("resultat", {}).get("valeur", 0))])
	return {"ok": true, "resultat": {"valeur": valeur}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["entier(mini: int, maxi: int) -> Dictionary", "element(liste: Array) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "randpickkit", "version": "1.3", "classe": "RandpickKit", "fichiers": ["addons/mandelkrafter/ai/core/rand_pick.gd", "tests/rand_pick_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var a: RandpickKit = RandpickKit.new(42)
	var v1: Dictionary = a.entier(1, 10)
	resultats.append({"nom": "intervalle", "ok": int(v1.get("resultat", {}).get("valeur", 0)) >= 1 and int(v1.get("resultat", {}).get("valeur", 0)) <= 10})
	var b: RandpickKit = RandpickKit.new(42)
	var c: RandpickKit = RandpickKit.new(42)
	var x: Dictionary = b.entier(1, 100)
	var y: Dictionary = c.entier(1, 100)
	resultats.append({"nom": "reproductible", "ok": int(x.get("resultat", {}).get("valeur", 0)) == int(y.get("resultat", {}).get("valeur", 0))})
	var d: RandpickKit = RandpickKit.new(43)
	var z: Dictionary = d.entier(1, 100)
	resultats.append({"nom": "sequences_differentes", "ok": int(z.get("resultat", {}).get("valeur", 0)) != int(x.get("resultat", {}).get("valeur", 0))})
	var e: RandpickKit = RandpickKit.new(7)
	var el: Dictionary = e.element(["rouge", "vert", "bleu"])
	var ev: String = str(el.get("resultat", {}).get("valeur", ""))
	resultats.append({"nom": "element_liste", "ok": ev == "rouge" or ev == "vert" or ev == "bleu"})
	resultats.append({"nom": "liste_vide", "ok": not bool(e.element([]).get("ok", true))})
	resultats.append({"nom": "intervalle_invalide", "ok": not bool(e.entier(10, 1).get("ok", true))})
	var dans_bornes: bool = true
	var i: int = 0
	while i < 50:
		var t: Dictionary = e.entier(5, 9)
		var n: int = int(t.get("resultat", {}).get("valeur", 0))
		if n < 5 or n > 9:
			dans_bornes = false
		i += 1
	resultats.append({"nom": "dans_bornes", "ok": dans_bornes})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour RandPick (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/rand_pick.gd").new(42)

func _verifier_intervalle() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.entier(1, 10)
	var n: int = int(v.get("resultat", {}).get("valeur", 0))
	return n >= 1 and n <= 10

func _verifier_reproductible() -> bool:
	var a: Object = _fabriquer()
	var b: Object = _fabriquer()
	var x: Dictionary = a.entier(1, 100)
	var y: Dictionary = b.entier(1, 100)
	return int(x.get("resultat", {}).get("valeur", 0)) == int(y.get("resultat", {}).get("valeur", 0))

func _verifier_sequences_differentes() -> bool:
	var a: Object = _fabriquer()
	var b: Object = load("res://addons/mandelkrafter/ai/core/rand_pick.gd").new(43)
	var x: Dictionary = a.entier(1, 100)
	var y: Dictionary = b.entier(1, 100)
	return int(x.get("resultat", {}).get("valeur", 0)) != int(y.get("resultat", {}).get("valeur", 0))

func _verifier_element_liste() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.element(["rouge", "vert", "bleu"])
	var ev: String = str(v.get("resultat", {}).get("valeur", ""))
	return ev == "rouge" or ev == "vert" or ev == "bleu"

func _verifier_liste_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.element([])
	return not bool(v.get("ok", true))

func _verifier_intervalle_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.entier(10, 1)
	return not bool(v.get("ok", true))

func _verifier_dans_bornes() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 50:
		var t: Dictionary = r.entier(5, 9)
		var n: int = int(t.get("resultat", {}).get("valeur", 0))
		if n < 5 or n > 9:
			return false
		i += 1
	return true

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["intervalle", _verifier_intervalle],
		["reproductible", _verifier_reproductible],
		["sequences_differentes", _verifier_sequences_differentes],
		["element_liste", _verifier_element_liste],
		["liste_vide", _verifier_liste_vide],
		["intervalle_invalide", _verifier_intervalle_invalide],
		["dans_bornes", _verifier_dans_bornes],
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
	print("randpick_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/rand_pick.gd" $core
Write-FileUtf8 "tests/rand_pick_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/rand_pick.gd", "tests/rand_pick_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[RANDPICKKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[RANDPICKKIT] termine."
