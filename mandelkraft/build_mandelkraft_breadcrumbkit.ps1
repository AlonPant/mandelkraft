# ============================================================
# build_mandelkraft_breadcrumbkit.ps1 - MONOLITHE BREADCRUMB v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : fil d ariane : pile de segments (navigation), ajout,
#        retrait du dernier, retour direct a un niveau, rendu
#        texte avec separateur, troncature au plafond de segments.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/breadcrumb.gd    (Breadcrumb, class_name BreadcrumbKit)
#   - tests/breadcrumb_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : breadcrumb_va, breadcrumb_rendu
# Commande : /breadcrumb
# Cles i18n : breadcrumb.titre, breadcrumb.segment, breadcrumb.rendu, breadcrumb.racine
# Ligne TOOL protocolkit/uidocs :
#   breadcrumb_va(segment) -> descend d un niveau dans le fil
#   breadcrumb_rendu() -> rendu texte du fil d ariane
# COMMANDS cmdkit : breadcrumb_va, breadcrumb_rendu ; menu ui : Breadcrumb
# BRANCHE DISPATCH (agentcorekit) :
#   var breadcrumb_path: String = "res://addons/mandelkrafter/ai/core/breadcrumb.gd"
#   if not ResourceLoader.exists(breadcrumb_path):
#       breadcrumb_path = ""
#   "breadcrumb_va": if breadcrumb_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-breadcrumbkit
# title: Mandelkraft - Breadcrumb v1.4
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
		Write-Host "[BREADCRUMBKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[BREADCRUMBKIT] ecrit : $RelPath"
}

$core = @'
class_name BreadcrumbKit
extends RefCounted

# Breadcrumb : fil d ariane. Pile de segments, ajout, retrait du
# dernier, retour direct a un niveau (tronque la pile), rendu
# texte avec separateur, troncature au plafond de segments.

const PLAFOND: int = 8
const SEPARATEUR: String = " > "

var _segments: Array = []

func _init(racine: String = "racine") -> void:
	_segments.append(racine)

func _est_segment_valide(segment: String) -> bool:
	if segment.length() < 1 or segment.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_ -]+$")
	return regex.search(segment) != null

func va(segment: String) -> Dictionary:
	if not _est_segment_valide(segment):
		return {"ok": false, "resultat": {}, "error": "segment invalide : " + segment}
	if _segments.size() >= PLAFOND:
		return {"ok": false, "resultat": {}, "error": "plafond de segments atteint"}
	_segments.append(segment)
	return {"ok": true, "resultat": {"profondeur": _segments.size() - 1, "segment": segment}, "error": ""}

func retour_dernier() -> Dictionary:
	if _segments.size() <= 1:
		return {"ok": false, "resultat": {}, "error": "deja a la racine"}
	_segments.pop_back()
	return {"ok": true, "resultat": {"profondeur": _segments.size() - 1}, "error": ""}

func retour_niveau(profondeur: int) -> Dictionary:
	if profondeur < 0 or profondeur >= _segments.size():
		return {"ok": false, "resultat": {}, "error": "profondeur invalide : " + str(profondeur)}
	while _segments.size() > profondeur + 1:
		_segments.pop_back()
	return {"ok": true, "resultat": {"profondeur": _segments.size() - 1, "segment": str(_segments[_segments.size() - 1])}, "error": ""}

func rendu() -> Dictionary:
	return {"ok": true, "resultat": {"texte": SEPARATEUR.join(_segments), "profondeur": _segments.size() - 1}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["va(segment: String) -> Dictionary", "retour_dernier() -> Dictionary", "retour_niveau(profondeur: int) -> Dictionary", "rendu() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "breadcrumbkit", "version": "1.3", "classe": "BreadcrumbKit", "fichiers": ["addons/mandelkrafter/ai/core/breadcrumb.gd", "tests/breadcrumb_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: BreadcrumbKit = BreadcrumbKit.new("projet")
	var v1: Dictionary = k.va("dossier")
	resultats.append({"nom": "segment_ok", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("profondeur", 0)) == 1})
	k.va("fichier")
	var v2: Dictionary = k.retour_dernier()
	resultats.append({"nom": "retour_dernier", "ok": bool(v2.get("ok", false)) and int(v2.get("resultat", {}).get("profondeur", 9)) == 1})
	k.va("fichier")
	k.va("details")
	var v3: Dictionary = k.retour_niveau(1)
	resultats.append({"nom": "retour_niveau", "ok": str(v3.get("resultat", {}).get("segment", "")) == "dossier"})
	var v4: Dictionary = k.rendu()
	resultats.append({"nom": "rendu", "ok": (v4.get("resultat", {}).get("texte", "") as String) == "projet > dossier"})
	var p: BreadcrumbKit = BreadcrumbKit.new("r")
	var plein: bool = false
	for i in range(9):
		var v: Dictionary = p.va("n" + str(i))
		if i == 8 and not bool(v.get("ok", true)):
			plein = true
	resultats.append({"nom": "troncature", "ok": plein})
	resultats.append({"nom": "segment_vide", "ok": not bool(k.va("").get("ok", true))})
	var v5: Dictionary = k.retour_niveau(0)
	resultats.append({"nom": "racine", "ok": str(v5.get("resultat", {}).get("segment", "")) == "projet" and int(k.rendu().get("resultat", {}).get("profondeur", 9)) == 0})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour Breadcrumb (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/breadcrumb.gd").new("projet")

func _verifier_segment_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.va("dossier")
	return bool(v.get("ok", false))

func _verifier_retour_dernier() -> bool:
	var r: Object = _fabriquer()
	r.va("dossier")
	var v: Dictionary = r.retour_dernier()
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("profondeur", 9)) == 0

func _verifier_retour_niveau() -> bool:
	var r: Object = _fabriquer()
	r.va("dossier")
	r.va("fichier")
	var v: Dictionary = r.retour_niveau(1)
	return str(v.get("resultat", {}).get("segment", "")) == "dossier"

func _verifier_rendu() -> bool:
	var r: Object = _fabriquer()
	r.va("dossier")
	var v: Dictionary = r.rendu()
	return (v.get("resultat", {}).get("texte", "") as String) == "projet > dossier"

func _verifier_troncature() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/breadcrumb.gd").new("r")
	var dernier: Dictionary = {}
	for i in range(9):
		dernier = r.va("n" + str(i))
	return not bool(dernier.get("ok", true))

func _verifier_segment_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.va("")
	return not bool(v.get("ok", true))

func _verifier_racine() -> bool:
	var r: Object = _fabriquer()
	r.va("dossier")
	var v: Dictionary = r.retour_niveau(0)
	return str(v.get("resultat", {}).get("segment", "")) == "projet"

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["segment_ok", _verifier_segment_ok],
		["retour_dernier", _verifier_retour_dernier],
		["retour_niveau", _verifier_retour_niveau],
		["rendu", _verifier_rendu],
		["troncature", _verifier_troncature],
		["segment_vide", _verifier_segment_vide],
		["racine", _verifier_racine],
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
	print("breadcrumb_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/breadcrumb.gd" $core
Write-FileUtf8 "tests/breadcrumb_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/breadcrumb.gd", "tests/breadcrumb_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[BREADCRUMBKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[BREADCRUMBKIT] termine."
