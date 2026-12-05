# ============================================================
# build_mandelkraft_planbkit.ps1 - MONOLITHE PLANB v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : plans de secours : plan B declare par risque avec
#        declencheur decrit, etapes ordonnees, activation
#        journalisee, plafond de plans, historique plafonne.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/planb.gd           (PlanB, class_name PlanBKit)
#   - tests/planb_test.gd        (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : planb_add, planb_activate
# Commande : /planb
# Cles i18n : planb.titre, planb.add_ok, planb.active_ok, planb.journal
# Ligne TOOL protocolkit/uidocs :
#   planb_add(nom, declencheur, etapes) -> declare un plan de secours
#   planb_activate(nom) -> active le plan et journalise l activation
# COMMANDS cmdkit : planb_add, planb_activate ; menu ui : PlanB
# BRANCHE DISPATCH (agentcorekit) :
#   var planb_path: String = "res://addons/mandelkrafter/ai/core/planb.gd"
#   if not ResourceLoader.exists(planb_path):
#       planb_path = ""
#   "planb_add": if planb_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-planbkit
# title: Mandelkraft - PlanB v1.4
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
		Write-Host "[PLANBKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[PLANBKIT] ecrit : $RelPath"
}

$core = @'
class_name PlanBKit
extends RefCounted

# PlanB : plans de secours declares par risque. Chaque plan porte
# un declencheur (condition decrite), des etapes ordonnees et une
# activation journalisee. Plafonds stricts, horloge injectable.

const PLAFOND_PLANS: int = 32
const PLAFOND_JOURNAL: int = 100
const PLAFOND_ETAPES: int = 16

var _horloge: Object
var _plans: Dictionary = {}
var _journal: Array = []

func _init(horloge: Object = null) -> void:
	_horloge = horloge

func _maintenant() -> float:
	if _horloge != null and _horloge.has_method("maintenant"):
		return float(_horloge.call("maintenant"))
	return Time.get_unix_time_from_system()

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func add(nom: String, declencheur: String, etapes: Array) -> Dictionary:
	if not _est_nom_valide(nom):
		return {"ok": false, "resultat": {}, "error": "nom de plan invalide"}
	if _plans.size() >= PLAFOND_PLANS and not _plans.has(nom):
		return {"ok": false, "resultat": {}, "error": "plafond de plans atteint"}
	if declencheur.length() < 1 or declencheur.length() > 200:
		return {"ok": false, "resultat": {}, "error": "declencheur invalide"}
	if etapes.is_empty() or etapes.size() > PLAFOND_ETAPES:
		return {"ok": false, "resultat": {}, "error": "etapes invalides"}
	for e in etapes:
		if not (e is String):
			return {"ok": false, "resultat": {}, "error": "etape non textuelle"}
		var texte: String = e as String
		if texte.length() < 1 or texte.length() > 200:
			return {"ok": false, "resultat": {}, "error": "etape invalide"}
	_plans[nom] = {"declencheur": declencheur, "etapes": etapes, "actif": false, "activation": ""}
	return {"ok": true, "resultat": {"nom": nom, "etapes": etapes.size()}, "error": ""}

func activate(nom: String) -> Dictionary:
	if not _plans.has(nom):
		return {"ok": false, "resultat": {}, "error": "plan inconnu : " + nom}
	var plan: Dictionary = _plans[nom] as Dictionary
	if bool(plan.get("actif", true)):
		return {"ok": false, "resultat": {}, "error": "plan deja actif"}
	plan["actif"] = true
	plan["activation"] = str(_maintenant())
	_journal.append({"nom": nom, "activation": plan["activation"]})
	while _journal.size() > PLAFOND_JOURNAL:
		_journal.pop_front()
	return {"ok": true, "resultat": {"nom": nom, "activation": plan["activation"]}, "error": ""}

func actifs() -> Dictionary:
	var liste: Array = []
	for nom in _plans.keys():
		var plan: Dictionary = _plans[nom] as Dictionary
		if bool(plan.get("actif", false)):
			liste.append(nom)
	return {"ok": true, "resultat": {"actifs": liste, "total": liste.size()}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["add(nom: String, declencheur: String, etapes: Array) -> Dictionary", "activate(nom: String) -> Dictionary", "actifs() -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "planbkit", "version": "1.3", "classe": "PlanBKit", "fichiers": ["addons/mandelkrafter/ai/core/planb.gd", "tests/planb_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var horloge_factice: Object = _FabriqueHorloge.new(1000.0)
	var p: PlanBKit = PlanBKit.new(horloge_factice)
	var v1: Dictionary = p.add("plan_a", "tests rouges", ["revenir", "relancer"])
	resultats.append({"nom": "add_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = p.add("plan invalide", "c", ["x"])
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = p.add("plan_b", "c", [])
	resultats.append({"nom": "etapes_vides_refuse", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = p.activate("inconnu")
	resultats.append({"nom": "inconnu_refuse", "ok": not bool(v4.get("ok", true))})
	var v5: Dictionary = p.activate("plan_a")
	resultats.append({"nom": "activation_ok", "ok": bool(v5.get("ok", false))})
	var v6: Dictionary = p.activate("plan_a")
	resultats.append({"nom": "double_activation_refuse", "ok": not bool(v6.get("ok", true))})
	var a: Dictionary = p.actifs()
	var a_res: Dictionary = a.get("resultat", {}) as Dictionary
	resultats.append({"nom": "actifs_un", "ok": int(a_res.get("total", 0)) == 1})
	var j: Dictionary = p.journal()
	var j_res: Dictionary = j.get("resultat", {}) as Dictionary
	resultats.append({"nom": "journal_une_entree", "ok": int(j_res.get("entrees", 0)) == 1})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}

class _FabriqueHorloge:
	extends RefCounted
	var _t: float
	func _init(t: float) -> void:
		_t = t
	func maintenant() -> float:
		return _t
'@

$test = @'

extends SceneTree

# Harnais headless pour PlanB (8 tests). Sans class_name. Sans reseau.
class HorlogeFactice:
	extends RefCounted
	var _t: float
	func _init(t: float) -> void:
		_t = t
	func maintenant() -> float:
		return _t

func _fabriquer(maintenant: float) -> Object:
	return load("res://addons/mandelkrafter/ai/core/planb.gd").new(HorlogeFactice.new(maintenant))

func _verifier_add() -> bool:
	var p: Object = _fabriquer(1.0)
	var v: Dictionary = p.add("plan_a", "c", ["x"])
	return bool(v.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var p: Object = _fabriquer(1.0)
	var v: Dictionary = p.add("", "c", ["x"])
	return not bool(v.get("ok", true))

func _verifier_etapes_vides() -> bool:
	var p: Object = _fabriquer(1.0)
	var v: Dictionary = p.add("plan_a", "c", [])
	return not bool(v.get("ok", true))

func _verifier_inconnu() -> bool:
	var p: Object = _fabriquer(1.0)
	var v: Dictionary = p.activate("nulle_part")
	return not bool(v.get("ok", true))

func _verifier_activation() -> bool:
	var p: Object = _fabriquer(1.0)
	p.add("plan_a", "c", ["x"])
	var v: Dictionary = p.activate("plan_a")
	return bool(v.get("ok", false))

func _verifier_double_activation() -> bool:
	var p: Object = _fabriquer(1.0)
	p.add("plan_a", "c", ["x"])
	p.activate("plan_a")
	var v: Dictionary = p.activate("plan_a")
	return not bool(v.get("ok", true))

func _verifier_actifs() -> bool:
	var p: Object = _fabriquer(1.0)
	p.add("plan_a", "c", ["x"])
	p.activate("plan_a")
	var a: Dictionary = p.actifs()
	var res: Dictionary = a.get("resultat", {}) as Dictionary
	return int(res.get("total", 0)) == 1

func _verifier_self_test() -> bool:
	var p: Object = _fabriquer(1.0)
	var st: Dictionary = p.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["add", _verifier_add],
		["nom_invalide", _verifier_nom_invalide],
		["etapes_vides", _verifier_etapes_vides],
		["inconnu", _verifier_inconnu],
		["activation", _verifier_activation],
		["double_activation", _verifier_double_activation],
		["actifs", _verifier_actifs],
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
	print("planb_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/planb.gd" $core
Write-FileUtf8 "tests/planb_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/planb.gd", "tests/planb_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[PLANBKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[PLANBKIT] termine."
