# ============================================================
# build_mandelkraft_retrydiverskit.ps1 - MONOLITHE RETRYDIVERS v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : diversification des relances : a chaque relance, une
#        variation declaree (temperature croissante plafonnee,
#        graine deterministe, formulation alternee) pour eviter
#        de retomber sur la meme reponse, journal des essais.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/retry_divers.gd    (RetryDivers, class_name RetryDiversKit)
#   - tests/retry_divers_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : retrydivers_next, retrydivers_log
# Commande : /retrydivers
# Cles i18n : retrydivers.titre, retrydivers.next_ok, retrydivers.graine, retrydivers.journal
# Ligne TOOL protocolkit/uidocs :
#   retrydivers_next(cible) -> variation d'essai (temperature, graine, formulation)
#   retrydivers_log() -> journal des essais plafonne
# COMMANDS cmdkit : retrydivers_next, retrydivers_log ; menu ui : RetryDivers
# BRANCHE DISPATCH (agentcorekit) :
#   var retrydivers_path: String = "res://addons/mandelkrafter/ai/core/retry_divers.gd"
#   if not ResourceLoader.exists(retrydivers_path):
#       retrydivers_path = ""
#   "retrydivers_next": if retrydivers_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-retrydiverskit
# title: Mandelkraft - RetryDivers v1.4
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
		Write-Host "[RETRYDIVERSKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[RETRYDIVERSKIT] ecrit : $RelPath"
}

$core = @'
class_name RetryDiversKit
extends RefCounted

# RetryDivers : diversification des relances. A chaque essai sur
# une cible, une variation declaree : temperature croissante
# plafonnee, graine deterministe (generateur lineaire), formulation
# alternee. Journal des essais plafonne. Graine injectable.

const PLAFOND_JOURNAL: int = 100
const ESSAIS_MAX: int = 8
const TEMPERATURE_MAX: float = 2.0
const FORMULATIONS: Array = ["reformule", "synthetise", "exemples", "etapes"]

var _graine: int
var _essais: Dictionary = {}
var _journal: Array = []

func _init(graine: int = 1) -> void:
	_graine = graine

func _suivant() -> int:
	_graine = (_graine * 1103515245 + 12345) % 2147483648
	return _graine

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func next(cible: String) -> Dictionary:
	if not _est_nom_valide(cible):
		return {"ok": false, "resultat": {}, "error": "cible invalide"}
	var essai: int = int(_essais.get(cible, 0)) + 1
	if essai > ESSAIS_MAX:
		return {"ok": false, "resultat": {}, "error": "trop d'essais pour la cible : " + cible}
	_essais[cible] = essai
	var temperature: float = 0.7 + 0.1 * float(essai - 1)
	if temperature > TEMPERATURE_MAX:
		temperature = TEMPERATURE_MAX
	var graine: int = _suivant()
	var formulation: String = FORMULATIONS[(essai - 1) % FORMULATIONS.size()] as String
	_journal.append({"cible": cible, "essai": essai, "graine": graine})
	while _journal.size() > PLAFOND_JOURNAL:
		_journal.pop_front()
	return {"ok": true, "resultat": {"essai": essai, "temperature": temperature, "graine": graine, "formulation": formulation}, "error": ""}

func log() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["next(cible: String) -> Dictionary", "log() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "retrydiverskit", "version": "1.3", "classe": "RetryDiversKit", "fichiers": ["addons/mandelkrafter/ai/core/retry_divers.gd", "tests/retry_divers_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var a: RetryDiversKit = RetryDiversKit.new(7)
	var b: RetryDiversKit = RetryDiversKit.new(7)
	var v1: Dictionary = a.next("traduction")
	resultats.append({"nom": "next_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = a.next("cible invalide")
	resultats.append({"nom": "cible_invalide_refusee", "ok": not bool(v2.get("ok", true))})
	var w1: Dictionary = b.next("traduction")
	var w2: Dictionary = b.next("traduction")
	var v3: Dictionary = a.next("traduction")
	var g1: int = int(v3.get("resultat", {}).get("graine", 0))
	var g2: int = int(w2.get("resultat", {}).get("graine", 0))
	resultats.append({"nom": "determinisme", "ok": g1 == g2})
	var f1: String = (v1.get("resultat", {}).get("formulation", "") as String)
	var f2: String = (v3.get("resultat", {}).get("formulation", "") as String)
	resultats.append({"nom": "formulation_variee", "ok": f1 != f2})
	var dernier: Dictionary = a.next("traduction")
	var dernier_res: Dictionary = dernier.get("resultat", {}) as Dictionary
	resultats.append({"nom": "temperature_croissante", "ok": float(dernier_res.get("temperature", 0.0)) > 0.7})
	var c: RetryDiversKit = RetryDiversKit.new(7)
	var refuse: bool = false
	for i in range(10):
		var v: Dictionary = c.next("boucle")
		if i == ESSAIS_MAX and not bool(v.get("ok", false)):
			refuse = true
	resultats.append({"nom": "trop_essais_refuse", "ok": refuse})
	resultats.append({"nom": "journal_ok", "ok": int(a.log().get("resultat", {}).get("entrees", 0)) >= 3})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour RetryDivers (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/retry_divers.gd").new(7)

func _verifier_next_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.next("traduction")
	return bool(v.get("ok", false))

func _verifier_cible_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.next("cible invalide")
	return not bool(v.get("ok", true))

func _verifier_determinisme() -> bool:
	var a: Object = _fabriquer()
	var b: Object = _fabriquer()
	a.next("x")
	var v1: Dictionary = a.next("x")
	var v2: Dictionary = b.next("x")
	var v3: Dictionary = b.next("x")
	return int(v1.get("resultat", {}).get("graine", 0)) == int(v3.get("resultat", {}).get("graine", 0))

func _verifier_formulation_variee() -> bool:
	var r: Object = _fabriquer()
	var v1: Dictionary = r.next("x")
	var v2: Dictionary = r.next("x")
	return (v1.get("resultat", {}).get("formulation", "") as String) != (v2.get("resultat", {}).get("formulation", "") as String)

func _verifier_temperature_plafonnee() -> bool:
	var r: Object = _fabriquer()
	var max_t: float = 0.0
	for i in range(8):
		var v: Dictionary = r.next("x")
		max_t = float(v.get("resultat", {}).get("temperature", 0.0))
	return max_t <= 2.0

func _verifier_trop_essais() -> bool:
	var r: Object = _fabriquer()
	var dernier: Dictionary = {}
	for i in range(9):
		dernier = r.next("x")
	return not bool(dernier.get("ok", true))

func _verifier_journal() -> bool:
	var r: Object = _fabriquer()
	r.next("x")
	var v: Dictionary = r.log()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 1

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["next_ok", _verifier_next_ok],
		["cible_invalide", _verifier_cible_invalide],
		["determinisme", _verifier_determinisme],
		["formulation_variee", _verifier_formulation_variee],
		["temperature_plafonnee", _verifier_temperature_plafonnee],
		["trop_essais", _verifier_trop_essais],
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
	print("retrydivers_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/retry_divers.gd" $core
Write-FileUtf8 "tests/retry_divers_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/retry_divers.gd", "tests/retry_divers_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[RETRYDIVERSKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[RETRYDIVERSKIT] termine."
