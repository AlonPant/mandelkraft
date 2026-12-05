# ============================================================
# build_mandelkraft_safebootkit.ps1 - MONOLITHE SAFEBOOT v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : demarrage securise : liste de controles prealables
#        (fichier present, version compatible, quota respecte),
#        verdict GO / NOGO motive, journal du demarrage.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/safeboot.gd    (SafeBoot, class_name SafeBootKit)
#   - tests/safeboot_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : safeboot_verdict, safeboot_journal
# Commande : /safeboot
# Cles i18n : safeboot.titre, safeboot.go, safeboot.nogo, safeboot.journal
# Ligne TOOL protocolkit/uidocs :
#   safeboot_verdict(etat) -> verdict GO / NOGO avec motifs
#   safeboot_journal() -> journal du dernier demarrage
# COMMANDS cmdkit : safeboot_verdict, safeboot_journal ; menu ui : SafeBoot
# BRANCHE DISPATCH (agentcorekit) :
#   var safeboot_path: String = "res://addons/mandelkrafter/ai/core/safeboot.gd"
#   if not ResourceLoader.exists(safeboot_path):
#       safeboot_path = ""
#   "safeboot_verdict": if safeboot_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-safebootkit
# title: Mandelkraft - SafeBoot v1.4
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
		Write-Host "[SAFEBOOTKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[SAFEBOOTKIT] ecrit : $RelPath"
}

$core = @'
class_name SafeBootKit
extends RefCounted

# SafeBoot : demarrage securise. Un etat declare (fichiers
# presents, version, quota) passe une liste de controles ; le
# verdict GO / NOGO est motive, le demarrage est journalise.

const VERSION_MINIMALE: String = "4.7"
const QUOTA_MAX: int = 1000

var _journal: Array = []

func _init() -> void:
	pass

func _version_ok(version: String) -> bool:
	if version.length() < 1:
		return false
	var morceaux_version: PackedStringArray = version.split(".")
	var morceaux_min: PackedStringArray = VERSION_MINIMALE.split(".")
	var i: int = 0
	while i < morceaux_version.size() and i < morceaux_min.size():
		if int(morceaux_version[i]) != int(morceaux_min[i]):
			return int(morceaux_version[i]) > int(morceaux_min[i])
		i += 1
	return morceaux_version.size() >= morceaux_min.size()

func verdict(etat: Dictionary) -> Dictionary:
	var motifs: Array = []
	var fichiers: Array = etat.get("fichiers", []) as Array
	if fichiers.is_empty():
		motifs.append("aucun fichier declare")
	var version: String = str(etat.get("version", ""))
	if not _version_ok(version):
		motifs.append("version incompatible : " + version)
	var quota: int = int(etat.get("quota", 0))
	if quota > QUOTA_MAX:
		motifs.append("quota depasse : " + str(quota))
	var go: bool = motifs.is_empty()
	_journal.append({"go": go, "motifs": motifs})
	while _journal.size() > 100:
		_journal.pop_front()
	return {"ok": true, "resultat": {"go": go, "motifs": motifs}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["verdict(etat: Dictionary) -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "safebootkit", "version": "1.3", "classe": "SafeBootKit", "fichiers": ["addons/mandelkrafter/ai/core/safeboot.gd", "tests/safeboot_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var s: SafeBootKit = SafeBootKit.new()
	var v1: Dictionary = s.verdict({"fichiers": ["main.gd"], "version": "4.7", "quota": 100})
	resultats.append({"nom": "go", "ok": bool(v1.get("resultat", {}).get("go", false))})
	var v2: Dictionary = s.verdict({"fichiers": [], "version": "4.7", "quota": 100})
	resultats.append({"nom": "fichier_absent", "ok": not bool(v2.get("resultat", {}).get("go", true))})
	var v3: Dictionary = s.verdict({"fichiers": ["main.gd"], "version": "4.6", "quota": 100})
	var r3: Dictionary = v3.get("resultat", {}) as Dictionary
	resultats.append({"nom": "version_incompatible", "ok": not bool(r3.get("go", true)) and int((r3.get("motifs", []) as Array).size()) == 1})
	var v4: Dictionary = s.verdict({"fichiers": ["main.gd"], "version": "4.7", "quota": 2000})
	resultats.append({"nom": "quota_depasse", "ok": not bool(v4.get("resultat", {}).get("go", true))})
	var v5: Dictionary = s.verdict({"fichiers": [], "version": "4.0", "quota": 2000})
	resultats.append({"nom": "motifs_cumules", "ok": int((v5.get("resultat", {}).get("motifs", []) as Array).size()) == 3})
	resultats.append({"nom": "journal", "ok": int(s.journal().get("resultat", {}).get("entrees", 0)) == 5})
	var v6: Dictionary = s.verdict({"fichiers": ["main.gd"], "version": "4.7.1", "quota": 1000})
	resultats.append({"nom": "version_limite_ok", "ok": bool(v6.get("resultat", {}).get("go", false))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour SafeBoot (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/safeboot.gd").new()

func _verifier_go() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict({"fichiers": ["main.gd"], "version": "4.7", "quota": 100})
	return bool(v.get("resultat", {}).get("go", false))

func _verifier_fichier_absent() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict({"fichiers": [], "version": "4.7", "quota": 100})
	return not bool(v.get("resultat", {}).get("go", true))

func _verifier_version_incompatible() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict({"fichiers": ["main.gd"], "version": "4.6", "quota": 100})
	return not bool(v.get("resultat", {}).get("go", true))

func _verifier_quota_depasse() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict({"fichiers": ["main.gd"], "version": "4.7", "quota": 2000})
	return not bool(v.get("resultat", {}).get("go", true))

func _verifier_motifs_cumules() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict({"fichiers": [], "version": "4.0", "quota": 2000})
	return int((v.get("resultat", {}).get("motifs", []) as Array).size()) == 3

func _verifier_journal() -> bool:
	var r: Object = _fabriquer()
	r.verdict({"fichiers": ["main.gd"], "version": "4.7", "quota": 100})
	var v: Dictionary = r.journal()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 1

func _verifier_entree_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict({"fichiers": ["main.gd"], "version": "4.7.1", "quota": 1000})
	return bool(v.get("resultat", {}).get("go", false))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["go", _verifier_go],
		["fichier_absent", _verifier_fichier_absent],
		["version_incompatible", _verifier_version_incompatible],
		["quota_depasse", _verifier_quota_depasse],
		["motifs_cumules", _verifier_motifs_cumules],
		["journal", _verifier_journal],
		["entree_invalide", _verifier_entree_invalide],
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
	print("safeboot_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/safeboot.gd" $core
Write-FileUtf8 "tests/safeboot_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/safeboot.gd", "tests/safeboot_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[SAFEBOOTKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[SAFEBOOTKIT] termine."
