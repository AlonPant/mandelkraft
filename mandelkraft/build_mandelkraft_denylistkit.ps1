# ============================================================
# build_mandelkraft_denylistkit.ps1 - MONOLITHE DENYLIST v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : liste noire de motifs (sous-chaine) : toute cible
#        contenant un motif est refusee, avec le motif en cause.
#        Journal plafonne des refus, doublons et motifs trop
#        courts refuses.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/denylist.gd    (DenyList, class_name DenylistKit)
#   - tests/denylist_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : denylist_verifie, denylist_ajoute
# Commande : /denylist
# Cles i18n : denylist.titre, denylist.refuse, denylist.autorise, denylist.journal
# Ligne TOOL protocolkit/uidocs :
#   denylist_verifie(cible) -> verdict (autorise, motif)
#   denylist_ajoute(motif) -> ajoute un motif a la liste noire
# COMMANDS cmdkit : denylist_verifie, denylist_ajoute ; menu ui : DenyList
# BRANCHE DISPATCH (agentcorekit) :
#   var denylist_path: String = "res://addons/mandelkrafter/ai/core/denylist.gd"
#   if not ResourceLoader.exists(denylist_path):
#       denylist_path = ""
#   "denylist_verifie": if denylist_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-denylistkit
# title: Mandelkraft - DenyList v1.4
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
		Write-Host "[DENYLISTKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[DENYLISTKIT] ecrit : $RelPath"
}

$core = @'
class_name DenylistKit
extends RefCounted

# DenyList : liste noire de motifs. Toute cible contenant un
# motif est refusee, avec le motif en cause. Journal plafonne
# des refus.

const PLAFOND_JOURNAL: int = 100

var _motifs: Array = []
var _journal: Array = []

func _init(motifs: Array = []) -> void:
	for m in motifs:
		ajoute(str(m))

func _est_motif_valide(motif: String) -> bool:
	return motif.length() >= 2 and motif.length() <= 64

func ajoute(motif: String) -> Dictionary:
	if not _est_motif_valide(motif):
		return {"ok": false, "resultat": {}, "error": "motif invalide : " + motif}
	if _motifs.find(motif) >= 0:
		return {"ok": false, "resultat": {}, "error": "deja present : " + motif}
	_motifs.append(motif)
	return {"ok": true, "resultat": {"taille": _motifs.size()}, "error": ""}

func retire(motif: String) -> Dictionary:
	var i: int = _motifs.find(motif)
	if i < 0:
		return {"ok": false, "resultat": {}, "error": "absent : " + motif}
	_motifs.remove_at(i)
	return {"ok": true, "resultat": {"taille": _motifs.size()}, "error": ""}

func verifie(cible: String) -> Dictionary:
	if cible.length() < 1:
		return {"ok": false, "resultat": {}, "error": "cible vide"}
	for m in _motifs:
		var motif: String = str(m)
		if cible.find(motif) >= 0:
			_journal.append({"cible": cible, "motif": motif})
			while _journal.size() > PLAFOND_JOURNAL:
				_journal.pop_front()
			return {"ok": true, "resultat": {"autorise": false, "motif": motif}, "error": ""}
	return {"ok": true, "resultat": {"autorise": true, "motif": ""}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(motif: String) -> Dictionary", "retire(motif: String) -> Dictionary", "verifie(cible: String) -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "denylistkit", "version": "1.3", "classe": "DenylistKit", "fichiers": ["addons/mandelkrafter/ai/core/denylist.gd", "tests/denylist_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var d: DenylistKit = DenylistKit.new(["secret", "admin"])
	var v1: Dictionary = d.verifie("lire secret.gd")
	resultats.append({"nom": "refuse_souschaine", "ok": not bool(v1.get("resultat", {}).get("autorise", true)) and (v1.get("resultat", {}).get("motif", "") as String) == "secret"})
	var v2: Dictionary = d.verifie("main.gd")
	resultats.append({"nom": "autorise_autre", "ok": bool(v2.get("resultat", {}).get("autorise", false))})
	var v3: Dictionary = d.ajoute("secret")
	resultats.append({"nom": "doublon", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = d.retire("inconnu")
	resultats.append({"nom": "retire_absent", "ok": not bool(v4.get("ok", true))})
	var v5: Dictionary = d.ajoute("x")
	resultats.append({"nom": "motif_trop_court", "ok": not bool(v5.get("ok", true))})
	var v6: Dictionary = d.verifie("")
	resultats.append({"nom": "cible_vide", "ok": not bool(v6.get("ok", true))})
	resultats.append({"nom": "journal", "ok": int(d.journal().get("resultat", {}).get("entrees", 0)) == 1})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour DenyList (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/denylist.gd").new(["secret", "admin"])

func _verifier_refuse_souschaine() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie("lire secret.gd")
	return not bool(v.get("resultat", {}).get("autorise", true))

func _verifier_autorise_autre() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie("main.gd")
	return bool(v.get("resultat", {}).get("autorise", false))

func _verifier_doublon() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("secret")
	return not bool(v.get("ok", true))

func _verifier_retire_absent() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.retire("inconnu")
	return not bool(v.get("ok", true))

func _verifier_motif_trop_court() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("x")
	return not bool(v.get("ok", true))

func _verifier_cible_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie("")
	return not bool(v.get("ok", true))

func _verifier_journal() -> bool:
	var r: Object = _fabriquer()
	r.verifie("lire secret.gd")
	var v: Dictionary = r.journal()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 1

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["refuse_souschaine", _verifier_refuse_souschaine],
		["autorise_autre", _verifier_autorise_autre],
		["doublon", _verifier_doublon],
		["retire_absent", _verifier_retire_absent],
		["motif_trop_court", _verifier_motif_trop_court],
		["cible_vide", _verifier_cible_vide],
		["journal", _verifier_journal],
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
	print("denylist_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/denylist.gd" $core
Write-FileUtf8 "tests/denylist_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/denylist.gd", "tests/denylist_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[DENYLISTKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[DENYLISTKIT] termine."
