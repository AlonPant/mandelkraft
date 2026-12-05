# ============================================================
# build_mandelkraft_warmupkit.ps1 - MONOLITHE WARMUP v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : prechauffage memoire : chargement anticipe des donnees
#        chaudes au demarrage (index, preferences, dernieres
#        sessions), ordre de chauffe declare, plafond de temps
#        par etape.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/warmup.gd           (WarmUp, class_name WarmUpKit)
#   - tests/warmup_test.gd        (harnais headless SceneTree, 7 tests)
# TOOLs dispatch : warmup_run, warmup_plan
# Commande : /warmup
# Cles i18n : warmup.titre, warmup.run_ok, warmup.plan, warmup.plafond
# Ligne TOOL protocolkit/uidocs :
#   warmup_run(plafond_ms) -> execute le plan de chauffe
#   warmup_plan() -> affiche l'ordre de chauffe declare
# COMMANDS cmdkit : warmup_run, warmup_plan ; menu ui : WarmUp
# BRANCHE DISPATCH (agentcorekit) :
#   var warmup_path: String = "res://addons/mandelkrafter/ai/core/warmup.gd"
#   if not ResourceLoader.exists(warmup_path):
#       warmup_path = ""
#   "warmup_run": if warmup_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-warmupkit
# title: Mandelkraft - WarmUp v1.4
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
		Write-Host "[WARMUPKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[WARMUPKIT] ecrit : $RelPath"
}

$core = @'
class_name WarmUpKit
extends RefCounted

# WarmUp : prechauffage memoire au demarrage.
# Etapes declarees avec un ordre et un budget de temps par etape.
# Chaque etape est une fonction enregistree par l appelant (Callable).
# Jamais d attente active : l horloge est injectee ou passee en parametre.

const PLAFOND_ETAPES: int = 32
const PLAFOND_BUDGET_MS: int = 60000
const PLAFOND_HISTORIQUE: int = 20

var _horloge: Object
var _etapes: Array = []
var _fonctions: Dictionary = {}
var _historique: Array = []

func _init(horloge: Object = null) -> void:
	_horloge = horloge

func _temps_ms() -> int:
	if _horloge != null and _horloge.has_method("temps_ms"):
		return int(_horloge.call("temps_ms"))
	return Time.get_ticks_msec()

func declare_etape(nom: String, priorite: int, budget_ms: int, fonction: Callable) -> Dictionary:
	if nom.length() < 1 or nom.length() > 32:
		return {"ok": false, "resultat": {}, "error": "nom d etape invalide"}
	if _etapes.size() >= PLAFOND_ETAPES:
		return {"ok": false, "resultat": {}, "error": "plafond d etapes atteint"}
	if budget_ms < 1 or budget_ms > PLAFOND_BUDGET_MS:
		return {"ok": false, "resultat": {}, "error": "budget hors bornes"}
	if not _fonctions.has(nom):
		_etapes.append({"nom": nom, "priorite": priorite, "budget_ms": budget_ms})
	_fonctions[nom] = fonction
	_trier_etapes()
	return {"ok": true, "resultat": {"nom": nom, "priorite": priorite, "budget_ms": budget_ms}, "error": ""}

func _trier_etapes() -> void:
	var copie: Array = []
	for e in _etapes:
		copie.append(e)
	copie.sort_custom(Callable(self, "_comparer_etapes"))
	_etapes = copie

func _comparer_etapes(a: Dictionary, b: Dictionary) -> bool:
	var pa: int = int(a.get("priorite", 0))
	var pb: int = int(b.get("priorite", 0))
	if pa != pb:
		return pa < pb
	return str(a.get("nom", "")) < str(b.get("nom", ""))

func plan() -> Dictionary:
	var lignes: Array = []
	for e in _etapes:
		lignes.append({"nom": e.get("nom", ""), "priorite": int(e.get("priorite", 0)), "budget_ms": int(e.get("budget_ms", 0))})
	return {"ok": true, "resultat": {"etapes": lignes, "total": lignes.size()}, "error": ""}

func run(plafond_total_ms: int = PLAFOND_BUDGET_MS) -> Dictionary:
	if plafond_total_ms < 1 or plafond_total_ms > PLAFOND_BUDGET_MS:
		return {"ok": false, "resultat": {}, "error": "plafond total hors bornes"}
	var debut_total: int = _temps_ms()
	var rapport: Array = []
	var faites: int = 0
	var sautees: int = 0
	for e in _etapes:
		var nom: String = str(e.get("nom", ""))
		var budget: int = int(e.get("budget_ms", 0))
		if (int(_temps_ms()) - debut_total) >= plafond_total_ms:
			sautees += 1
			rapport.append({"nom": nom, "fait": false, "motif": "plafond total atteint", "duree_ms": 0})
			continue
		var debut: int = _temps_ms()
		var ok_etape: bool = false
		var fonction: Callable = _fonctions.get(nom, Callable()) as Callable
		if fonction.is_valid():
			var retour: Variant = fonction.call()
			ok_etape = bool(retour)
		var duree: int = int(_temps_ms()) - debut
		var motif: String = ""
		if duree > budget:
			motif = "budget d etape depasse"
		if not ok_etape:
			motif = "etape en echec"
		rapport.append({"nom": nom, "fait": ok_etape, "motif": motif, "duree_ms": duree})
		if ok_etape:
			faites += 1
	_historique.append({"horodatage": str(_temps_ms()), "faites": faites, "sautees": sautees})
	while _historique.size() > PLAFOND_HISTORIQUE:
		_historique.pop_front()
	return {"ok": true, "resultat": {"faites": faites, "sautees": sautees, "rapport": rapport, "duree_totale_ms": int(_temps_ms()) - debut_total}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["declare_etape(nom: String, priorite: int, budget_ms: int, fonction: Callable) -> Dictionary", "plan() -> Dictionary", "run(plafond_total_ms: int = PLAFOND_BUDGET_MS) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "warmupkit", "version": "1.3", "classe": "WarmUpKit", "fichiers": ["addons/mandelkrafter/ai/core/warmup.gd", "tests/warmup_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var w: WarmUpKit = WarmUpKit.new()
	var r1: Dictionary = w.declare_etape("index", 1, 100, Callable(self, "_faux_chargement"))
	resultats.append({"nom": "declare_ok", "ok": bool(r1.get("ok", false))})
	var r1b: Dictionary = w.declare_etape("index", 5, 100, Callable(self, "_faux_chargement"))
	resultats.append({"nom": "redeclare_sans_doublon", "ok": bool(r1b.get("ok", false)) and (w.plan().get("resultat", {}) as Dictionary).get("etapes", []).size() == 1})
	var r2: Dictionary = w.declare_etape("prefs", 2, 100, Callable(self, "_faux_chargement"))
	var r3: Dictionary = w.declare_etape("sessions", 3, 100, Callable(self, "_faux_echec"))
	var plan_v: Dictionary = w.plan()
	var plan_res: Dictionary = plan_v.get("resultat", {}) as Dictionary
	resultats.append({"nom": "plan_ordonne", "ok": (plan_res.get("etapes", []) as Array).size() == 3 and str(((plan_res.get("etapes", []) as Array)[0] as Dictionary).get("nom", "")) == "index"})
	var run_v: Dictionary = w.run(5000)
	var run_res: Dictionary = run_v.get("resultat", {}) as Dictionary
	resultats.append({"nom": "run_deux_faites", "ok": int(run_res.get("faites", 0)) == 2})
	var rapport: Array = run_res.get("rapport", []) as Array
	var derniere: Dictionary = rapport[2] as Dictionary
	resultats.append({"nom": "echec_signale", "ok": not bool(derniere.get("fait", true))})
	var w2: WarmUpKit = WarmUpKit.new()
	var r4: Dictionary = w2.declare_etape("x", 1, 0, Callable(self, "_faux_chargement"))
	resultats.append({"nom": "budget_invalide_refuse", "ok": not bool(r4.get("ok", true))})
	var r5: Dictionary = w2.run(0)
	resultats.append({"nom": "plafond_total_refuse", "ok": not bool(r5.get("ok", true))})
	var st: Dictionary = w.self_test_interne()
	resultats.append({"nom": "st_interne", "ok": bool(st.get("ok", false))})
	var tout_ok: bool = true
	for r in resultats:
		if not bool((r as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}

func self_test_interne() -> Dictionary:
	var w: WarmUpKit = WarmUpKit.new()
	var r: Dictionary = w.declare_etape("solo", 1, 50, Callable(self, "_faux_chargement"))
	var run_v: Dictionary = w.run(1000)
	var run_res: Dictionary = run_v.get("resultat", {}) as Dictionary
	return {"ok": bool(r.get("ok", false)) and int(run_res.get("faites", 0)) == 1, "resultat": {}, "error": ""}

func _faux_chargement() -> bool:
	return true

func _faux_echec() -> bool:
	return false
'@

$test = @'
extends SceneTree

# Harnais headless pour WarmUp (8 tests). Sans class_name. Sans reseau.

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/warmup.gd").new()

func _verifier_declare() -> bool:
	var w: Object = _fabriquer()
	var r: Dictionary = w.declare_etape("index", 1, 100, Callable(self, "_ok"))
	return bool(r.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var w: Object = _fabriquer()
	var r: Dictionary = w.declare_etape("", 1, 100, Callable(self, "_ok"))
	return not bool(r.get("ok", true))

func _verifier_ordre() -> bool:
	var w: Object = _fabriquer()
	w.declare_etape("c", 3, 100, Callable(self, "_ok"))
	w.declare_etape("a", 1, 100, Callable(self, "_ok"))
	w.declare_etape("b", 2, 100, Callable(self, "_ok"))
	var p: Dictionary = w.plan()
	var etapes: Array = (p.get("resultat", {}) as Dictionary).get("etapes", []) as Array
	return str((etapes[0] as Dictionary).get("nom", "")) == "a" and str((etapes[2] as Dictionary).get("nom", "")) == "c"

func _verifier_run() -> bool:
	var w: Object = _fabriquer()
	w.declare_etape("a", 1, 100, Callable(self, "_ok"))
	w.declare_etape("b", 2, 100, Callable(self, "_ko"))
	var r: Dictionary = w.run(5000)
	var res: Dictionary = r.get("resultat", {}) as Dictionary
	return int(res.get("faites", 0)) == 1 and int(res.get("sautees", 1)) == 0

func _verifier_budget_invalide() -> bool:
	var w: Object = _fabriquer()
	var r: Dictionary = w.declare_etape("x", 1, 99999999, Callable(self, "_ok"))
	return not bool(r.get("ok", true))

func _verifier_plafond_total() -> bool:
	var w: Object = _fabriquer()
	var r: Dictionary = w.run(-1)
	return not bool(r.get("ok", true))

func _verifier_redeclaration() -> bool:
	var w: Object = _fabriquer()
	w.declare_etape("index", 1, 100, Callable(self, "_ok"))
	var r: Dictionary = w.declare_etape("index", 5, 100, Callable(self, "_ko"))
	var p: Dictionary = w.plan()
	var etapes: Array = (p.get("resultat", {}) as Dictionary).get("etapes", []) as Array
	return bool(r.get("ok", false)) and etapes.size() == 1 and int((etapes[0] as Dictionary).get("priorite", 0)) == 5

func _verifier_self_test() -> bool:
	var w: Object = _fabriquer()
	var st: Dictionary = w.self_test()
	return bool(st.get("ok", false))

func _ok() -> bool:
	return true

func _ko() -> bool:
	return false

func _initialize() -> void:
	var tests: Array = [
		["declare", _verifier_declare],
		["nom_invalide", _verifier_nom_invalide],
		["ordre", _verifier_ordre],
		["run", _verifier_run],
		["budget_invalide", _verifier_budget_invalide],
		["plafond_total", _verifier_plafond_total],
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
	print("warmup_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/warmup.gd" $core
Write-FileUtf8 "tests/warmup_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/warmup.gd", "tests/warmup_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[WARMUPKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[WARMUPKIT] termine."
