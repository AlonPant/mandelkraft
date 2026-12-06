# ============================================================
# build_mandelkraft_measurekit.ps1 - MONOLITHE MEASURE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : mesures simples : duree entre deux instants (horloge
#        injectable), moyenne, minimum, maximum d une liste
#        d entiers, liste vide refusee, plafond d echantillons.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/measure.gd    (Measure, class_name MeasureKit)
#   - tests/measure_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : measure_moyenne, measure_duree
# Commande : /measure
# Cles i18n : measure.titre, measure.moyenne, measure.duree, measure.etendue
# Ligne TOOL protocolkit/uidocs :
#   measure_moyenne(valeurs) -> moyenne, min, max d une liste
#   measure_duree(debut, fin) -> duree en secondes entre deux instants
# COMMANDS cmdkit : measure_moyenne, measure_duree ; menu ui : Measure
# BRANCHE DISPATCH (agentcorekit) :
#   var measure_path: String = "res://addons/mandelkrafter/ai/core/measure.gd"
#   if not ResourceLoader.exists(measure_path):
#       measure_path = ""
#   "measure_moyenne": if measure_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-measurekit
# title: Mandelkraft - Measure v1.4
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
		Write-Host "[MEASUREKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[MEASUREKIT] ecrit : $RelPath"
}

$core = @'
class_name MeasureKit
extends RefCounted
var horloge: Callable = Callable()

# Measure : mesures simples. Moyenne, minimum et maximum d une
# liste d entiers (liste vide refusee, plafond d echantillons) ;
# duree entre deux instants avec horloge injectable.

const PLAFOND_ECHANTILLONS: int = 1000

var _horloge: Object

func _init(horloge: Object = null) -> void:
	if horloge != null and horloge.has_method("maintenant"):
		_horloge = horloge
	else:
		_horloge = HorlogeInterne.new()

func stats(valeurs: Array) -> Dictionary:
	if valeurs.size() == 0:
		return {"ok": false, "resultat": {}, "error": "liste vide"}
	if valeurs.size() > PLAFOND_ECHANTILLONS:
		return {"ok": false, "resultat": {}, "error": "plafond d echantillons : " + str(valeurs.size())}
	var somme: int = 0
	var mini: int = int(valeurs[0])
	var maxi: int = int(valeurs[0])
	for v in valeurs:
		var n: int = int(v)
		somme += n
		if n < mini:
			mini = n
		if n > maxi:
			maxi = n
	var moyenne: int = int(somme / valeurs.size())
	return {"ok": true, "resultat": {"moyenne": moyenne, "min": mini, "max": maxi, "total": valeurs.size()}, "error": ""}

func maintenant() -> int:
	return int(_horloge.maintenant())

func duree(debut: int, fin: int) -> Dictionary:
	if fin < debut:
		return {"ok": false, "resultat": {}, "error": "duree negative"}
	return {"ok": true, "resultat": {"duree": fin - debut}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["stats(valeurs: Array) -> Dictionary", "maintenant() -> int", "duree(debut: int, fin: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "measurekit", "version": "1.3", "classe": "MeasureKit", "fichiers": ["addons/mandelkrafter/ai/core/measure.gd", "tests/measure_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: MeasureKit = MeasureKit.new()
	var s: Dictionary = k.stats([10, 20, 30, 40]).get("resultat", {})
	resultats.append({"nom": "moyenne", "ok": int(s.get("moyenne", 0)) == 25})
	resultats.append({"nom": "min_max", "ok": int(s.get("min", 0)) == 10 and int(s.get("max", 0)) == 40})
	resultats.append({"nom": "liste_vide", "ok": not bool(k.stats([]).get("ok", true))})
	var s2: Dictionary = k.stats([-5, 5, 0]).get("resultat", {})
	resultats.append({"nom": "negatifs", "ok": int(s2.get("min", 9)) == -5 and int(s2.get("moyenne", 9)) == 0})
	var gros: Array = []
	var i: int = 0
	while i <= PLAFOND_ECHANTILLONS:
		gros.append(1)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(k.stats(gros).get("ok", true))})
	resultats.append({"nom": "duree", "ok": int(k.duree(10, 70).get("resultat", {}).get("duree", 0)) == 60})
	resultats.append({"nom": "duree_negative", "ok": not bool(k.duree(70, 10).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}

class HorlogeInterne:
	extends RefCounted

	var _t: int = 0

	func maintenant() -> int:
		return _t

	func avance(secondes: int) -> void:
		_t += secondes
'@

$test = @'

extends SceneTree

# Harnais headless pour Measure (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/measure.gd").new()

func _verifier_moyenne() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.stats([10, 20, 30, 40])
	return int(v.get("resultat", {}).get("moyenne", 0)) == 25

func _verifier_min_max() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.stats([10, 20, 30, 40])
	return int(v.get("resultat", {}).get("min", 0)) == 10 and int(v.get("resultat", {}).get("max", 0)) == 40

func _verifier_liste_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.stats([])
	return not bool(v.get("ok", true))

func _verifier_negatifs() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.stats([-5, 5, 0])
	return int(v.get("resultat", {}).get("min", 9)) == -5

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: Array = []
	var i: int = 0
	while i <= 1000:
		gros.append(1)
		i += 1
	var v: Dictionary = r.stats(gros)
	return not bool(v.get("ok", true))

func _verifier_duree() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.duree(10, 70)
	return int(v.get("resultat", {}).get("duree", 0)) == 60

func _verifier_duree_negative() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.duree(70, 10)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["moyenne", _verifier_moyenne],
		["min_max", _verifier_min_max],
		["liste_vide", _verifier_liste_vide],
		["negatifs", _verifier_negatifs],
		["plafond", _verifier_plafond],
		["duree", _verifier_duree],
		["duree_negative", _verifier_duree_negative],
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
	print("measure_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/measure.gd" $core
Write-FileUtf8 "tests/measure_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/measure.gd", "tests/measure_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[MEASUREKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[MEASUREKIT] termine."
