# ============================================================
# build_mandelkraft_glancekit.ps1 - MONOLITHE GLANCE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : panneau coup d oeil : resume court d un etat par
#        compteurs declares (nom, valeur, priorite), tri par
#        priorite, plafond d entrees, rafraichissement horodate
#        par horloge interne.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/glance.gd    (Glance, class_name GlanceKit)
#   - tests/glance_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : glance_compteur, glance_resume
# Commande : /glance
# Cles i18n : glance.titre, glance.compteur, glance.resume, glance.priorite
# Ligne TOOL protocolkit/uidocs :
#   glance_compteur(nom, valeur, priorite) -> declare un compteur
#   glance_resume() -> resume trie par priorite decroissante
# COMMANDS cmdkit : glance_compteur, glance_resume ; menu ui : Glance
# BRANCHE DISPATCH (agentcorekit) :
#   var glance_path: String = "res://addons/mandelkrafter/ai/core/glance.gd"
#   if not ResourceLoader.exists(glance_path):
#       glance_path = ""
#   "glance_compteur": if glance_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-glancekit
# title: Mandelkraft - Glance v1.4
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
		Write-Host "[GLANCEKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[GLANCEKIT] ecrit : $RelPath"
}

$core = @'
class_name GlanceKit
extends RefCounted

# Glance : panneau coup d oeil. Compteurs declares (nom, valeur,
# priorite), resume trie par priorite decroissante puis par nom,
# horodatage par horloge interne, plafond d entrees.

const PLAFOND: int = 20

var _compteurs: Dictionary = {}
var _horloge: int = 0

func _init() -> void:
	pass

func avancer(secondes: int) -> void:
	if secondes > 0:
		_horloge += secondes

func compteur(nom: String, valeur: int, priorite: int = 0) -> Dictionary:
	if nom.length() < 1 or nom.length() > 24:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if not _compteurs.has(nom) and _compteurs.size() >= PLAFOND:
		return {"ok": false, "resultat": {}, "error": "plafond de compteurs atteint"}
	_compteurs[nom] = {"valeur": valeur, "priorite": priorite, "quand": _horloge}
	return {"ok": true, "resultat": {"nom": nom, "valeur": valeur}, "error": ""}

func supprime(nom: String) -> Dictionary:
	if not _compteurs.has(nom):
		return {"ok": false, "resultat": {}, "error": "compteur inconnu : " + nom}
	_compteurs.erase(nom)
	return {"ok": true, "resultat": {"nom": nom}, "error": ""}

func resume() -> Dictionary:
	var entrees: Array = []
	for nom in _compteurs.keys():
		var c: Dictionary = _compteurs[nom] as Dictionary
		entrees.append({"nom": str(nom), "valeur": int(c.get("valeur", 0)), "priorite": int(c.get("priorite", 0)), "quand": int(c.get("quand", 0))})
	var trie: Array = entrees.duplicate(true)
	return {"ok": true, "resultat": {"entrees": _tri_manuel(trie), "total": trie.size()}, "error": ""}

func _tri_manuel(entrees: Array) -> Array:
	var sortie: Array = entrees.duplicate(true)
	var n: int = sortie.size()
	var i: int = 0
	while i < n:
		var j: int = i + 1
		while j < n:
			var a: Dictionary = sortie[i] as Dictionary
			var b: Dictionary = sortie[j] as Dictionary
			var echange: bool = false
			if int(b.get("priorite", 0)) > int(a.get("priorite", 0)):
				echange = true
			elif int(b.get("priorite", 0)) == int(a.get("priorite", 0)) and str(b.get("nom", "")) < str(a.get("nom", "")):
				echange = true
			if echange:
				var tmp = sortie[i]
				sortie[i] = sortie[j]
				sortie[j] = tmp
			j += 1
		i += 1
	return sortie

func aide() -> Array:
	var methodes: Array = ["avancer(secondes: int) -> void", "compteur(nom: String, valeur: int, priorite: int = 0) -> Dictionary", "supprime(nom: String) -> Dictionary", "resume() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "glancekit", "version": "1.3", "classe": "GlanceKit", "fichiers": ["addons/mandelkrafter/ai/core/glance.gd", "tests/glance_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: GlanceKit = GlanceKit.new()
	var v1: Dictionary = k.compteur("taches", 5, 1)
	resultats.append({"nom": "compteur_ok", "ok": bool(v1.get("ok", false))})
	k.compteur("taches", 7, 1)
	var v2: Dictionary = k.resume()
	var entrees: Array = v2.get("resultat", {}).get("entrees", []) as Array
	resultats.append({"nom": "mise_a_jour", "ok": entrees.size() == 1 and int((entrees[0] as Dictionary).get("valeur", 0)) == 7})
	k.compteur("alertes", 2, 5)
	var v3: Dictionary = k.resume()
	var entrees3: Array = v3.get("resultat", {}).get("entrees", []) as Array
	resultats.append({"nom": "tri_priorite", "ok": str((entrees3[0] as Dictionary).get("nom", "")) == "alertes"})
	var p: GlanceKit = GlanceKit.new()
	var plein: bool = false
	for i in range(21):
		var v: Dictionary = p.compteur("c" + str(i), i)
		if i == 20 and not bool(v.get("ok", true)):
			plein = true
	resultats.append({"nom": "plafond", "ok": plein})
	k.avancer(30)
	k.compteur("taches", 8, 1)
	var v4: Dictionary = k.resume()
	var entrees4: Array = v4.get("resultat", {}).get("entrees", []) as Array
	var quand: int = 0
	for e in entrees4:
		if str((e as Dictionary).get("nom", "")) == "taches":
			quand = int((e as Dictionary).get("quand", 0))
	resultats.append({"nom": "horodatage", "ok": quand == 30})
	resultats.append({"nom": "nom_invalide", "ok": not bool(k.compteur("", 1).get("ok", true))})
	k.supprime("taches")
	resultats.append({"nom": "suppression", "ok": not bool(k.supprime("taches").get("ok", true)) and int(k.resume().get("resultat", {}).get("total", 9)) == 1})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour Glance (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/glance.gd").new()

func _verifier_compteur_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compteur("taches", 5, 1)
	return bool(v.get("ok", false))

func _verifier_mise_a_jour() -> bool:
	var r: Object = _fabriquer()
	r.compteur("taches", 5)
	r.compteur("taches", 7)
	var v: Dictionary = r.resume()
	var entrees: Array = v.get("resultat", {}).get("entrees", []) as Array
	return entrees.size() == 1 and int((entrees[0] as Dictionary).get("valeur", 0)) == 7

func _verifier_tri_priorite() -> bool:
	var r: Object = _fabriquer()
	r.compteur("taches", 5, 1)
	r.compteur("alertes", 2, 5)
	var v: Dictionary = r.resume()
	var entrees: Array = v.get("resultat", {}).get("entrees", []) as Array
	return str((entrees[0] as Dictionary).get("nom", "")) == "alertes"

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var dernier: Dictionary = {}
	for i in range(21):
		dernier = r.compteur("c" + str(i), i)
	return not bool(dernier.get("ok", true))

func _verifier_horodatage() -> bool:
	var r: Object = _fabriquer()
	r.compteur("taches", 5, 1)
	r.avancer(30)
	r.compteur("taches", 6, 1)
	var v: Dictionary = r.resume()
	var entrees: Array = v.get("resultat", {}).get("entrees", []) as Array
	return int((entrees[0] as Dictionary).get("quand", 0)) == 30

func _verifier_nom_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compteur("", 1)
	return not bool(v.get("ok", true))

func _verifier_suppression() -> bool:
	var r: Object = _fabriquer()
	r.compteur("taches", 5)
	r.supprime("taches")
	var v: Dictionary = r.resume()
	return int(v.get("resultat", {}).get("total", 9)) == 0

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["compteur_ok", _verifier_compteur_ok],
		["mise_a_jour", _verifier_mise_a_jour],
		["tri_priorite", _verifier_tri_priorite],
		["plafond", _verifier_plafond],
		["horodatage", _verifier_horodatage],
		["nom_invalide", _verifier_nom_invalide],
		["suppression", _verifier_suppression],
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
	print("glance_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/glance.gd" $core
Write-FileUtf8 "tests/glance_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/glance.gd", "tests/glance_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[GLANCEKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[GLANCEKIT] termine."
