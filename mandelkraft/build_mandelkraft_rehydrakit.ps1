# ============================================================
# build_mandelkraft_rehydrakit.ps1 - MONOLITHE REHYDRA v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : rehydratation au demarrage : reconstruction des stores
#        depuis le disque en etapes verifiees, reprise sur
#        fichier corrompu (sauvegarde .bak), rapport d'etapes,
#        plafonds.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/rehydra.gd          (Rehydra, class_name RehydraKit)
#   - tests/rehydra_test.gd       (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : rehydra_run, rehydra_status
# Commande : /rehydra
# Cles i18n : rehydra.titre, rehydra.run_ok, rehydra.corrompu, rehydra.status
# Ligne TOOL protocolkit/uidocs :
#   rehydra_run() -> reconstruit les stores declares depuis le disque
#   rehydra_status() -> rapport de la derniere rehydratation
# COMMANDS cmdkit : rehydra_run, rehydra_status ; menu ui : Rehydra
# BRANCHE DISPATCH (agentcorekit) :
#   var rehydra_path: String = "res://addons/mandelkrafter/ai/core/rehydra.gd"
#   if not ResourceLoader.exists(rehydra_path):
#       rehydra_path = ""
#   "rehydra_run": if rehydra_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-rehydrakit
# title: Mandelkraft - Rehydra v1.4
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
		Write-Host "[REHYDRAKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[REHYDRAKIT] ecrit : $RelPath"
}

$core = @'
class_name RehydraKit
extends RefCounted

# Rehydra : reconstruction des stores depuis le disque.
# Etapes declarees : nom + chemin de fichier. Chaque etape lit le
# fichier, parse le JSON, verifie la presence des cles requises.
# Fichier corrompu : sauvegarde en .bak puis etape en echec
# (jamais de suppression). Rapport horodate plafonne.

const PLAFOND_ETAPES: int = 32
const PLAFOND_RAPPORTS: int = 20
const PLAFOND_CLES_REQUISES: int = 16
const PLAFOND_TAILLE_FICHIER: int = 10000000

var _horloge: Object
var _etapes: Dictionary = {}
var _rapports: Array = []

func _init(horloge: Object = null) -> void:
	_horloge = horloge

func _horodatage() -> String:
	if _horloge != null and _horloge.has_method("maintenant"):
		return str(_horloge.call("maintenant"))
	return str(Time.get_unix_time_from_system())

func declare_etape(nom: String, chemin: String, cles_requises: Array) -> Dictionary:
	if nom.length() < 1 or nom.length() > 32:
		return {"ok": false, "resultat": {}, "error": "nom d etape invalide"}
	if chemin.length() < 1 or chemin.length() > 256:
		return {"ok": false, "resultat": {}, "error": "chemin invalide"}
	if cles_requises.size() > PLAFOND_CLES_REQUISES:
		return {"ok": false, "resultat": {}, "error": "trop de cles requises"}
	if _etapes.size() >= PLAFOND_ETAPES and not _etapes.has(nom):
		return {"ok": false, "resultat": {}, "error": "plafond d etapes atteint"}
	_etapes[nom] = {"chemin": chemin, "cles": cles_requises}
	return {"ok": true, "resultat": {"nom": nom, "chemin": chemin}, "error": ""}

func run() -> Dictionary:
	var rapport: Array = []
	var faites: int = 0
	var echecs: int = 0
	for nom in _etapes.keys():
		var etape: Dictionary = _etapes[nom] as Dictionary
		var chemin: String = str(etape.get("chemin", ""))
		var cles: Array = etape.get("cles", []) as Array
		var verdict: Dictionary = _rehydrater_etape(chemin, cles)
		var ok_etape: bool = bool(verdict.get("ok", false))
		if ok_etape:
			faites += 1
		else:
			echecs += 1
		rapport.append({"nom": nom, "chemin": chemin, "ok": ok_etape, "motif": str(verdict.get("error", ""))})
	_rapports.append({"horodatage": _horodatage(), "faites": faites, "echecs": echecs, "rapport": rapport})
	while _rapports.size() > PLAFOND_RAPPORTS:
		_rapports.pop_front()
	return {"ok": echecs == 0, "resultat": {"faites": faites, "echecs": echecs, "rapport": rapport}, "error": ""}

func _rehydrater_etape(chemin: String, cles: Array) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		return {"ok": false, "resultat": {}, "error": "fichier absent"}
	var fichier: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if fichier == null:
		return {"ok": false, "resultat": {}, "error": "fichier illisible"}
	var texte: String = fichier.get_as_text()
	fichier.close()
	if texte.length() > PLAFOND_TAILLE_FICHIER:
		return {"ok": false, "resultat": {}, "error": "fichier trop grand"}
	var donnees_v: Variant = JSON.parse_string(texte)
	if not (donnees_v is Dictionary):
		_mettre_en_bak(chemin)
		return {"ok": false, "resultat": {}, "error": "fichier corrompu, sauvegarde .bak"}
	var donnees: Dictionary = donnees_v as Dictionary
	for cle in cles:
		if not donnees.has(str(cle)):
			_mettre_en_bak(chemin)
			return {"ok": false, "resultat": {}, "error": "cle requise absente : " + str(cle)}
	return {"ok": true, "resultat": {"taille": donnees.size()}, "error": ""}

func _mettre_en_bak(chemin: String) -> void:
	if FileAccess.file_exists(chemin):
		DirAccess.rename_absolute(chemin, chemin + ".bak")

func status() -> Dictionary:
	if _rapports.size() == 0:
		return {"ok": true, "resultat": {"etapes_declarees": _etapes.size(), "dernier_rapport": {}}, "error": ""}
	var dernier: Dictionary = _rapports[_rapports.size() - 1] as Dictionary
	return {"ok": true, "resultat": {"etapes_declarees": _etapes.size(), "dernier_rapport": dernier}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["declare_etape(nom: String, chemin: String, cles_requises: Array) -> Dictionary", "run() -> Dictionary", "status() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "rehydrakit", "version": "1.3", "classe": "RehydraKit", "fichiers": ["addons/mandelkrafter/ai/core/rehydra.gd", "tests/rehydra_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var d: RehydraKit = RehydraKit.new()
	var r1: Dictionary = d.declare_etape("prefs", "user://ia/test_rehydra_ok.json", ["valeur"])
	resultats.append({"nom": "declare_ok", "ok": bool(r1.get("ok", false))})
	var r2: Dictionary = d.declare_etape("", "chemin", [])
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(r2.get("ok", true))})
	var r3: Dictionary = d.declare_etape("x", "", [])
	resultats.append({"nom": "chemin_invalide_refuse", "ok": not bool(r3.get("ok", true))})
	var ok_store: Dictionary = {"valeur": 42}
	_ecrire_faitice("user://ia/test_rehydra_ok.json", JSON.stringify(ok_store))
	_ecrire_faitice("user://ia/test_rehydra_ko.json", "pas du json ]")
	var d2: RehydraKit = RehydraKit.new()
	d2.declare_etape("ok", "user://ia/test_rehydra_ok.json", ["valeur"])
	d2.declare_etape("ko", "user://ia/test_rehydra_ko.json", [])
	d2.declare_etape("absent", "user://ia/test_rehydra_absent.json", [])
	var run_v: Dictionary = d2.run()
	var run_res: Dictionary = run_v.get("resultat", {}) as Dictionary
	resultats.append({"nom": "run_mixte", "ok": int(run_res.get("faites", 0)) == 1 and int(run_res.get("echecs", 0)) == 2})
	resultats.append({"nom": "bak_cree", "ok": FileAccess.file_exists("user://ia/test_rehydra_ko.json.bak")})
	var st: Dictionary = d2.status()
	var st_res: Dictionary = st.get("resultat", {}) as Dictionary
	resultats.append({"nom": "status_dernier", "ok": (st_res.get("dernier_rapport", {}) as Dictionary).has("faites")})
	var d3: RehydraKit = RehydraKit.new()
	d3.declare_etape("cle_manquante", "user://ia/test_rehydra_ok.json", ["autre"])
	var run_v3: Dictionary = d3.run()
	resultats.append({"nom": "cle_requise_absente", "ok": not bool(run_v3.get("ok", true))})
	var tout_ok: bool = true
	for r in resultats:
		if not bool((r as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}

func _ecrire_faitice(chemin: String, contenu: String) -> void:
	var fichier: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	if fichier != null:
		fichier.store_string(contenu)
		fichier.close()
'@

$test = @'
extends SceneTree

# Harnais headless pour Rehydra (8 tests). Sans class_name. Sans reseau.

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/rehydra.gd").new()

func _ecrire(chemin: String, contenu: String) -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(contenu)
	f.close()

func _verifier_declare() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.declare_etape("prefs", "user://ia/rh_t1.json", ["a"])
	return bool(v.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.declare_etape("", "x", [])
	return not bool(v.get("ok", true))

func _verifier_fichier_absent() -> bool:
	var r: Object = _fabriquer()
	r.declare_etape("a", "user://ia/rh_absent_t1.json", [])
	var run_v: Dictionary = r.run()
	var res: Dictionary = run_v.get("resultat", {}) as Dictionary
	return int(res.get("echecs", 0)) == 1

func _verifier_fichier_corrompu() -> bool:
	_ecrire("user://ia/rh_ko_t1.json", "xxxcorrompu")
	var r: Object = _fabriquer()
	r.declare_etape("a", "user://ia/rh_ko_t1.json", [])
	r.run()
	return FileAccess.file_exists("user://ia/rh_ko_t1.json.bak")

func _verifier_cle_requise() -> bool:
	_ecrire("user://ia/rh_ok_t1.json", "{\"a\":1}")
	var r: Object = _fabriquer()
	r.declare_etape("a", "user://ia/rh_ok_t1.json", ["a"])
	var run_v: Dictionary = r.run()
	return bool(run_v.get("ok", false))

func _verifier_cle_absente() -> bool:
	_ecrire("user://ia/rh_ok_t2.json", "{\"a\":1}")
	var r: Object = _fabriquer()
	r.declare_etape("a", "user://ia/rh_ok_t2.json", ["b"])
	var run_v: Dictionary = r.run()
	return not bool(run_v.get("ok", true))

func _verifier_status() -> bool:
	var r: Object = _fabriquer()
	r.declare_etape("a", "user://ia/rh_absent_t2.json", [])
	r.run()
	var s: Dictionary = r.status()
	var res: Dictionary = s.get("resultat", {}) as Dictionary
	return (res.get("dernier_rapport", {}) as Dictionary).has("echecs")

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["declare", _verifier_declare],
		["nom_invalide", _verifier_nom_invalide],
		["fichier_absent", _verifier_fichier_absent],
		["fichier_corrompu", _verifier_fichier_corrompu],
		["cle_requise", _verifier_cle_requise],
		["cle_absente", _verifier_cle_absente],
		["status", _verifier_status],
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
	print("rehydra_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/rehydra.gd" $core
Write-FileUtf8 "tests/rehydra_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/rehydra.gd", "tests/rehydra_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[REHYDRAKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[REHYDRAKIT] termine."
