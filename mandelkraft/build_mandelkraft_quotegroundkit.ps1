# ============================================================
# build_mandelkraft_quotegroundkit.ps1 - MONOLITHE QUOTEGROUND v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : ancrage aux sources locales : chaque affirmation cle
#        doit citer une source du projet (fichier, ligne),
#        verification d'existence des citations, rapport de
#        couverture plafonne.
# Fichiers generes :
#   - addons/mandelkrafter/ai/tools/quote_ground.gd   (QuoteGround, class_name QuoteGroundKit)
#   - tests/quote_ground_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : quoteground_check, quoteground_report
# Commande : /quotes
# Cles i18n : quoteground.titre, quoteground.cite_ok, quoteground.source_inconnue, quoteground.couverture
# Ligne TOOL protocolkit/uidocs :
#   quoteground_check(affirmation, fichier, ligne) -> verifie la citation
#   quoteground_report() -> couverture des affirmations controlees
# COMMANDS cmdkit : quoteground_check, quoteground_report ; menu ui : QuoteGround
# BRANCHE DISPATCH (agentcorekit) :
#   var quoteground_path: String = "res://addons/mandelkrafter/ai/tools/quote_ground.gd"
#   if not ResourceLoader.exists(quoteground_path):
#       quoteground_path = ""
#   "quoteground_check": if quoteground_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-quotegroundkit
# title: Mandelkraft - QuoteGround v1.4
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
		Write-Host "[QUOTEGROUNDKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[QUOTEGROUNDKIT] ecrit : $RelPath"
}

$core = @'
class_name QuoteGroundKit
extends RefCounted

# QuoteGround : ancrage aux sources locales. Les sources du
# projet sont declarees (fichier, nombre de lignes) ; chaque
# affirmation cle doit citer une source existante a une ligne
# valide. Rapport de couverture plafonne.

const PLAFOND_SOURCES: int = 64
const PLAFOND_CITATIONS: int = 256

var _sources: Dictionary = {}
var _citations: Array = []

func declare_source(fichier: String, lignes: int) -> Dictionary:
	if fichier.length() < 1 or fichier.length() > 128:
		return {"ok": false, "resultat": {}, "error": "fichier invalide"}
	if lignes < 1 or lignes > 100000:
		return {"ok": false, "resultat": {}, "error": "nombre de lignes hors bornes"}
	if _sources.size() >= PLAFOND_SOURCES and not _sources.has(fichier):
		return {"ok": false, "resultat": {}, "error": "plafond de sources atteint"}
	_sources[fichier] = lignes
	return {"ok": true, "resultat": {"fichier": fichier, "lignes": lignes}, "error": ""}

func check(affirmation: String, fichier: String, ligne: int) -> Dictionary:
	if affirmation.length() < 1 or affirmation.length() > 200:
		return {"ok": false, "resultat": {}, "error": "affirmation invalide"}
	var cite: bool = false
	var motif: String = ""
	if not _sources.has(fichier):
		motif = "source inconnue : " + fichier
	elif ligne < 1 or ligne > int(_sources[fichier]):
		motif = "ligne hors fichier"
	else:
		cite = true
	if _citations.size() < PLAFOND_CITATIONS:
		_citations.append({"affirmation": affirmation, "fichier": fichier, "ligne": ligne, "cite": cite})
	return {"ok": true, "resultat": {"cite": cite, "motif": motif}, "error": ""}

func report() -> Dictionary:
	var citees: int = 0
	for c in _citations:
		if bool((c as Dictionary).get("cite", false)):
			citees += 1
	var total: int = _citations.size()
	var couverture: float = 0.0
	if total > 0:
		couverture = float(citees) / float(total)
	return {"ok": true, "resultat": {"total": total, "citees": citees, "couverture": couverture}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["declare_source(fichier: String, lignes: int) -> Dictionary", "check(affirmation: String, fichier: String, ligne: int) -> Dictionary", "report() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "quotegroundkit", "version": "1.3", "classe": "QuoteGroundKit", "fichiers": ["addons/mandelkrafter/ai/tools/quote_ground.gd", "tests/quote_ground_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var q: QuoteGroundKit = QuoteGroundKit.new()
	var v1: Dictionary = q.declare_source("addons/mandelkrafter/ai/core/x.gd", 120)
	resultats.append({"nom": "declare_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = q.declare_source("", 10)
	resultats.append({"nom": "fichier_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = q.check("la classe existe", "autre.gd", 10)
	var v3_res: Dictionary = v3.get("resultat", {}) as Dictionary
	resultats.append({"nom": "source_inconnue", "ok": not bool(v3_res.get("cite", true))})
	var v4: Dictionary = q.check("la classe existe", "addons/mandelkrafter/ai/core/x.gd", 999)
	var v4_res: Dictionary = v4.get("resultat", {}) as Dictionary
	resultats.append({"nom": "ligne_hors_fichier", "ok": not bool(v4_res.get("cite", true))})
	var v5: Dictionary = q.check("la classe existe", "addons/mandelkrafter/ai/core/x.gd", 42)
	var v5_res: Dictionary = v5.get("resultat", {}) as Dictionary
	resultats.append({"nom": "citation_ok", "ok": bool(v5_res.get("cite", false))})
	var r: Dictionary = q.report()
	var r_res: Dictionary = r.get("resultat", {}) as Dictionary
	resultats.append({"nom": "report_couverture", "ok": int(r_res.get("total", 0)) == 3 and int(r_res.get("citees", 0)) == 1})
	q.declare_source("tests/x_test.gd", 30)
	var v6: Dictionary = q.check("le harnais passe", "tests/x_test.gd", 1)
	var v6_res: Dictionary = v6.get("resultat", {}) as Dictionary
	resultats.append({"nom": "deux_sources", "ok": bool(v6_res.get("cite", false))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour QuoteGround (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/tools/quote_ground.gd").new()

func _verifier_declare_ok() -> bool:
	var q: Object = _fabriquer()
	var v: Dictionary = q.declare_source("addons/mandelkrafter/ai/core/x.gd", 100)
	return bool(v.get("ok", false))

func _verifier_source_inconnue() -> bool:
	var q: Object = _fabriquer()
	var v: Dictionary = q.check("affirmation", "nulle_part.gd", 1)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return not bool(res.get("cite", true))

func _verifier_ligne_hors() -> bool:
	var q: Object = _fabriquer()
	q.declare_source("addons/mandelkrafter/ai/core/x.gd", 10)
	var v: Dictionary = q.check("affirmation", "addons/mandelkrafter/ai/core/x.gd", 11)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return not bool(res.get("cite", true))

func _verifier_citation_ok() -> bool:
	var q: Object = _fabriquer()
	q.declare_source("addons/mandelkrafter/ai/core/x.gd", 10)
	var v: Dictionary = q.check("affirmation", "addons/mandelkrafter/ai/core/x.gd", 5)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(res.get("cite", false))

func _verifier_affirmation_vide() -> bool:
	var q: Object = _fabriquer()
	var v: Dictionary = q.check("", "addons/mandelkrafter/ai/core/x.gd", 1)
	return not bool(v.get("ok", true))

func _verifier_report_couverture() -> bool:
	var q: Object = _fabriquer()
	q.declare_source("a.gd", 10)
	q.check("un", "a.gd", 1)
	q.check("deux", "a.gd", 999)
	var r: Dictionary = q.report()
	var res: Dictionary = r.get("resultat", {}) as Dictionary
	return int(res.get("total", 0)) == 2 and int(res.get("citees", 0)) == 1

func _verifier_deux_sources() -> bool:
	var q: Object = _fabriquer()
	q.declare_source("a.gd", 10)
	q.declare_source("b.gd", 10)
	var v1: Dictionary = q.check("un", "a.gd", 1)
	var v2: Dictionary = q.check("deux", "b.gd", 2)
	var r1: Dictionary = v1.get("resultat", {}) as Dictionary
	var r2: Dictionary = v2.get("resultat", {}) as Dictionary
	return bool(r1.get("cite", false)) and bool(r2.get("cite", false))

func _verifier_self_test() -> bool:
	var q: Object = _fabriquer()
	var st: Dictionary = q.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["declare_ok", _verifier_declare_ok],
		["source_inconnue", _verifier_source_inconnue],
		["ligne_hors", _verifier_ligne_hors],
		["citation_ok", _verifier_citation_ok],
		["affirmation_vide", _verifier_affirmation_vide],
		["report_couverture", _verifier_report_couverture],
		["deux_sources", _verifier_deux_sources],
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
	print("quoteground_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/quote_ground.gd" $core
Write-FileUtf8 "tests/quote_ground_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/tools/quote_ground.gd", "tests/quote_ground_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[QUOTEGROUNDKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[QUOTEGROUNDKIT] termine."
