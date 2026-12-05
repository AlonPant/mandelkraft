# ============================================================
# build_mandelkraft_snippetkit.ps1 - MONOLITHE SNIPPET v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : bibliotheque d extraits de code : snippets nommes avec
#        langage et contenu, recherche par mot cle (nom ou
#        contenu), suppression, snippet inconnu refuse, plafond
#        de snippets et de taille.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/snippet.gd    (Snippet, class_name SnippetKit)
#   - tests/snippet_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : snippet_ajoute, snippet_cherche
# Commande : /snippet
# Cles i18n : snippet.titre, snippet.extrait, snippet.cherche, snippet.supprime
# Ligne TOOL protocolkit/uidocs :
#   snippet_ajoute(nom, langage, contenu) -> enregistre un extrait
#   snippet_cherche(mot) -> extraits dont le nom ou le contenu contient le mot
# COMMANDS cmdkit : snippet_ajoute, snippet_cherche ; menu ui : Snippet
# BRANCHE DISPATCH (agentcorekit) :
#   var snippet_path: String = "res://addons/mandelkrafter/ai/core/snippet.gd"
#   if not ResourceLoader.exists(snippet_path):
#       snippet_path = ""
#   "snippet_ajoute": if snippet_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-snippetkit
# title: Mandelkraft - Snippet v1.4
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
		Write-Host "[SNIPPETKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[SNIPPETKIT] ecrit : $RelPath"
}

$core = @'
class_name SnippetKit
extends RefCounted

# Snippet : bibliotheque d extraits de code. Extraits nommes
# avec langage et contenu ; recherche par mot cle dans le nom
# ou le contenu ; suppression ; snippet inconnu refuse ;
# plafond de snippets et de taille.

const PLAFOND_SNIPPETS: int = 30
const PLAFOND_TAILLE: int = 1000

var _snippets: Dictionary = {}

func _init() -> void:
	pass

func ajoute(nom: String, langage: String, contenu: String) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if langage.length() < 1 or langage.length() > 15:
		return {"ok": false, "resultat": {}, "error": "langage invalide : " + langage}
	if contenu.length() < 1 or contenu.length() > PLAFOND_TAILLE:
		return {"ok": false, "resultat": {}, "error": "contenu invalide"}
	if not _snippets.has(nom) and _snippets.size() >= PLAFOND_SNIPPETS:
		return {"ok": false, "resultat": {}, "error": "plafond de snippets atteint"}
	_snippets[nom] = {"langage": langage, "contenu": contenu}
	return {"ok": true, "resultat": {"nom": nom}, "error": ""}

func lit(nom: String) -> Dictionary:
	if not _snippets.has(nom):
		return {"ok": false, "resultat": {}, "error": "snippet inconnu : " + nom}
	var s: Dictionary = _snippets[nom] as Dictionary
	return {"ok": true, "resultat": {"nom": nom, "langage": str(s.get("langage", "")), "contenu": str(s.get("contenu", ""))}, "error": ""}

func cherche(mot: String) -> Dictionary:
	if mot.length() < 1 or mot.length() > 30:
		return {"ok": false, "resultat": {}, "error": "mot invalide : " + mot}
	var trouves: Array = []
	for nom in _snippets.keys():
		var s: Dictionary = _snippets[nom] as Dictionary
		var contenu: String = str(s.get("contenu", ""))
		if str(nom).find(mot) >= 0 or contenu.find(mot) >= 0:
			trouves.append(str(nom))
	return {"ok": true, "resultat": {"mot": mot, "trouves": trouves}, "error": ""}

func supprime(nom: String) -> Dictionary:
	if not _snippets.has(nom):
		return {"ok": false, "resultat": {}, "error": "snippet inconnu : " + nom}
	_snippets.erase(nom)
	return {"ok": true, "resultat": {"nom": nom}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(nom: String, langage: String, contenu: String) -> Dictionary", "lit(nom: String) -> Dictionary", "cherche(mot: String) -> Dictionary", "supprime(nom: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "snippetkit", "version": "1.3", "classe": "SnippetKit", "fichiers": ["addons/mandelkrafter/ai/core/snippet.gd", "tests/snippet_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: SnippetKit = SnippetKit.new()
	k.ajoute("tri_bulles", "gdscript", "func tri_bulles(liste: Array) -> void:")
	resultats.append({"nom": "ajoute", "ok": bool(k.lit("tri_bulles").get("ok", false))})
	resultats.append({"nom": "lit", "ok": str(k.lit("tri_bulles").get("resultat", {}).get("langage", "")) == "gdscript"})
	k.ajoute("tri_rapide", "gdscript", "func tri_rapide(liste: Array) -> Array:")
	var c1: Dictionary = k.cherche("tri")
	resultats.append({"nom": "cherche_nom", "ok": (c1.get("resultat", {}).get("trouves", []) as Array).size() == 2})
	var c2: Dictionary = k.cherche("rapide")
	resultats.append({"nom": "cherche_contenu", "ok": (c2.get("resultat", {}).get("trouves", []) as Array).has("tri_rapide")})
	k.supprime("tri_bulles")
	resultats.append({"nom": "supprime", "ok": not bool(k.lit("tri_bulles").get("ok", true))})
	resultats.append({"nom": "inconnu", "ok": not bool(k.lit("fantome").get("ok", true))})
	var gros: SnippetKit = SnippetKit.new()
	var i: int = 0
	while i < 30:
		gros.ajoute("s" + str(i), "gdscript", "pass")
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.ajoute("de_trop", "gdscript", "pass").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour Snippet (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/snippet.gd").new()

func _verifier_ajoute() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("tri_bulles", "gdscript", "pass")
	return bool(v.get("ok", false))

func _verifier_lit() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("tri_bulles", "gdscript", "pass")
	var v: Dictionary = r.lit("tri_bulles")
	return str(v.get("resultat", {}).get("langage", "")) == "gdscript"

func _verifier_cherche_nom() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("tri_bulles", "gdscript", "pass")
	r.ajoute("tri_rapide", "gdscript", "pass")
	var v: Dictionary = r.cherche("tri")
	return (v.get("resultat", {}).get("trouves", []) as Array).size() == 2

func _verifier_cherche_contenu() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("extrait_a", "gdscript", "func tri_rapide(liste: Array) -> Array:")
	r.ajoute("extrait_b", "gdscript", "pass")
	var v: Dictionary = r.cherche("rapide")
	return (v.get("resultat", {}).get("trouves", []) as Array).has("extrait_a")

func _verifier_supprime() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("tri_bulles", "gdscript", "pass")
	r.supprime("tri_bulles")
	var v: Dictionary = r.lit("tri_bulles")
	return not bool(v.get("ok", true))

func _verifier_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("fantome")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 30:
		r.ajoute("s" + str(i), "gdscript", "pass")
		i += 1
	var v: Dictionary = r.ajoute("de_trop", "gdscript", "pass")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajoute", _verifier_ajoute],
		["lit", _verifier_lit],
		["cherche_nom", _verifier_cherche_nom],
		["cherche_contenu", _verifier_cherche_contenu],
		["supprime", _verifier_supprime],
		["inconnu", _verifier_inconnu],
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
	print("snippet_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/snippet.gd" $core
Write-FileUtf8 "tests/snippet_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/snippet.gd", "tests/snippet_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[SNIPPETKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[SNIPPETKIT] termine."
