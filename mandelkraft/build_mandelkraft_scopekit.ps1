# ============================================================
# build_mandelkraft_scopekit.ps1 - MONOLITHE SCOPE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : ajustement de perimetre : declaration de ce qui est dans
#        et hors perimetre d'un objectif (prefixes de chemins),
#        detection de debordement, refus motive, journal des
#        ajustements plafonne.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/scope.gd           (Scope, class_name ScopeKit)
#   - tests/scope_test.gd        (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : scope_set, scope_check
# Commande : /scope
# Cles i18n : scope.titre, scope.set_ok, scope.autorise, scope.refuse
# Ligne TOOL protocolkit/uidocs :
#   scope_set(dans, hors) -> declare les prefixes dans et hors perimetre
#   scope_check(chemin) -> verdict d'autorisation motive pour un chemin
# COMMANDS cmdkit : scope_set, scope_check ; menu ui : Scope
# BRANCHE DISPATCH (agentcorekit) :
#   var scope_path: String = "res://addons/mandelkrafter/ai/core/scope.gd"
#   if not ResourceLoader.exists(scope_path):
#       scope_path = ""
#   "scope_set": if scope_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-scopekit
# title: Mandelkraft - Scope v1.4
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
		Write-Host "[SCOPEKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[SCOPEKIT] ecrit : $RelPath"
}

$core = @'
class_name ScopeKit
extends RefCounted

# Scope : perimetre declare. Deux listes de prefixes (dans le
# perimetre, hors perimetre) ; un chemin est autorise s'il tombe
# sous un prefixe "dans" et sous aucun prefixe "hors" ; tout
# chemin non declare est refuse avec motif. Journal des
# ajustements plafonne, horloge injectable.

const PLAFOND_PREFIXES: int = 32
const PLAFOND_JOURNAL: int = 100

var _horloge: Object
var _dans: Array = []
var _hors: Array = []
var _journal: Array = []

func _init(horloge: Object = null) -> void:
	_horloge = horloge

func _maintenant() -> float:
	if _horloge != null and _horloge.has_method("maintenant"):
		return float(_horloge.call("maintenant"))
	return Time.get_unix_time_from_system()

func _prefixes_valides(liste: Array) -> bool:
	if liste.size() > PLAFOND_PREFIXES:
		return false
	for e in liste:
		if not (e is String):
			return false
		var prefixe: String = e as String
		if prefixe.length() < 1 or prefixe.length() > 64:
			return false
	return true

func definir(dans: Array, hors: Array) -> Dictionary:
	if not _prefixes_valides(dans) or not _prefixes_valides(hors):
		return {"ok": false, "resultat": {}, "error": "prefixes invalides"}
	_dans = dans
	_hors = hors
	_journal.append({"dans": dans.size(), "hors": hors.size(), "horodatage": str(_maintenant())})
	while _journal.size() > PLAFOND_JOURNAL:
		_journal.pop_front()
	return {"ok": true, "resultat": {"dans": dans.size(), "hors": hors.size()}, "error": ""}

func _correspond(liste: Array, chemin: String) -> bool:
	for p in liste:
		var prefixe: String = p as String
		if chemin.begins_with(prefixe):
			return true
	return false

func check(chemin: String) -> Dictionary:
	if chemin.length() < 1 or chemin.length() > 256:
		return {"ok": false, "resultat": {}, "error": "chemin invalide"}
	if _correspond(_hors, chemin):
		return {"ok": true, "resultat": {"autorise": false, "motif": "hors perimetre declare"}, "error": ""}
	if _correspond(_dans, chemin):
		return {"ok": true, "resultat": {"autorise": true, "motif": "dans le perimetre"}, "error": ""}
	return {"ok": true, "resultat": {"autorise": false, "motif": "non declare dans le perimetre"}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["set(dans: Array, hors: Array) -> Dictionary", "check(chemin: String) -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "scopekit", "version": "1.3", "classe": "ScopeKit", "fichiers": ["addons/mandelkrafter/ai/core/scope.gd", "tests/scope_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var horloge_factice: Object = _FabriqueHorloge.new(1000.0)
	var s: ScopeKit = ScopeKit.new(horloge_factice)
	var v1: Dictionary = s.definir(["res://addons/mandelkrafter/"], ["res://addons/mandelkrafter/tmp/"])
	resultats.append({"nom": "set_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = s.definir([""], [])
	resultats.append({"nom": "prefixe_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = s.definir(["res://addons/mandelkrafter/"], [])
	var c1: Dictionary = s.check("res://addons/mandelkrafter/ai/core/x.gd")
	var c1_res: Dictionary = c1.get("resultat", {}) as Dictionary
	resultats.append({"nom": "dans_autorise", "ok": bool(v3.get("ok", false)) and bool(c1_res.get("autorise", false))})
	var c2: Dictionary = s.check("res://addons/mandelkrafter/tmp/junk.txt")
	var c2_res: Dictionary = c2.get("resultat", {}) as Dictionary
	resultats.append({"nom": "hors_refuse", "ok": not bool(c2_res.get("autorise", true))})
	var c3: Dictionary = s.check("res://autres/monde.gd")
	var c3_res: Dictionary = c3.get("resultat", {}) as Dictionary
	resultats.append({"nom": "non_declare_refuse", "ok": not bool(c3_res.get("autorise", true))})
	var c4: Dictionary = s.check("")
	resultats.append({"nom": "chemin_vide_refuse", "ok": not bool(c4.get("ok", true))})
	var j: Dictionary = s.journal()
	var j_res: Dictionary = j.get("resultat", {}) as Dictionary
	resultats.append({"nom": "journal_ajustements", "ok": int(j_res.get("entrees", 0)) == 2})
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

# Harnais headless pour Scope (8 tests). Sans class_name. Sans reseau.
class HorlogeFactice:
	extends RefCounted
	var _t: float
	func _init(t: float) -> void:
		_t = t
	func maintenant() -> float:
		return _t

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/scope.gd").new(HorlogeFactice.new(1.0))

func _verifier_set_ok() -> bool:
	var s: Object = _fabriquer()
	var v: Dictionary = s.definir(["res://projet/"], [])
	return bool(v.get("ok", false))

func _verifier_prefixe_invalide() -> bool:
	var s: Object = _fabriquer()
	var v: Dictionary = s.definir([""], [])
	return not bool(v.get("ok", true))

func _verifier_dans_autorise() -> bool:
	var s: Object = _fabriquer()
	s.definir(["res://projet/"], [])
	var c: Dictionary = s.check("res://projet/ai/x.gd")
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	return bool(res.get("autorise", false))

func _verifier_hors_refuse() -> bool:
	var s: Object = _fabriquer()
	s.definir(["res://projet/"], ["res://projet/tmp/"])
	var c: Dictionary = s.check("res://projet/tmp/junk.txt")
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	return not bool(res.get("autorise", true))

func _verifier_non_declare() -> bool:
	var s: Object = _fabriquer()
	s.definir(["res://projet/"], [])
	var c: Dictionary = s.check("res://autre/x.gd")
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	return not bool(res.get("autorise", true))

func _verifier_chemin_vide() -> bool:
	var s: Object = _fabriquer()
	var c: Dictionary = s.check("")
	return not bool(c.get("ok", true))

func _verifier_journal() -> bool:
	var s: Object = _fabriquer()
	s.definir(["a/"], [])
	s.definir(["b/"], [])
	var j: Dictionary = s.journal()
	var res: Dictionary = j.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 2

func _verifier_self_test() -> bool:
	var s: Object = _fabriquer()
	var st: Dictionary = s.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["set_ok", _verifier_set_ok],
		["prefixe_invalide", _verifier_prefixe_invalide],
		["dans_autorise", _verifier_dans_autorise],
		["hors_refuse", _verifier_hors_refuse],
		["non_declare", _verifier_non_declare],
		["chemin_vide", _verifier_chemin_vide],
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
	print("scope_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/scope.gd" $core
Write-FileUtf8 "tests/scope_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/scope.gd", "tests/scope_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[SCOPEKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[SCOPEKIT] termine."
