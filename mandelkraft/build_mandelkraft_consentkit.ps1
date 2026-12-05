# ============================================================
# build_mandelkraft_consentkit.ps1 - MONOLITHE CONSENT v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : consentements par domaine d action : demande, accorde,
#        retire, verifie ; expiration par horloge interne
#        (avancee a la main pour les tests) ; un domaine n
#        entraine pas l autre.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/consent.gd    (Consent, class_name ConsentKit)
#   - tests/consent_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : consent_verifie, consent_accorde
# Commande : /consent
# Cles i18n : consent.titre, consent.accorde, consent.refuse, consent.expire
# Ligne TOOL protocolkit/uidocs :
#   consent_verifie(domaine) -> verdict (accorde, expire)
#   consent_accorde(domaine, duree) -> accorde un consentement
# COMMANDS cmdkit : consent_verifie, consent_accorde ; menu ui : Consent
# BRANCHE DISPATCH (agentcorekit) :
#   var consent_path: String = "res://addons/mandelkrafter/ai/core/consent.gd"
#   if not ResourceLoader.exists(consent_path):
#       consent_path = ""
#   "consent_verifie": if consent_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-consentkit
# title: Mandelkraft - Consent v1.4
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
		Write-Host "[CONSENTKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[CONSENTKIT] ecrit : $RelPath"
}

$core = @'
class_name ConsentKit
extends RefCounted

# Consent : consentements par domaine d action. Un accord porte
# sur un domaine et une duree ; il expire selon une horloge
# interne (avancee a la main pour les tests). Retrait immediat
# possible. Les domaines sont independants.

const PLAFOND: int = 100

var _accords: Dictionary = {}
var _maintenant: int = 0

func _init() -> void:
	pass

func avancer(secondes: int) -> void:
	if secondes > 0:
		_maintenant += secondes

func _est_domaine_valide(domaine: String) -> bool:
	if domaine.length() < 1 or domaine.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(domaine) != null

func accorde(domaine: String, duree: int) -> Dictionary:
	if not _est_domaine_valide(domaine):
		return {"ok": false, "resultat": {}, "error": "domaine invalide : " + domaine}
	if duree <= 0:
		return {"ok": false, "resultat": {}, "error": "duree invalide : " + str(duree)}
	if _accords.size() >= PLAFOND and not _accords.has(domaine):
		return {"ok": false, "resultat": {}, "error": "plafond atteint"}
	_accords[domaine] = {"depuis": _maintenant, "jusqu_a": _maintenant + duree}
	return {"ok": true, "resultat": {"domaine": domaine, "jusqu_a": _maintenant + duree}, "error": ""}

func retire(domaine: String) -> Dictionary:
	if not _accords.has(domaine):
		return {"ok": false, "resultat": {}, "error": "aucun accord : " + domaine}
	_accords.erase(domaine)
	return {"ok": true, "resultat": {"domaine": domaine}, "error": ""}

func verifie(domaine: String) -> Dictionary:
	if not _accords.has(domaine):
		return {"ok": true, "resultat": {"accorde": false, "motif": "absent"}, "error": ""}
	var accord: Dictionary = _accords[domaine] as Dictionary
	if _maintenant >= int(accord.get("jusqu_a", 0)):
		_accords.erase(domaine)
		return {"ok": true, "resultat": {"accorde": false, "motif": "expire"}, "error": ""}
	return {"ok": true, "resultat": {"accorde": true, "motif": ""}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["avancer(secondes: int) -> void", "accorde(domaine: String, duree: int) -> Dictionary", "retire(domaine: String) -> Dictionary", "verifie(domaine: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "consentkit", "version": "1.3", "classe": "ConsentKit", "fichiers": ["addons/mandelkrafter/ai/core/consent.gd", "tests/consent_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var c: ConsentKit = ConsentKit.new()
	var v1: Dictionary = c.accorde("fichiers", 100)
	resultats.append({"nom": "demande_accorde", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = c.verifie("fichiers")
	resultats.append({"nom": "verifie_accorde", "ok": bool(v2.get("resultat", {}).get("accorde", false))})
	var v3: Dictionary = c.verifie("reseau")
	resultats.append({"nom": "verifie_refuse", "ok": not bool(v3.get("resultat", {}).get("accorde", true))})
	c.retire("fichiers")
	var v4: Dictionary = c.verifie("fichiers")
	resultats.append({"nom": "retire", "ok": not bool(v4.get("resultat", {}).get("accorde", true))})
	var d: ConsentKit = ConsentKit.new()
	d.accorde("fichiers", 10)
	d.avancer(10)
	var v5: Dictionary = d.verifie("fichiers")
	resultats.append({"nom": "expire", "ok": not bool(v5.get("resultat", {}).get("accorde", true)) and (v5.get("resultat", {}).get("motif", "") as String) == "expire"})
	var e: ConsentKit = ConsentKit.new()
	e.accorde("fichiers", 100)
	e.accorde("reseau", 100)
	e.retire("fichiers")
	var v6: Dictionary = e.verifie("reseau")
	resultats.append({"nom": "domaines_separes", "ok": bool(v6.get("resultat", {}).get("accorde", false))})
	var v7: Dictionary = e.accorde("fichiers", -5)
	resultats.append({"nom": "duree_invalide", "ok": not bool(v7.get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour Consent (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/consent.gd").new()

func _verifier_demande_accorde() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.accorde("fichiers", 100)
	return bool(v.get("ok", false))

func _verifier_verifie_refuse() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie("reseau")
	return not bool(v.get("resultat", {}).get("accorde", true))

func _verifier_retire() -> bool:
	var r: Object = _fabriquer()
	r.accorde("fichiers", 100)
	r.retire("fichiers")
	var v: Dictionary = r.verifie("fichiers")
	return not bool(v.get("resultat", {}).get("accorde", true))

func _verifier_expire() -> bool:
	var r: Object = _fabriquer()
	r.accorde("fichiers", 10)
	r.avancer(10)
	var v: Dictionary = r.verifie("fichiers")
	return not bool(v.get("resultat", {}).get("accorde", true))

func _verifier_domaines_separes() -> bool:
	var r: Object = _fabriquer()
	r.accorde("fichiers", 100)
	r.accorde("reseau", 100)
	r.retire("fichiers")
	var v: Dictionary = r.verifie("reseau")
	return bool(v.get("resultat", {}).get("accorde", false))

func _verifier_double_accord() -> bool:
	var r: Object = _fabriquer()
	r.accorde("fichiers", 100)
	var v: Dictionary = r.accorde("fichiers", 200)
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("jusqu_a", 0)) == 200

func _verifier_duree_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.accorde("fichiers", -5)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["demande_accorde", _verifier_demande_accorde],
		["verifie_refuse", _verifier_verifie_refuse],
		["retire", _verifier_retire],
		["expire", _verifier_expire],
		["domaines_separes", _verifier_domaines_separes],
		["double_accord", _verifier_double_accord],
		["duree_invalide", _verifier_duree_invalide],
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
	print("consent_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/consent.gd" $core
Write-FileUtf8 "tests/consent_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/consent.gd", "tests/consent_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[CONSENTKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[CONSENTKIT] termine."
