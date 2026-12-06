# ============================================================
# build_mandelkraft_heartbeatkit.ps1 - MONOLITHE HEARTBEAT v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : battement de coeur d une tache de fond : enregistre le
#        moment du dernier signe de vie (horloge injectable),
#        test vivant si l ecart avec maintenant est sous le
#        seuil, historique plafonne des battements.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/heartbeat.gd    (Heartbeat, class_name HeartbeatKit)
#   - tests/heartbeat_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : heartbeat_bat, heartbeat_vivant
# Commande : /heartbeat
# Cles i18n : heartbeat.titre, heartbeat.battement, heartbeat.vivant, heartbeat.mort
# Ligne TOOL protocolkit/uidocs :
#   heartbeat_bat() -> enregistre un signe de vie
#   heartbeat_vivant() -> teste si la tache est vivante
# COMMANDS cmdkit : heartbeat_bat, heartbeat_vivant ; menu ui : Heartbeat
# BRANCHE DISPATCH (agentcorekit) :
#   var heartbeat_path: String = "res://addons/mandelkrafter/ai/core/heartbeat.gd"
#   if not ResourceLoader.exists(heartbeat_path):
#       heartbeat_path = ""
#   "heartbeat_bat": if heartbeat_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-heartbeatkit
# title: Mandelkraft - Heartbeat v1.4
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
		Write-Host "[HEARTBEATKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[HEARTBEATKIT] ecrit : $RelPath"
}

$core = @'
class_name HeartbeatKit
extends RefCounted
var horloge: Callable = Callable()

# Heartbeat : signes de vie d une tache de fond. Le moment du
# dernier battement est enregistre via une horloge injectable
# (objet avec la methole maintenant() -> int). Vivant si
# maintenant - dernier_battement <= SEUIL. Historique plafonne.

const SEUIL: int = 30
const PLAFOND_HISTORIQUE: int = 50

var _horloge: Object
var _dernier_bat: int = 0
var _historique: Array = []

func _init(horloge: Object = null) -> void:
	if horloge != null and horloge.has_method("maintenant"):
		_horloge = horloge
	else:
		_horloge = HorlogeInterne.new()

func bat() -> Dictionary:
	var t: int = int(_horloge.maintenant())
	_dernier_bat = t
	_historique.append(t)
	while _historique.size() > PLAFOND_HISTORIQUE:
		_historique.pop_front()
	return {"ok": true, "resultat": {"moment": t}, "error": ""}

func vivant() -> Dictionary:
	var t: int = int(_horloge.maintenant())
	var ecart: int = t - _dernier_bat
	var vivant: bool = ecart <= SEUIL
	return {"ok": true, "resultat": {"vivant": vivant, "ecart": ecart}, "error": ""}

func historique() -> Dictionary:
	return {"ok": true, "resultat": {"battements": _historique.size(), "moments": _historique}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["bat() -> Dictionary", "vivant() -> Dictionary", "historique() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "heartbeatkit", "version": "1.3", "classe": "HeartbeatKit", "fichiers": ["addons/mandelkrafter/ai/core/heartbeat.gd", "tests/heartbeat_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var h: HorlogeInterne = HorlogeInterne.new()
	var k: HeartbeatKit = HeartbeatKit.new(h)
	k.bat()
	resultats.append({"nom": "premier_bat", "ok": int(k.historique().get("resultat", {}).get("battements", 0)) == 1})
	resultats.append({"nom": "vivant", "ok": bool(k.vivant().get("resultat", {}).get("vivant", false))})
	h.avance(100)
	resultats.append({"nom": "mort", "ok": not bool(k.vivant().get("resultat", {}).get("vivant", true))})
	h.avance(-90)
	k.bat()
	h.avance(30)
	resultats.append({"nom": "seuil", "ok": bool(k.vivant().get("resultat", {}).get("vivant", false)) and int(k.vivant().get("resultat", {}).get("ecart", 0)) == 30})
	h.avance(1)
	resultats.append({"nom": "ecart", "ok": not bool(k.vivant().get("resultat", {}).get("vivant", true)) and int(k.vivant().get("resultat", {}).get("ecart", 0)) == 31})
	var k2: HeartbeatKit = HeartbeatKit.new()
	k2.bat()
	resultats.append({"nom": "horloge_injectee", "ok": int(k2.historique().get("resultat", {}).get("battements", 0)) == 1})
	var i: int = 0
	while i < 60:
		k.bat()
		i += 1
	resultats.append({"nom": "historique", "ok": int(k.historique().get("resultat", {}).get("battements", 0)) == 50})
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

# Harnais headless pour Heartbeat (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/heartbeat.gd").new()

func _verifier_premier_bat() -> bool:
	var r: Object = _fabriquer()
	r.bat()
	var v: Dictionary = r.historique()
	return int(v.get("resultat", {}).get("battements", 0)) == 1

func _verifier_vivant() -> bool:
	var r: Object = _fabriquer()
	r.bat()
	var v: Dictionary = r.vivant()
	return bool(v.get("resultat", {}).get("vivant", false))

func _verifier_mort() -> bool:
	var r: Object = _fabriquer()
	r.bat()
	var h: Object = r._horloge
	h.avance(100)
	var v: Dictionary = r.vivant()
	return not bool(v.get("resultat", {}).get("vivant", true))

func _verifier_seuil() -> bool:
	var r: Object = _fabriquer()
	r.bat()
	var h: Object = r._horloge
	h.avance(30)
	var v: Dictionary = r.vivant()
	return bool(v.get("resultat", {}).get("vivant", false)) and int(v.get("resultat", {}).get("ecart", 0)) == 30

func _verifier_historique() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 60:
		r.bat()
		i += 1
	var v: Dictionary = r.historique()
	return int(v.get("resultat", {}).get("battements", 0)) == 50

func _verifier_horloge_injectee() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.vivant()
	return bool(v.get("ok", false))

func _verifier_ecart() -> bool:
	var r: Object = _fabriquer()
	r.bat()
	var h: Object = r._horloge
	h.avance(10)
	var v: Dictionary = r.vivant()
	return int(v.get("resultat", {}).get("ecart", 0)) == 10

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["premier_bat", _verifier_premier_bat],
		["vivant", _verifier_vivant],
		["mort", _verifier_mort],
		["seuil", _verifier_seuil],
		["historique", _verifier_historique],
		["horloge_injectee", _verifier_horloge_injectee],
		["ecart", _verifier_ecart],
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
	print("heartbeat_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/heartbeat.gd" $core
Write-FileUtf8 "tests/heartbeat_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/heartbeat.gd", "tests/heartbeat_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[HEARTBEATKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[HEARTBEATKIT] termine."
