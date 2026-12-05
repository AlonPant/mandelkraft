# ============================================================
# build_mandelkraft_audittrailkit.ps1 - MONOLITHE AUDITTRAIL v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : piste d audit des actions sensibles : chaque evenement
#        est horodate par une horloge interne (avancee a la main
#        pour les tests), range par categorie, filtre par
#        categorie, export texte, plafond circulaire.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/audit_trail.gd    (AuditTrail, class_name AuditTrailKit)
#   - tests/audit_trail_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : audit_evenement, audit_export
# Commande : /audit
# Cles i18n : audit.titre, audit.evenement, audit.filtre, audit.export
# Ligne TOOL protocolkit/uidocs :
#   audit_evenement(categorie, message) -> enregistre un evenement horodate
#   audit_export() -> texte de la piste d audit complete
# COMMANDS cmdkit : audit_evenement, audit_export ; menu ui : AuditTrail
# BRANCHE DISPATCH (agentcorekit) :
#   var audit_path: String = "res://addons/mandelkrafter/ai/core/audit_trail.gd"
#   if not ResourceLoader.exists(audit_path):
#       audit_path = ""
#   "audit_evenement": if audit_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-audittrailkit
# title: Mandelkraft - AuditTrail v1.4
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
		Write-Host "[AUDITTRAILKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[AUDITTRAILKIT] ecrit : $RelPath"
}

$core = @'
class_name AuditTrailKit
extends RefCounted

# AuditTrail : piste d audit des actions sensibles. Chaque
# evenement est horodate par une horloge interne (avancee a la
# main pour les tests), plafond circulaire, filtre par
# categorie, export texte.

const PLAFOND: int = 200

var _evenements: Array = []
var _maintenant: int = 1000

func _init() -> void:
	pass

func avancer(secondes: int) -> void:
	if secondes > 0:
		_maintenant += secondes

func evenement(categorie: String, message: String) -> Dictionary:
	if categorie.length() < 1:
		return {"ok": false, "resultat": {}, "error": "categorie vide"}
	if message.length() < 1:
		return {"ok": false, "resultat": {}, "error": "message vide"}
	_evenements.append({"quand": _maintenant, "categorie": categorie, "message": message})
	while _evenements.size() > PLAFOND:
		_evenements.pop_front()
	return {"ok": true, "resultat": {"quand": _maintenant, "total": _evenements.size()}, "error": ""}

func filtre(categorie: String) -> Dictionary:
	var selection: Array = []
	for e in _evenements:
		var ev: Dictionary = e as Dictionary
		if str(ev.get("categorie", "")) == categorie:
			selection.append(ev)
	return {"ok": true, "resultat": {"entrees": selection.size(), "lignes": selection}, "error": ""}

func export() -> Dictionary:
	var lignes: Array = []
	for e in _evenements:
		var ev: Dictionary = e as Dictionary
		lignes.append(str(ev.get("quand", 0)) + " [" + str(ev.get("categorie", "")) + "] " + str(ev.get("message", "")))
	return {"ok": true, "resultat": {"texte": "\n".join(lignes)}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["avancer(secondes: int) -> void", "evenement(categorie: String, message: String) -> Dictionary", "filtre(categorie: String) -> Dictionary", "export() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "audittrailkit", "version": "1.3", "classe": "AuditTrailKit", "fichiers": ["addons/mandelkrafter/ai/core/audit_trail.gd", "tests/audit_trail_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var a: AuditTrailKit = AuditTrailKit.new()
	var v1: Dictionary = a.evenement("ecriture", "fichier x")
	resultats.append({"nom": "evenement_ok", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("quand", 0)) == 1000})
	a.avancer(10)
	var v2: Dictionary = a.evenement("lecture", "fichier y")
	resultats.append({"nom": "horodatage", "ok": int(v2.get("resultat", {}).get("quand", 0)) == 1010})
	var v3: Dictionary = a.filtre("ecriture")
	resultats.append({"nom": "filtre_categorie", "ok": int(v3.get("resultat", {}).get("entrees", 0)) == 1})
	var v4: Dictionary = a.export()
	var texte: String = v4.get("resultat", {}).get("texte", "") as String
	resultats.append({"nom": "export", "ok": texte.find("[ecriture]") >= 0 and texte.find("[lecture]") >= 0})
	var p: AuditTrailKit = AuditTrailKit.new()
	for i in range(205):
		p.evenement("boucle", "e" + str(i))
	resultats.append({"nom": "plafond", "ok": int(p.filtre("boucle").get("resultat", {}).get("entrees", 0)) == 200})
	resultats.append({"nom": "categorie_vide", "ok": not bool(a.evenement("", "x").get("ok", true))})
	resultats.append({"nom": "message_vide", "ok": not bool(a.evenement("ecriture", "").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour AuditTrail (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/audit_trail.gd").new()

func _verifier_evenement_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.evenement("ecriture", "fichier x")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("quand", 0)) == 1000

func _verifier_horodatage() -> bool:
	var r: Object = _fabriquer()
	r.evenement("ecriture", "a")
	r.avancer(10)
	var v: Dictionary = r.evenement("lecture", "b")
	return int(v.get("resultat", {}).get("quand", 0)) == 1010

func _verifier_filtre_categorie() -> bool:
	var r: Object = _fabriquer()
	r.evenement("ecriture", "a")
	r.evenement("lecture", "b")
	var v: Dictionary = r.filtre("ecriture")
	return int(v.get("resultat", {}).get("entrees", 0)) == 1

func _verifier_export() -> bool:
	var r: Object = _fabriquer()
	r.evenement("ecriture", "a")
	r.evenement("lecture", "b")
	var v: Dictionary = r.export()
	var t: String = v.get("resultat", {}).get("texte", "") as String
	return t.find("[ecriture]") >= 0 and t.find("[lecture]") >= 0

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	for i in range(205):
		r.evenement("boucle", "e" + str(i))
	var v: Dictionary = r.filtre("boucle")
	return int(v.get("resultat", {}).get("entrees", 0)) == 200

func _verifier_categorie_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.evenement("", "x")
	return not bool(v.get("ok", true))

func _verifier_message_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.evenement("ecriture", "")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["evenement_ok", _verifier_evenement_ok],
		["horodatage", _verifier_horodatage],
		["filtre_categorie", _verifier_filtre_categorie],
		["export", _verifier_export],
		["plafond", _verifier_plafond],
		["categorie_vide", _verifier_categorie_vide],
		["message_vide", _verifier_message_vide],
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
	print("audittrail_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/audit_trail.gd" $core
Write-FileUtf8 "tests/audit_trail_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/audit_trail.gd", "tests/audit_trail_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[AUDITTRAILKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[AUDITTRAILKIT] termine."
