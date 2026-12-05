# ============================================================
# build_mandelkraft_fontscalekit.ps1 - MONOLITHE FONTSCALE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : echelle de police : niveaux de 0.75 a 2.0 par pas de
#        0.25, arrondi au pas le plus proche, conversion en taille
#        pixels (base 16), historique plafonne des changements.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/font_scale.gd    (FontScale, class_name FontscaleKit)
#   - tests/font_scale_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : fontscale_regl, fontscale_pixels
# Commande : /fontscale
# Cles i18n : fontscale.titre, fontscale.niveau, fontscale.pixels, fontscale.plage
# Ligne TOOL protocolkit/uidocs :
#   fontscale_regl(niveau) -> regle l echelle (arrondie au pas)
#   fontscale_pixels() -> taille en pixels pour la base 16
# COMMANDS cmdkit : fontscale_regl, fontscale_pixels ; menu ui : FontScale
# BRANCHE DISPATCH (agentcorekit) :
#   var fontscale_path: String = "res://addons/mandelkrafter/ai/core/font_scale.gd"
#   if not ResourceLoader.exists(fontscale_path):
#       fontscale_path = ""
#   "fontscale_regl": if fontscale_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-fontscalekit
# title: Mandelkraft - FontScale v1.4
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
		Write-Host "[FONTSCALEKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[FONTSCALEKIT] ecrit : $RelPath"
}

$core = @'
class_name FontscaleKit
extends RefCounted

# FontScale : echelle de police. Niveaux de 0.75 a 2.0 par pas
# de 0.25, valeur demandee arrondie au pas le plus proche,
# conversion en pixels (base 16), historique plafonne des
# changements.

const NIVEAU_MIN: float = 0.75
const NIVEAU_MAX: float = 2.0
const PAS: float = 0.25
const BASE_PIXELS: int = 16
const PLAFOND_HISTORIQUE: int = 50

var _niveau: float = 1.0
var _historique: Array = []

func _init() -> void:
	pass

func _arrondit(valeur: float) -> float:
	var pas: int = int(round(valeur / PAS))
	var niveau: float = float(pas) * PAS
	if niveau < NIVEAU_MIN:
		niveau = NIVEAU_MIN
	if niveau > NIVEAU_MAX:
		niveau = NIVEAU_MAX
	return niveau

func regle(valeur: float) -> Dictionary:
	if valeur < 0.0 or valeur > 3.0:
		return {"ok": false, "resultat": {}, "error": "valeur aberrante : " + str(valeur)}
	var niveau: float = _arrondit(valeur)
	if niveau != _niveau:
		_historique.append({"de": _niveau, "vers": niveau})
		while _historique.size() > PLAFOND_HISTORIQUE:
			_historique.pop_front()
	_niveau = niveau
	return {"ok": true, "resultat": {"niveau": _niveau}, "error": ""}

func pixels() -> Dictionary:
	return {"ok": true, "resultat": {"pixels": int(round(_niveau * float(BASE_PIXELS))), "niveau": _niveau}, "error": ""}

func historique() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _historique.size(), "lignes": _historique}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["regle(valeur: float) -> Dictionary", "pixels() -> Dictionary", "historique() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "fontscalekit", "version": "1.3", "classe": "FontscaleKit", "fichiers": ["addons/mandelkrafter/ai/core/font_scale.gd", "tests/font_scale_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: FontscaleKit = FontscaleKit.new()
	resultats.append({"nom": "niveau_defaut", "ok": int(k.pixels().get("resultat", {}).get("pixels", 0)) == 16})
	var v1: Dictionary = k.regle(1.1)
	resultats.append({"nom": "arrondi_pas", "ok": int(v1.get("resultat", {}).get("niveau", 0) * 100) == 100})
	var v2: Dictionary = k.regle(9.0)
	resultats.append({"nom": "plage_refusee", "ok": not bool(v2.get("ok", true))})
	k.regle(1.5)
	resultats.append({"nom": "pixels", "ok": int(k.pixels().get("resultat", {}).get("pixels", 0)) == 24})
	k.regle(2.0)
	k.regle(0.75)
	resultats.append({"nom": "historique", "ok": int(k.historique().get("resultat", {}).get("entrees", 0)) == 3})
	var p: FontscaleKit = FontscaleKit.new()
	for i in range(60):
		p.regle(1.0 + float(i % 5) * 0.25)
	resultats.append({"nom": "serie_changements", "ok": int(p.historique().get("resultat", {}).get("entrees", 0)) == 50})
	var r: FontscaleKit = FontscaleKit.new()
	r.regle(2.0)
	r.regle(1.0)
	resultats.append({"nom": "retour_defaut", "ok": int(r.pixels().get("resultat", {}).get("pixels", 0)) == 16})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour FontScale (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/font_scale.gd").new()

func _verifier_niveau_defaut() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.pixels()
	return int(v.get("resultat", {}).get("pixels", 0)) == 16

func _verifier_arrondi_pas() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.regle(1.1)
	return int(v.get("resultat", {}).get("niveau", 0) * 100) == 100

func _verifier_plage_refusee() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.regle(9.0)
	return not bool(v.get("ok", true))

func _verifier_pixels() -> bool:
	var r: Object = _fabriquer()
	r.regle(1.5)
	var v: Dictionary = r.pixels()
	return int(v.get("resultat", {}).get("pixels", 0)) == 24

func _verifier_historique() -> bool:
	var r: Object = _fabriquer()
	r.regle(1.5)
	r.regle(2.0)
	var v: Dictionary = r.historique()
	return int(v.get("resultat", {}).get("entrees", 0)) == 2

func _verifier_serie_changements() -> bool:
	var r: Object = _fabriquer()
	for i in range(60):
		r.regle(1.0 + float(i % 5) * 0.25)
	var v: Dictionary = r.historique()
	return int(v.get("resultat", {}).get("entrees", 0)) == 50

func _verifier_retour_defaut() -> bool:
	var r: Object = _fabriquer()
	r.regle(2.0)
	r.regle(1.0)
	var v: Dictionary = r.pixels()
	return int(v.get("resultat", {}).get("pixels", 0)) == 16

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["niveau_defaut", _verifier_niveau_defaut],
		["arrondi_pas", _verifier_arrondi_pas],
		["plage_refusee", _verifier_plage_refusee],
		["pixels", _verifier_pixels],
		["historique", _verifier_historique],
		["serie_changements", _verifier_serie_changements],
		["retour_defaut", _verifier_retour_defaut],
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
	print("fontscale_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/font_scale.gd" $core
Write-FileUtf8 "tests/font_scale_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/font_scale.gd", "tests/font_scale_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[FONTSCALEKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[FONTSCALEKIT] termine."
