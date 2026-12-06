# ============================================================
# build_mandelkraft_archivelitekit.ps1 - MONOLITHE ARCHIVELITE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : archive legere en memoire : entrees nommees horodatees
#        (horloge injectable), lecture par nom, purge des
#        entrees plus vieilles qu un age, taille plafonnee,
#        entree inconnue refusee.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/archive_lite.gd    (ArchiveLite, class_name ArchiveliteKit)
#   - tests/archive_lite_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : archivelite_range, archivelite_lit
# Commande : /archivelite
# Cles i18n : archivelite.titre, archivelite.archive, archivelite.purge, archivelite.age
# Ligne TOOL protocolkit/uidocs :
#   archivelite_range(nom, contenu) -> range une entree horodatee
#   archivelite_purge(age_max) -> supprime les entrees plus vieilles
# COMMANDS cmdkit : archivelite_range, archivelite_lit ; menu ui : ArchiveLite
# BRANCHE DISPATCH (agentcorekit) :
#   var archivelite_path: String = "res://addons/mandelkrafter/ai/core/archive_lite.gd"
#   if not ResourceLoader.exists(archivelite_path):
#       archivelite_path = ""
#   "archivelite_range": if archivelite_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-archivelitekit
# title: Mandelkraft - ArchiveLite v1.4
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
		Write-Host "[ARCHIVELITEKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[ARCHIVELITEKIT] ecrit : $RelPath"
}

$core = @'
class_name ArchiveliteKit
extends RefCounted
var horloge: Callable = Callable()

# ArchiveLite : archive legere en memoire. Entrees nommees
# horodatees via une horloge injectable ; purge des entrees
# plus vieilles qu un age donne ; plafond d entrees et de
# taille ; entree inconnue refusee.

const PLAFOND_ENTREES: int = 30
const PLAFOND_TAILLE: int = 500

var _horloge: Object
var _entrees: Dictionary = {}

func _init(horloge: Object = null) -> void:
	if horloge != null and horloge.has_method("maintenant"):
		_horloge = horloge
	else:
		_horloge = HorlogeInterne.new()

func range(nom: String, contenu: String) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if contenu.length() < 1 or contenu.length() > PLAFOND_TAILLE:
		return {"ok": false, "resultat": {}, "error": "contenu invalide"}
	if not _entrees.has(nom) and _entrees.size() >= PLAFOND_ENTREES:
		return {"ok": false, "resultat": {}, "error": "plafond d entrees atteint"}
	_entrees[nom] = {"contenu": contenu, "moment": int(_horloge.maintenant())}
	return {"ok": true, "resultat": {"nom": nom, "moment": int(_horloge.maintenant())}, "error": ""}

func lit(nom: String) -> Dictionary:
	if not _entrees.has(nom):
		return {"ok": false, "resultat": {}, "error": "entree inconnue : " + nom}
	var e: Dictionary = _entrees[nom] as Dictionary
	return {"ok": true, "resultat": {"nom": nom, "contenu": str(e.get("contenu", "")), "moment": int(e.get("moment", 0))}, "error": ""}

func purge(age_max: int) -> Dictionary:
	if age_max < 1:
		return {"ok": false, "resultat": {}, "error": "age invalide : " + str(age_max)}
	var maintenant: int = int(_horloge.maintenant())
	var supprimes: int = 0
	var a_supprimer: Array = []
	for nom in _entrees.keys():
		var e: Dictionary = _entrees[nom] as Dictionary
		if maintenant - int(e.get("moment", 0)) > age_max:
			a_supprimer.append(str(nom))
	for nom in a_supprimer:
		_entrees.erase(nom)
		supprimes += 1
	return {"ok": true, "resultat": {"supprimes": supprimes, "total": _entrees.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["range(nom: String, contenu: String) -> Dictionary", "lit(nom: String) -> Dictionary", "purge(age_max: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "archivelitekit", "version": "1.3", "classe": "ArchiveliteKit", "fichiers": ["addons/mandelkrafter/ai/core/archive_lite.gd", "tests/archive_lite_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var h: HorlogeInterne = HorlogeInterne.new()
	var k: ArchiveliteKit = ArchiveliteKit.new(h)
	k.range("rapport_j1", "contenu 1")
	resultats.append({"nom": "range", "ok": bool(k.lit("rapport_j1").get("ok", false))})
	resultats.append({"nom": "lit", "ok": str(k.lit("rapport_j1").get("resultat", {}).get("contenu", "")) == "contenu 1"})
	h.avance(100)
	k.range("rapport_j2", "contenu 2")
	var p1: Dictionary = k.purge(50)
	resultats.append({"nom": "purge_age", "ok": int(p1.get("resultat", {}).get("supprimes", 0)) == 1 and not bool(k.lit("rapport_j1").get("ok", true))})
	resultats.append({"nom": "purge_recent", "ok": bool(k.lit("rapport_j2").get("ok", true))})
	resultats.append({"nom": "inconnu", "ok": not bool(k.lit("fantome").get("ok", true))})
	var longue: String = ""
	var i: int = 0
	while i <= PLAFOND_TAILLE:
		longue += "x"
		i += 1
	resultats.append({"nom": "taille", "ok": not bool(k.range("longue", longue).get("ok", true))})
	var gros: ArchiveliteKit = ArchiveliteKit.new()
	var j: int = 0
	while j < 30:
		gros.range("e" + str(j), "x")
		j += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.range("de_trop", "x").get("ok", true))})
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

# Harnais headless pour ArchiveLite (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/archive_lite.gd").new()

func _verifier_range() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.range("rapport", "contenu")
	return bool(v.get("ok", false))

func _verifier_lit() -> bool:
	var r: Object = _fabriquer()
	r.range("rapport", "contenu")
	var v: Dictionary = r.lit("rapport")
	return str(v.get("resultat", {}).get("contenu", "")) == "contenu"

func _verifier_purge_age() -> bool:
	var r: Object = _fabriquer()
	r.range("vieux", "a")
	var h: Object = r._horloge
	h.avance(100)
	var v: Dictionary = r.purge(50)
	return int(v.get("resultat", {}).get("supprimes", 0)) == 1

func _verifier_purge_recent() -> bool:
	var r: Object = _fabriquer()
	r.range("vieux", "a")
	var h: Object = r._horloge
	h.avance(100)
	r.range("recent", "b")
	r.purge(50)
	var v: Dictionary = r.lit("recent")
	return bool(v.get("ok", false))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 30:
		r.range("e" + str(i), "x")
		i += 1
	var v: Dictionary = r.range("de_trop", "x")
	return not bool(v.get("ok", true))

func _verifier_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("fantome")
	return not bool(v.get("ok", true))

func _verifier_taille() -> bool:
	var r: Object = _fabriquer()
	var longue: String = ""
	var i: int = 0
	while i <= 500:
		longue += "x"
		i += 1
	var v: Dictionary = r.range("longue", longue)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["range", _verifier_range],
		["lit", _verifier_lit],
		["purge_age", _verifier_purge_age],
		["purge_recent", _verifier_purge_recent],
		["plafond", _verifier_plafond],
		["inconnu", _verifier_inconnu],
		["taille", _verifier_taille],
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
	print("archivelite_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/archive_lite.gd" $core
Write-FileUtf8 "tests/archive_lite_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/archive_lite.gd", "tests/archive_lite_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[ARCHIVELITEKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[ARCHIVELITEKIT] termine."
