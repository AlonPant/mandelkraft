# ============================================================
# build_mandelkraft_memquotakit.ps1 - MONOLITHE MEMQUOTA v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : quotas memoire par domaine (agent, ui, tests, index) :
#        budgets declares, depassement refuse ou degrade,
#        rapport de consommation par domaine.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/mem_quota.gd        (MemQuota, class_name MemQuotaKit)
#   - tests/memquota_test.gd      (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : memquota_set, memquota_status
# Commande : /memquota
# Cles i18n : memquota.titre, memquota.set_ok, memquota.status, memquota.refuse
# Ligne TOOL protocolkit/uidocs :
#   memquota_set(domaine, budget, mode) -> fixe le budget d'un domaine
#   memquota_status() -> rapport de consommation par domaine
# COMMANDS cmdkit : memquota_set, memquota_status ; menu ui : MemQuota
# BRANCHE DISPATCH (agentcorekit) :
#   var memquota_path: String = "res://addons/mandelkrafter/ai/core/mem_quota.gd"
#   if not ResourceLoader.exists(memquota_path):
#       memquota_path = ""
#   "memquota_set": if memquota_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-memquotakit
# title: Mandelkraft - MemQuota v1.4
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
		Write-Host "[MEMQUOTAKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[MEMQUOTAKIT] ecrit : $RelPath"
}

$core = @'
class_name MemQuotaKit
extends RefCounted

# MemQuota : quotas memoire par domaine (agent, ui, tests, index).
# Budget declares en unites abstraites (octets ou entrees, au choix de l appelant).
# Depassement : REFUSER (ok=false) ou DEGRADER (ok=true, degrade=true, montant tronque).

const CHEMIN_STORE: String = "user://ia/mem_quota.json"
const PLAFOND_DOMAINES: int = 16
const PLAFOND_BUDGET: int = 1000000000
const PLAFOND_JOURNAL: int = 100
const PLAFOND_MONTANT: int = 1000000000

enum ModeQuota { REFUSER, DEGRADER }

var _horloge: Object
var _budgets: Dictionary = {}
var _consommation: Dictionary = {}
var _journal: Array = []

func _init(horloge: Object = null) -> void:
	_horloge = horloge

func _horodatage() -> String:
	if _horloge != null and _horloge.has_method("maintenant"):
		return str(_horloge.call("maintenant"))
	return str(Time.get_unix_time_from_system())

func _est_domaine_valide(domaine: String) -> bool:
	if domaine.length() < 1 or domaine.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-z_]+$")
	return regex.search(domaine) != null

func set_quota(domaine: String, budget: int, mode: int = ModeQuota.REFUSER) -> Dictionary:
	if not _est_domaine_valide(domaine):
		return {"ok": false, "resultat": {}, "error": "domaine invalide : " + domaine}
	if _budgets.size() >= PLAFOND_DOMAINES and not _budgets.has(domaine):
		return {"ok": false, "resultat": {}, "error": "plafond de domaines atteint"}
	if budget < 0 or budget > PLAFOND_BUDGET:
		return {"ok": false, "resultat": {}, "error": "budget hors bornes"}
	if mode != ModeQuota.REFUSER and mode != ModeQuota.DEGRADER:
		return {"ok": false, "resultat": {}, "error": "mode invalide"}
	_budgets[domaine] = {"budget": budget, "mode": mode}
	if not _consommation.has(domaine):
		_consommation[domaine] = 0
	var ok_sauvegarde: bool = _sauvegarder()
	return {"ok": true, "resultat": {"domaine": domaine, "budget": budget, "sauvegarde": ok_sauvegarde}, "error": ""}

func can_accept(domaine: String, montant: int) -> Dictionary:
	if not _budgets.has(domaine):
		return {"ok": false, "resultat": {}, "error": "domaine non declare"}
	if montant < 0 or montant > PLAFOND_MONTANT:
		return {"ok": false, "resultat": {}, "error": "montant hors bornes"}
	var entree: Dictionary = _budgets[domaine] as Dictionary
	var budget: int = int(entree.get("budget", 0))
	var mode: int = int(entree.get("mode", ModeQuota.REFUSER))
	var courant: int = int(_consommation.get(domaine, 0))
	var libre: int = budget - courant
	if montant <= libre:
		return {"ok": true, "resultat": {"accepte": montant, "degrade": false, "libre": libre}, "error": ""}
	if mode == ModeQuota.REFUSER:
		return {"ok": true, "resultat": {"accepte": 0, "degrade": false, "libre": libre}, "error": ""}
	if libre <= 0:
		return {"ok": true, "resultat": {"accepte": 0, "degrade": true, "libre": 0}, "error": ""}
	return {"ok": true, "resultat": {"accepte": libre, "degrade": true, "libre": 0}, "error": ""}

func consume(domaine: String, montant: int) -> Dictionary:
	var verdict: Dictionary = can_accept(domaine, montant)
	if not bool(verdict.get("ok", false)):
		return verdict
	var res: Dictionary = verdict.get("resultat", {}) as Dictionary
	var accepte: int = int(res.get("accepte", 0))
	if accepte > 0:
		_consommation[domaine] = int(_consommation.get(domaine, 0)) + accepte
	_journaliser("consume", domaine, accepte, bool(res.get("degrade", false)))
	var ok_sauvegarde: bool = _sauvegarder()
	return {"ok": true, "resultat": {"consomme": accepte, "degrade": bool(res.get("degrade", false)), "sauvegarde": ok_sauvegarde}, "error": ""}

func release(domaine: String, montant: int) -> Dictionary:
	if not _consommation.has(domaine):
		return {"ok": false, "resultat": {}, "error": "domaine inconnu"}
	if montant < 0:
		return {"ok": false, "resultat": {}, "error": "montant negatif"}
	var courant: int = int(_consommation.get(domaine, 0))
	var nouveau: int = courant - montant
	if nouveau < 0:
		nouveau = 0
	_consommation[domaine] = nouveau
	return {"ok": true, "resultat": {"domaine": domaine, "consommation": nouveau}, "error": ""}

func status() -> Dictionary:
	var lignes: Array = []
	var total_budget: int = 0
	var total_conso: int = 0
	for domaine in _budgets.keys():
		var entree: Dictionary = _budgets[domaine] as Dictionary
		var budget: int = int(entree.get("budget", 0))
		var conso: int = int(_consommation.get(domaine, 0))
		var taux: float = 0.0
		if budget > 0:
			taux = float(conso) / float(budget)
		total_budget += budget
		total_conso += conso
		lignes.append({"domaine": domaine, "budget": budget, "consommation": conso, "taux": taux})
	return {"ok": true, "resultat": {"lignes": lignes, "total_budget": total_budget, "total_conso": total_conso}, "error": ""}

func _journaliser(action: String, domaine: String, montant: int, degrade: bool) -> void:
	_journal.append({"horodatage": _horodatage(), "action": action, "domaine": domaine, "montant": montant, "degrade": degrade})
	while _journal.size() > PLAFOND_JOURNAL:
		_journal.pop_front()

func _sauvegarder() -> bool:
	var donnees: Dictionary = {"budgets": _budgets, "consommation": _consommation, "journal": _journal}
	var texte: String = JSON.stringify(donnees)
	var tmp: String = CHEMIN_STORE + ".tmp"
	var fichier: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if fichier == null:
		return false
	fichier.store_string(texte)
	fichier.close()
	var erreur: Error = DirAccess.rename_absolute(tmp, CHEMIN_STORE)
	return erreur == OK

func charger() -> bool:
	if not FileAccess.file_exists(CHEMIN_STORE):
		return false
	var fichier: FileAccess = FileAccess.open(CHEMIN_STORE, FileAccess.READ)
	if fichier == null:
		return false
	var texte: String = fichier.get_as_text()
	fichier.close()
	var donnees_v: Variant = JSON.parse_string(texte)
	if donnees_v is Dictionary:
		var donnees: Dictionary = donnees_v as Dictionary
		if donnees.has("budgets") and (donnees.get("budgets") is Dictionary):
			_budgets = donnees.get("budgets") as Dictionary
		if donnees.has("consommation") and (donnees.get("consommation") is Dictionary):
			_consommation = donnees.get("consommation") as Dictionary
		if donnees.has("journal") and (donnees.get("journal") is Array):
			_journal = donnees.get("journal") as Array
		return true
	return false

func aide() -> Array:
	var methodes: Array = ["set_quota(domaine: String, budget: int, mode: int = ModeQuota.REFUSER) -> Dictionary", "can_accept(domaine: String, montant: int) -> Dictionary", "consume(domaine: String, montant: int) -> Dictionary", "release(domaine: String, montant: int) -> Dictionary", "status() -> Dictionary", "charger() -> bool", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "memquotakit", "version": "1.3", "classe": "MemQuotaKit", "fichiers": ["addons/mandelkrafter/ai/core/mem_quota.gd", "tests/memquota_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var q: MemQuotaKit = MemQuotaKit.new()
	var r1: Dictionary = q.set_quota("agent", 1000)
	resultats.append({"nom": "set_quota_ok", "ok": bool(r1.get("ok", false))})
	var r2: Dictionary = q.set_quota("AGENT INVALIDE", 1000)
	resultats.append({"nom": "domaine_invalide_refuse", "ok": not bool(r2.get("ok", true))})
	var r3: Dictionary = q.set_quota("ui", -5)
	resultats.append({"nom": "budget_negatif_refuse", "ok": not bool(r3.get("ok", true))})
	var r4: Dictionary = q.consume("agent", 600)
	var r4_ok: bool = bool(r4.get("ok", false))
	resultats.append({"nom": "consume_sous_quota", "ok": r4_ok})
	var r5: Dictionary = q.consume("agent", 600)
	var r5_res: Dictionary = r5.get("resultat", {}) as Dictionary
	resultats.append({"nom": "depassement_refuse", "ok": int(r5_res.get("consomme", 1)) == 0})
	var q2: MemQuotaKit = MemQuotaKit.new()
	q2.set_quota("tests", 100, MemQuotaKit.ModeQuota.DEGRADER)
	q2.consume("tests", 80)
	var r6: Dictionary = q2.consume("tests", 50)
	var r6_res: Dictionary = r6.get("resultat", {}) as Dictionary
	resultats.append({"nom": "degrade_tronque", "ok": bool(r6_res.get("degrade", false)) and int(r6_res.get("consomme", 0)) == 20})
	var r7: Dictionary = q2.release("tests", 200)
	var r7_res: Dictionary = r7.get("resultat", {}) as Dictionary
	resultats.append({"nom": "release_plancher_zero", "ok": int(r7_res.get("consommation", -1)) == 0})
	var st: Dictionary = q.status()
	var st_res: Dictionary = st.get("resultat", {}) as Dictionary
	resultats.append({"nom": "status_lignes", "ok": (st_res.get("lignes", []) as Array).size() == 2})
	var tout_ok: bool = true
	for r in resultats:
		if not bool((r as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'
extends SceneTree

# Harnais headless pour MemQuota (8 tests). Sans class_name. Sans reseau.

func _verifier_set_quota() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	var r: Dictionary = q.set_quota("agent", 500)
	return bool(r.get("ok", false))

func _verifier_domaine_invalide() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	var r: Dictionary = q.set_quota("Domaine Majuscule", 500)
	return not bool(r.get("ok", true))

func _verifier_budget_hors_bornes() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	var r1: Dictionary = q.set_quota("ui", -1)
	var r2: Dictionary = q.set_quota("ui", 2000000000)
	return (not bool(r1.get("ok", true))) and (not bool(r2.get("ok", true)))

func _verifier_consume_refus() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	q.set_quota("tests", 100)
	q.consume("tests", 90)
	var r: Dictionary = q.consume("tests", 90)
	var res: Dictionary = r.get("resultat", {}) as Dictionary
	return int(res.get("consomme", 1)) == 0

func _verifier_mode_degrader() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	q.set_quota("index", 100, 1)
	q.consume("index", 60)
	var r: Dictionary = q.consume("index", 60)
	var res: Dictionary = r.get("resultat", {}) as Dictionary
	return int(res.get("consomme", 0)) == 40 and bool(res.get("degrade", false))

func _verifier_release() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	q.set_quota("agent", 100)
	q.consume("agent", 100)
	var r: Dictionary = q.release("agent", 40)
	var res: Dictionary = r.get("resultat", {}) as Dictionary
	return int(res.get("consommation", -1)) == 60

func _verifier_status() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	q.set_quota("agent", 200)
	q.set_quota("ui", 300)
	var st: Dictionary = q.status()
	var res: Dictionary = st.get("resultat", {}) as Dictionary
	return (res.get("lignes", []) as Array).size() == 2 and int(res.get("total_budget", 0)) == 500

func _verifier_self_test() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	var st: Dictionary = q.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["set_quota", _verifier_set_quota],
		["domaine_invalide", _verifier_domaine_invalide],
		["budget_hors_bornes", _verifier_budget_hors_bornes],
		["consume_refus", _verifier_consume_refus],
		["mode_degrader", _verifier_mode_degrader],
		["release", _verifier_release],
		["status", _verifier_status],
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
	print("memquota_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/mem_quota.gd" $core
Write-FileUtf8 "tests/memquota_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/mem_quota.gd", "tests/memquota_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[MEMQUOTAKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[MEMQUOTAKIT] termine."
