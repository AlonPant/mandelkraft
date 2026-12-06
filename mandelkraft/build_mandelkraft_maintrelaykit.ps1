# ============================================================
# build_mandelkraft_maintrelaykit.ps1 - MONOLITHE MAINTRELAY v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : relais de maintenance : messages a transmettre entre
#        sessions de travail, file FIFO horodatee (horloge
#        injectable), prise du message le plus ancien, purge des
#        messages trop vieux, plafond de messages.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/maint_relay.gd    (MaintRelay, class_name MaintrelayKit)
#   - tests/maint_relay_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : maintrelay_depose, maintrelay_prend
# Commande : /maintrelay
# Cles i18n : maintrelay.titre, maintrelay.message, maintrelay.depose, maintrelay.prend
# Ligne TOOL protocolkit/uidocs :
#   maintrelay_depose(auteur, texte) -> depose un message de relais
#   maintrelay_prend() -> prend le message le plus ancien
# COMMANDS cmdkit : maintrelay_depose, maintrelay_prend ; menu ui : MaintRelay
# BRANCHE DISPATCH (agentcorekit) :
#   var maintrelay_path: String = "res://addons/mandelkrafter/ai/core/maint_relay.gd"
#   if not ResourceLoader.exists(maintrelay_path):
#       maintrelay_path = ""
#   "maintrelay_depose": if maintrelay_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-maintrelaykit
# title: Mandelkraft - MaintRelay v1.4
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
		Write-Host "[MAINTRELAYKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[MAINTRELAYKIT] ecrit : $RelPath"
}

$core = @'
class_name MaintrelayKit
extends RefCounted
var horloge: Callable = Callable()

# MaintRelay : relais de maintenance entre sessions. Messages
# (auteur, texte) horodates via une horloge injectable ; prise
# FIFO du message le plus ancien ; purge des messages plus
# vieux qu un age ; plafond de messages.

const PLAFOND_MESSAGES: int = 30

var _horloge: Object
var _file: Array = []

func _init(horloge: Object = null) -> void:
	if horloge != null and horloge.has_method("maintenant"):
		_horloge = horloge
	else:
		_horloge = HorlogeInterne.new()

func depose(auteur: String, texte: String) -> Dictionary:
	if auteur.length() < 1 or auteur.length() > 20:
		return {"ok": false, "resultat": {}, "error": "auteur invalide : " + auteur}
	if texte.length() < 1 or texte.length() > 300:
		return {"ok": false, "resultat": {}, "error": "texte invalide"}
	if _file.size() >= PLAFOND_MESSAGES:
		return {"ok": false, "resultat": {}, "error": "plafond de messages atteint"}
	_file.append({"auteur": auteur, "texte": texte, "moment": int(_horloge.maintenant())})
	return {"ok": true, "resultat": {"auteur": auteur, "taille": _file.size()}, "error": ""}

func prend() -> Dictionary:
	if _file.size() == 0:
		return {"ok": false, "resultat": {}, "error": "file vide"}
	var m: Dictionary = _file[0] as Dictionary
	_file.pop_front()
	return {"ok": true, "resultat": {"auteur": str(m.get("auteur", "")), "texte": str(m.get("texte", "")), "moment": int(m.get("moment", 0))}, "error": ""}

func purge(age_max: int) -> Dictionary:
	if age_max < 1:
		return {"ok": false, "resultat": {}, "error": "age invalide : " + str(age_max)}
	var maintenant: int = int(_horloge.maintenant())
	var gardes: Array = []
	var supprimes: int = 0
	for m in _file:
		if maintenant - int((m as Dictionary).get("moment", 0)) > age_max:
			supprimes += 1
		else:
			gardes.append(m)
	_file = gardes
	return {"ok": true, "resultat": {"supprimes": supprimes, "total": _file.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["depose(auteur: String, texte: String) -> Dictionary", "prend() -> Dictionary", "purge(age_max: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "maintrelaykit", "version": "1.3", "classe": "MaintrelayKit", "fichiers": ["addons/mandelkrafter/ai/core/maint_relay.gd", "tests/maint_relay_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var h: HorlogeInterne = HorlogeInterne.new()
	var k: MaintrelayKit = MaintrelayKit.new(h)
	k.depose("jules", "penser a regenerer l index")
	resultats.append({"nom": "depose", "ok": int(k.prend().get("resultat", {}).get("moment", 9)) == 0})
	k.depose("jules", "premier")
	k.depose("marie", "second")
	var p1: Dictionary = k.prend()
	resultats.append({"nom": "prend_fifo", "ok": str(p1.get("resultat", {}).get("texte", "")) == "premier"})
	h.avance(100)
	k.depose("jules", "recent")
	var p2: Dictionary = k.purge(50)
	resultats.append({"nom": "purge_age", "ok": int(p2.get("resultat", {}).get("supprimes", 0)) == 1})
	resultats.append({"nom": "message_recent", "ok": str(k.prend().get("resultat", {}).get("texte", "")) == "recent"})
	resultats.append({"nom": "file_vide", "ok": not bool(k.prend().get("ok", true))})
	resultats.append({"nom": "invalide", "ok": not bool(k.depose("", "x").get("ok", true)) and not bool(k.depose("jules", "").get("ok", true))})
	var gros: MaintrelayKit = MaintrelayKit.new()
	var i: int = 0
	while i < 30:
		gros.depose("a", "m" + str(i))
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.depose("a", "de trop").get("ok", true))})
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

# Harnais headless pour MaintRelay (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/maint_relay.gd").new()

func _verifier_depose() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.depose("jules", "message")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("taille", 0)) == 1

func _verifier_prend_fifo() -> bool:
	var r: Object = _fabriquer()
	r.depose("a", "premier")
	r.depose("b", "second")
	var v: Dictionary = r.prend()
	return str(v.get("resultat", {}).get("texte", "")) == "premier"

func _verifier_purge_age() -> bool:
	var r: Object = _fabriquer()
	r.depose("a", "vieux")
	var h: Object = r._horloge
	h.avance(100)
	var v: Dictionary = r.purge(50)
	return int(v.get("resultat", {}).get("supprimes", 0)) == 1

func _verifier_message_recent() -> bool:
	var r: Object = _fabriquer()
	r.depose("a", "vieux")
	var h: Object = r._horloge
	h.avance(100)
	r.depose("b", "recent")
	r.purge(50)
	var v: Dictionary = r.prend()
	return str(v.get("resultat", {}).get("texte", "")) == "recent"

func _verifier_file_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.prend()
	return not bool(v.get("ok", true))

func _verifier_invalide() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.depose("", "x")
	var b: Dictionary = r.depose("a", "")
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 30:
		r.depose("a", "m" + str(i))
		i += 1
	var v: Dictionary = r.depose("a", "de trop")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["depose", _verifier_depose],
		["prend_fifo", _verifier_prend_fifo],
		["purge_age", _verifier_purge_age],
		["message_recent", _verifier_message_recent],
		["file_vide", _verifier_file_vide],
		["invalide", _verifier_invalide],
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
	print("maintrelay_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/maint_relay.gd" $core
Write-FileUtf8 "tests/maint_relay_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/maint_relay.gd", "tests/maint_relay_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[MAINTRELAYKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[MAINTRELAYKIT] termine."
