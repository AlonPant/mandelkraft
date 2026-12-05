# ============================================================
# build_mandelkraft_difftextkit.ps1 - MONOLITHE DIFFTEXT v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : differ de textes ligne a ligne : lignes identiques,
#        ajoutees (dans b seulement), supprimees (dans a
#        seulement), resume du diff, texte vide refuse, plafond
#        de lignes.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/diff_text.gd    (DiffText, class_name DifftextKit)
#   - tests/diff_text_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : difftext_compare, difftext_resume
# Commande : /difftext
# Cles i18n : difftext.titre, difftext.diff, difftext.ajoute, difftext.supprime
# Ligne TOOL protocolkit/uidocs :
#   difftext_compare(a, b) -> lignes ajoutees et supprimees
#   difftext_resume(diff) -> resume d un diff
# COMMANDS cmdkit : difftext_compare, difftext_resume ; menu ui : DiffText
# BRANCHE DISPATCH (agentcorekit) :
#   var difftext_path: String = "res://addons/mandelkrafter/ai/core/diff_text.gd"
#   if not ResourceLoader.exists(difftext_path):
#       difftext_path = ""
#   "difftext_compare": if difftext_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-difftextkit
# title: Mandelkraft - DiffText v1.4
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
		Write-Host "[DIFFTEXTKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[DIFFTEXTKIT] ecrit : $RelPath"
}

$core = @'
class_name DifftextKit
extends RefCounted

# DiffText : differ de textes ligne a ligne. Les lignes communes
# sont conservees, les lignes de b absentes de a sont ajoutees,
# les lignes de a absentes de b sont supprimees. Resume du diff,
# texte vide refuse, plafond de lignes.

const PLAFOND_LIGNES: int = 500

func _init() -> void:
	pass

func _decoupe(texte: String) -> Array:
	var lignes: Array = []
	var courant: String = ""
	var i: int = 0
	while i < texte.length():
		var c: String = texte[i]
		if c == "\n":
			lignes.append(courant)
			courant = ""
		else:
			courant += c
		i += 1
	if courant.length() > 0:
		lignes.append(courant)
	return lignes

func compare(a: String, b: String) -> Dictionary:
	if a.length() == 0 or b.length() == 0:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	var la: Array = _decoupe(a)
	var lb: Array = _decoupe(b)
	if la.size() > PLAFOND_LIGNES or lb.size() > PLAFOND_LIGNES:
		return {"ok": false, "resultat": {}, "error": "plafond de lignes"}
	var ensemble_a: Dictionary = {}
	for l in la:
		ensemble_a[str(l)] = true
	var ensemble_b: Dictionary = {}
	for l in lb:
		ensemble_b[str(l)] = true
	var ajoutees: Array = []
	var supprimees: Array = []
	var communes: int = 0
	for l in lb:
		if ensemble_a.has(str(l)):
			communes += 1
		else:
			ajoutees.append(str(l))
	for l in la:
		if not ensemble_b.has(str(l)):
			supprimees.append(str(l))
	return {"ok": true, "resultat": {"ajoutees": ajoutees, "supprimees": supprimees, "communes": communes}, "error": ""}

func resume(diff: Dictionary) -> Dictionary:
	var ajoutees: int = (diff.get("ajoutees", []) as Array).size()
	var supprimees: int = (diff.get("supprimees", []) as Array).size()
	var verdict: String = "identique"
	if ajoutees > 0 and supprimees == 0:
		verdict = "ajout"
	elif supprimees > 0 and ajoutees == 0:
		verdict = "suppression"
	elif ajoutees > 0 and supprimees > 0:
		verdict = "mixte"
	return {"ok": true, "resultat": {"ajoutees": ajoutees, "supprimees": supprimees, "verdict": verdict}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["compare(a: String, b: String) -> Dictionary", "resume(diff: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "difftextkit", "version": "1.3", "classe": "DifftextKit", "fichiers": ["addons/mandelkrafter/ai/core/diff_text.gd", "tests/diff_text_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: DifftextKit = DifftextKit.new()
	var d1: Dictionary = k.compare("ligne1\nligne2", "ligne1\nligne2")
	resultats.append({"nom": "identiques", "ok": int(d1.get("resultat", {}).get("communes", 0)) == 2 and (d1.get("resultat", {}).get("ajoutees", []) as Array).size() == 0})
	var d2: Dictionary = k.compare("ligne1", "ligne1\nligne2")
	resultats.append({"nom": "ajoute", "ok": (d2.get("resultat", {}).get("ajoutees", []) as Array).has("ligne2") and (d2.get("resultat", {}).get("supprimees", []) as Array).size() == 0})
	var d3: Dictionary = k.compare("ligne1\nligne2", "ligne1")
	resultats.append({"nom": "supprime", "ok": (d3.get("resultat", {}).get("supprimees", []) as Array).has("ligne2")})
	var d4: Dictionary = k.compare("a\nb\nc", "a\nx\nc")
	resultats.append({"nom": "mixte", "ok": (d4.get("resultat", {}).get("ajoutees", []) as Array).has("x") and (d4.get("resultat", {}).get("supprimees", []) as Array).has("b")})
	resultats.append({"nom": "resume", "ok": str(k.resume(d4.get("resultat", {})).get("resultat", {}).get("verdict", "")) == "mixte"})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.compare("", "x").get("ok", true))})
	var gros_a: String = "l\n"
	var i: int = 0
	while i <= PLAFOND_LIGNES:
		gros_a += "x" + str(i) + "\n"
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(k.compare(gros_a, "y").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour DiffText (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/diff_text.gd").new()

func _verifier_identiques() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare("ligne1\nligne2", "ligne1\nligne2")
	return int(v.get("resultat", {}).get("communes", 0)) == 2

func _verifier_ajoute() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare("ligne1", "ligne1\nligne2")
	return (v.get("resultat", {}).get("ajoutees", []) as Array).has("ligne2")

func _verifier_supprime() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare("ligne1\nligne2", "ligne1")
	return (v.get("resultat", {}).get("supprimees", []) as Array).has("ligne2")

func _verifier_mixte() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare("a\nb\nc", "a\nx\nc")
	return (v.get("resultat", {}).get("ajoutees", []) as Array).has("x") and (v.get("resultat", {}).get("supprimees", []) as Array).has("b")

func _verifier_resume() -> bool:
	var r: Object = _fabriquer()
	var d: Dictionary = r.compare("a", "a\nb")
	var v: Dictionary = r.resume(d.get("resultat", {}))
	return str(v.get("resultat", {}).get("verdict", "")) == "ajout"

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare("", "x")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: String = "l\n"
	var i: int = 0
	while i <= 500:
		gros += "x" + str(i) + "\n"
		i += 1
	var v: Dictionary = r.compare(gros, "y")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["identiques", _verifier_identiques],
		["ajoute", _verifier_ajoute],
		["supprime", _verifier_supprime],
		["mixte", _verifier_mixte],
		["resume", _verifier_resume],
		["texte_vide", _verifier_texte_vide],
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
	print("difftext_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/diff_text.gd" $core
Write-FileUtf8 "tests/diff_text_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/diff_text.gd", "tests/diff_text_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[DIFFTEXTKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[DIFFTEXTKIT] termine."
