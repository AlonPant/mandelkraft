# ============================================================
# build_mandelkraft_stallwatchkit.ps1 - MONOLITHE STALLWATCH v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : detecteur de blocage : surveille une progression (valeur
#        avancee manuellement), si la valeur ne bouge pas pendant
#        N secondes (horloge injectable) le statut passe a
#        bloque, reprise quand la progression repart, plafond.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/stall_watch.gd    (StallWatch, class_name StallwatchKit)
#   - tests/stall_watch_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : stallwatch_avance, stallwatch_statut
# Commande : /stallwatch
# Cles i18n : stallwatch.titre, stallwatch.progression, stallwatch.bloque, stallwatch.reprise
# Ligne TOOL protocolkit/uidocs :
#   stallwatch_avance(pas) -> declare une progression
#   stallwatch_statut() -> statut courant (actif, bloque)
# COMMANDS cmdkit : stallwatch_avance, stallwatch_statut ; menu ui : StallWatch
# BRANCHE DISPATCH (agentcorekit) :
#   var stallwatch_path: String = "res://addons/mandelkrafter/ai/core/stall_watch.gd"
#   if not ResourceLoader.exists(stallwatch_path):
#       stallwatch_path = ""
#   "stallwatch_avance": if stallwatch_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-stallwatchkit
# title: Mandelkraft - StallWatch v1.4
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
		Write-Host "[STALLWATCHKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[STALLWATCHKIT] ecrit : $RelPath"
}

$core = @'
class_name StallwatchKit
extends RefCounted
var horloge: Callable = Callable()

# StallWatch : detecteur de blocage. Une valeur de progression
# avancee a la main ; l horloge injectable donne le temps. Si la
# valeur n a pas bouge depuis SEUIL secondes, le statut passe a
# bloque. Une nouvelle progression remet le compteur et compte
# une reprise. Nombre de blocages cumules.

const SEUIL: int = 60

var _horloge: Object
var _valeur: int = 0
var _dernier_mouvement: int = 0
var _bloque: bool = false
var _blocages: int = 0

func _init(horloge: Object = null) -> void:
	if horloge != null and horloge.has_method("maintenant"):
		_horloge = horloge
	else:
		_horloge = HorlogeInterne.new()
	_dernier_mouvement = int(_horloge.maintenant())

func avance(pas: int) -> Dictionary:
	if pas < 1 or pas > 1000:
		return {"ok": false, "resultat": {}, "error": "pas invalide : " + str(pas)}
	_valeur += pas
	_dernier_mouvement = int(_horloge.maintenant())
	if _bloque:
		_bloque = false
	return {"ok": true, "resultat": {"valeur": _valeur}, "error": ""}

func statut() -> Dictionary:
	var t: int = int(_horloge.maintenant())
	if not _bloque and t - _dernier_mouvement > SEUIL:
		_bloque = true
		_blocages += 1
	return {"ok": true, "resultat": {"bloque": _bloque, "blocages": _blocages, "valeur": _valeur}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["avance(pas: int) -> Dictionary", "statut() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "stallwatchkit", "version": "1.3", "classe": "StallwatchKit", "fichiers": ["addons/mandelkrafter/ai/core/stall_watch.gd", "tests/stall_watch_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var h: HorlogeInterne = HorlogeInterne.new()
	var k: StallwatchKit = StallwatchKit.new(h)
	k.avance(10)
	resultats.append({"nom": "actif", "ok": not bool(k.statut().get("resultat", {}).get("bloque", true))})
	h.avance(100)
	resultats.append({"nom": "seuil_bloque", "ok": bool(k.statut().get("resultat", {}).get("bloque", false))})
	k.avance(5)
	resultats.append({"nom": "reprise", "ok": not bool(k.statut().get("resultat", {}).get("bloque", true))})
	resultats.append({"nom": "progression", "ok": int(k.statut().get("resultat", {}).get("valeur", 0)) == 15})
	resultats.append({"nom": "blocages_comptes", "ok": int(k.statut().get("resultat", {}).get("blocages", 9)) == 1})
	resultats.append({"nom": "pas_invalide", "ok": not bool(k.avance(0).get("ok", true))})
	var k2: StallwatchKit = StallwatchKit.new()
	k2.avance(1)
	resultats.append({"nom": "horloge_injectee", "ok": not bool(k2.statut().get("resultat", {}).get("bloque", true))})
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

# Harnais headless pour StallWatch (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/stall_watch.gd").new()

func _verifier_actif() -> bool:
	var r: Object = _fabriquer()
	r.avance(10)
	var v: Dictionary = r.statut()
	return not bool(v.get("resultat", {}).get("bloque", true))

func _verifier_seuil_bloque() -> bool:
	var r: Object = _fabriquer()
	r.avance(10)
	var h: Object = r._horloge
	h.avance(100)
	var v: Dictionary = r.statut()
	return bool(v.get("resultat", {}).get("bloque", false))

func _verifier_reprise() -> bool:
	var r: Object = _fabriquer()
	r.avance(10)
	var h: Object = r._horloge
	h.avance(100)
	r.statut()
	r.avance(5)
	var v: Dictionary = r.statut()
	return not bool(v.get("resultat", {}).get("bloque", true))

func _verifier_progression() -> bool:
	var r: Object = _fabriquer()
	r.avance(10)
	r.avance(5)
	var v: Dictionary = r.statut()
	return int(v.get("resultat", {}).get("valeur", 0)) == 15

func _verifier_pas_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.avance(0)
	return not bool(v.get("ok", true))

func _verifier_horloge_injectee() -> bool:
	var r: Object = _fabriquer()
	r.avance(1)
	var v: Dictionary = r.statut()
	return bool(v.get("ok", false)) and not bool(v.get("resultat", {}).get("bloque", true))

func _verifier_blocages_comptes() -> bool:
	var r: Object = _fabriquer()
	r.avance(10)
	var h: Object = r._horloge
	h.avance(100)
	r.statut()
	r.avance(5)
	h.avance(100)
	var v: Dictionary = r.statut()
	return int(v.get("resultat", {}).get("blocages", 0)) == 2

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["actif", _verifier_actif],
		["seuil_bloque", _verifier_seuil_bloque],
		["reprise", _verifier_reprise],
		["progression", _verifier_progression],
		["horloge_injectee", _verifier_horloge_injectee],
		["pas_invalide", _verifier_pas_invalide],
		["blocages_comptes", _verifier_blocages_comptes],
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
	print("stallwatch_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/stall_watch.gd" $core
Write-FileUtf8 "tests/stall_watch_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/stall_watch.gd", "tests/stall_watch_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[STALLWATCHKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[STALLWATCHKIT] termine."
