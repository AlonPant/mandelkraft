# ============================================================
# build_mandelkraft_covermapkit.ps1 - MONOLITHE COVERMAP v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : carte de couverture de tests : points de code declares,
#        marques couverts, pourcentage, liste des non couverts,
#        point inconnu refuse, plafond de points.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/cover_map.gd    (CoverMap, class_name CovermapKit)
#   - tests/cover_map_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : covermap_marque, covermap_rapport
# Commande : /covermap
# Cles i18n : covermap.titre, covermap.couvert, covermap.pourcent, covermap.manquants
# Ligne TOOL protocolkit/uidocs :
#   covermap_marque(point) -> marque un point de code comme couvert
#   covermap_rapport() -> pourcentage et points non couverts
# COMMANDS cmdkit : covermap_marque, covermap_rapport ; menu ui : CoverMap
# BRANCHE DISPATCH (agentcorekit) :
#   var covermap_path: String = "res://addons/mandelkrafter/ai/core/cover_map.gd"
#   if not ResourceLoader.exists(covermap_path):
#       covermap_path = ""
#   "covermap_marque": if covermap_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-covermapkit
# title: Mandelkraft - CoverMap v1.4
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
		Write-Host "[COVERMAPKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[COVERMAPKIT] ecrit : $RelPath"
}

$core = @'
class_name CovermapKit
extends RefCounted

# CoverMap : carte de couverture de tests. On declare des points
# de code, on marque ceux qui sont couverts, le rapport donne le
# pourcentage et la liste des non couverts. Un point inconnu est
# refuse. Plafond de points declares.

const PLAFOND_POINTS: int = 200

var _points: Dictionary = {}

func _init() -> void:
	pass

func declare(point: String) -> Dictionary:
	if point.length() < 1 or point.length() > 40:
		return {"ok": false, "resultat": {}, "error": "point invalide : " + point}
	if _points.size() >= PLAFOND_POINTS:
		return {"ok": false, "resultat": {}, "error": "plafond de points atteint"}
	if _points.has(point):
		return {"ok": false, "resultat": {}, "error": "point deja declare : " + point}
	_points[point] = false
	return {"ok": true, "resultat": {"point": point}, "error": ""}

func marque(point: String) -> Dictionary:
	if not _points.has(point):
		return {"ok": false, "resultat": {}, "error": "point inconnu : " + point}
	_points[point] = true
	return {"ok": true, "resultat": {"point": point, "couvert": true}, "error": ""}

func rapport() -> Dictionary:
	var couverts: int = 0
	var manquants: Array = []
	for point in _points.keys():
		if bool(_points[point]):
			couverts += 1
		else:
			manquants.append(str(point))
	var total: int = _points.size()
	var pourcent: int = 0
	if total > 0:
		pourcent = int(couverts * 100 / total)
	return {"ok": true, "resultat": {"total": total, "couverts": couverts, "pourcent": pourcent, "manquants": manquants}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["declare(point: String) -> Dictionary", "marque(point: String) -> Dictionary", "rapport() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "covermapkit", "version": "1.3", "classe": "CovermapKit", "fichiers": ["addons/mandelkrafter/ai/core/cover_map.gd", "tests/cover_map_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: CovermapKit = CovermapKit.new()
	resultats.append({"nom": "declare", "ok": bool(k.declare("lecture").get("ok", false))})
	resultats.append({"nom": "inconnu", "ok": not bool(k.marque("fantome").get("ok", true))})
	k.marque("lecture")
	resultats.append({"nom": "marque", "ok": bool(k.marque("lecture").get("ok", false))})
	resultats.append({"nom": "marque_double", "ok": not bool(k.declare("lecture").get("ok", true))})
	k.declare("ecriture")
	k.declare("purge")
	k.marque("ecriture")
	var r: Dictionary = k.rapport().get("resultat", {})
	resultats.append({"nom": "pourcent", "ok": int(r.get("pourcent", 0)) == 66 and int(r.get("total", 0)) == 3})
	resultats.append({"nom": "manquants", "ok": (r.get("manquants", []) as Array).has("purge")})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour CoverMap (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/cover_map.gd").new()

func _verifier_declare() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.declare("lecture")
	return bool(v.get("ok", false))

func _verifier_marque() -> bool:
	var r: Object = _fabriquer()
	r.declare("lecture")
	var v: Dictionary = r.marque("lecture")
	return bool(v.get("ok", false)) and bool(v.get("resultat", {}).get("couvert", false))

func _verifier_pourcent() -> bool:
	var r: Object = _fabriquer()
	r.declare("a")
	r.declare("b")
	r.marque("a")
	var v: Dictionary = r.rapport()
	return int(v.get("resultat", {}).get("pourcent", 0)) == 50

func _verifier_manquants() -> bool:
	var r: Object = _fabriquer()
	r.declare("a")
	r.declare("b")
	r.marque("a")
	var v: Dictionary = r.rapport()
	return (v.get("resultat", {}).get("manquants", []) as Array).has("b")

func _verifier_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.marque("fantome")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	var dernier: Dictionary = {}
	while i < 200:
		dernier = r.declare("p" + str(i))
		i += 1
	return not bool(r.declare("de_trop").get("ok", true)) and bool(dernier.get("ok", false))

func _verifier_marque_double() -> bool:
	var r: Object = _fabriquer()
	r.declare("a")
	var v: Dictionary = r.declare("a")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["declare", _verifier_declare],
		["marque", _verifier_marque],
		["pourcent", _verifier_pourcent],
		["manquants", _verifier_manquants],
		["inconnu", _verifier_inconnu],
		["plafond", _verifier_plafond],
		["marque_double", _verifier_marque_double],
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
	print("covermap_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/cover_map.gd" $core
Write-FileUtf8 "tests/cover_map_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/cover_map.gd", "tests/cover_map_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[COVERMAPKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[COVERMAPKIT] termine."
