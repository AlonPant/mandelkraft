# ============================================================
# build_mandelkraft_exemplarkit.ps1 - MONOLITHE EXEMPLAR v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : banque d'exemples : selection des meilleurs exemples
#        (few-shot) par tache selon succes passe et similarite
#        de mots avec la demande, plafond d'exemples injectes.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/exemplar.gd        (Exemplar, class_name ExemplarKit)
#   - tests/exemplar_test.gd     (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : exemplar_pick, exemplar_add
# Commande : /exemplar
# Cles i18n : exemplar.titre, exemplar.add_ok, exemplar.pick_ok, exemplar.plafond
# Ligne TOOL protocolkit/uidocs :
#   exemplar_add(tache, texte, succes) -> ajoute un exemple a la banque
#   exemplar_pick(tache, demande, n) -> meilleurs exemples pour la demande
# COMMANDS cmdkit : exemplar_pick, exemplar_add ; menu ui : Exemplar
# BRANCHE DISPATCH (agentcorekit) :
#   var exemplar_path: String = "res://addons/mandelkrafter/ai/core/exemplar.gd"
#   if not ResourceLoader.exists(exemplar_path):
#       exemplar_path = ""
#   "exemplar_pick": if exemplar_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-exemplarkit
# title: Mandelkraft - Exemplar v1.4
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
		Write-Host "[EXEMPLARKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[EXEMPLARKIT] ecrit : $RelPath"
}

$core = @'
class_name ExemplarKit
extends RefCounted

# Exemplar : banque d'exemples few-shot. Les exemples sont
# ajoutes par tache avec leur succes passe ; la selection prie
# les exemples a succes puis les plus similaires (mots communs)
# a la demande ; plafond d'exemples injectes par appel.

const PLAFOND_PAR_TACHE: int = 32
const PLAFOND_INJECTES: int = 3
const TEXTE_MAX: int = 500

var _banque: Dictionary = {}

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func add(tache: String, texte: String, succes: bool) -> Dictionary:
	if not _est_nom_valide(tache):
		return {"ok": false, "resultat": {}, "error": "tache invalide"}
	if texte.length() < 1 or texte.length() > TEXTE_MAX:
		return {"ok": false, "resultat": {}, "error": "texte invalide"}
	if not _banque.has(tache):
		_banque[tache] = []
	var liste: Array = _banque[tache] as Array
	if liste.size() >= PLAFOND_PAR_TACHE:
		return {"ok": false, "resultat": {}, "error": "plafond d'exemples atteint pour la tache"}
	var score: int = 1
	if succes:
		score = 2
	liste.append({"texte": texte, "succes": succes, "score": score})
	return {"ok": true, "resultat": {"tache": tache, "total": liste.size()}, "error": ""}

func _mots_communs(a: String, b: String) -> int:
	var mots_a: Array = a.to_lower().split(" ")
	var mots_b: Array = b.to_lower().split(" ")
	var n: int = 0
	for m in mots_a:
		var mot: String = m as String
		if mot.length() > 2 and mots_b.has(mot):
			n += 1
	return n

func pick(tache: String, demande: String, n: int) -> Dictionary:
	if not _banque.has(tache):
		return {"ok": false, "resultat": {}, "error": "aucun exemple pour la tache : " + tache}
	if n < 1 or n > PLAFOND_INJECTES:
		return {"ok": false, "resultat": {}, "error": "nombre hors bornes"}
	if demande.length() < 1 or demande.length() > TEXTE_MAX:
		return {"ok": false, "resultat": {}, "error": "demande invalide"}
	var liste: Array = _banque[tache] as Array
	var scores: Array = []
	for i in range(liste.size()):
		var ex: Dictionary = liste[i] as Dictionary
		var sc: int = int(ex.get("score", 0)) * 10 + _mots_communs(demande, ex.get("texte", "") as String)
		scores.append({"i": i, "sc": sc})
	var choisis: Array = []
	var restants: Array = scores.duplicate()
	while choisis.size() < n and not restants.is_empty():
		var meilleur: int = 0
		for j in range(restants.size()):
			if int((restants[j] as Dictionary).get("sc", 0)) > int((restants[meilleur] as Dictionary).get("sc", 0)):
				meilleur = j
		var elu: Dictionary = restants[meilleur] as Dictionary
		var idx: int = int(elu.get("i", 0))
		choisis.append((liste[idx] as Dictionary).get("texte", ""))
		restants.remove_at(meilleur)
	return {"ok": true, "resultat": {"exemples": choisis, "total": choisis.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["add(tache: String, texte: String, succes: bool) -> Dictionary", "pick(tache: String, demande: String, n: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "exemplarkit", "version": "1.3", "classe": "ExemplarKit", "fichiers": ["addons/mandelkrafter/ai/core/exemplar.gd", "tests/exemplar_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var e: ExemplarKit = ExemplarKit.new()
	var v1: Dictionary = e.add("resume", "un resume clair du module", true)
	resultats.append({"nom": "add_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = e.add("resume", "", true)
	resultats.append({"nom": "texte_vide_refuse", "ok": not bool(v2.get("ok", true))})
	e.add("resume", "autre texte sans rapport", false)
	var v3: Dictionary = e.pick("resume", "un resume clair", 1)
	var v3_res: Dictionary = v3.get("resultat", {}) as Dictionary
	var exemples: Array = v3_res.get("exemples", []) as Array
	resultats.append({"nom": "pick_ok", "ok": exemples.size() == 1 and (exemples[0] as String) == "un resume clair du module"})
	var v4: Dictionary = e.pick("resume", "x", 4)
	resultats.append({"nom": "plafond_injectes_refuse", "ok": not bool(v4.get("ok", true))})
	var v5: Dictionary = e.pick("resume", "n importe quoi", 2)
	var v5_res: Dictionary = v5.get("resultat", {}) as Dictionary
	var ex5: Array = v5_res.get("exemples", []) as Array
	resultats.append({"nom": "succes_prio", "ok": ex5.size() == 2 and (ex5[0] as String) == "un resume clair du module"})
	var v6: Dictionary = e.pick("inconnu", "x", 1)
	resultats.append({"nom": "tache_inconnue_refusee", "ok": not bool(v6.get("ok", true))})
	e.add("traduction", "exemple traduction", true)
	var v7: Dictionary = e.pick("traduction", "traduction", 1)
	resultats.append({"nom": "similarite_prio", "ok": bool(v7.get("ok", false))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour Exemplar (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var e: Object = load("res://addons/mandelkrafter/ai/core/exemplar.gd").new()
	e.add("resume", "un resume clair du module", true)
	e.add("resume", "autre texte sans rapport", false)
	return e

func _verifier_add_ok() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.add("resume", "troisieme exemple", true)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(v.get("ok", false)) and int(res.get("total", 0)) == 3

func _verifier_texte_vide() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.add("resume", "", true)
	return not bool(v.get("ok", true))

func _verifier_pick_ok() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.pick("resume", "un resume clair", 1)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var ex: Array = res.get("exemples", []) as Array
	return ex.size() == 1 and (ex[0] as String) == "un resume clair du module"

func _verifier_plafond_injectes() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.pick("resume", "x", 4)
	return not bool(v.get("ok", true))

func _verifier_succes_prio() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.pick("resume", "n importe quoi", 2)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var ex: Array = res.get("exemples", []) as Array
	return ex.size() == 2 and (ex[0] as String) == "un resume clair du module"

func _verifier_similarite_prio() -> bool:
	var e: Object = load("res://addons/mandelkrafter/ai/core/exemplar.gd").new()
	e.add("traduction", "traduire le fichier en anglais", true)
	e.add("traduction", "resume le module", true)
	var v: Dictionary = e.pick("traduction", "traduire un fichier", 1)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var ex: Array = res.get("exemples", []) as Array
	return ex.size() == 1 and (ex[0] as String) == "traduire le fichier en anglais"

func _verifier_tache_inconnue() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.pick("inconnu", "x", 1)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var e: Object = _fabriquer()
	var st: Dictionary = e.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["add_ok", _verifier_add_ok],
		["texte_vide", _verifier_texte_vide],
		["pick_ok", _verifier_pick_ok],
		["plafond_injectes", _verifier_plafond_injectes],
		["succes_prio", _verifier_succes_prio],
		["similarite_prio", _verifier_similarite_prio],
		["tache_inconnue", _verifier_tache_inconnue],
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
	print("exemplar_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/exemplar.gd" $core
Write-FileUtf8 "tests/exemplar_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/exemplar.gd", "tests/exemplar_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[EXEMPLARKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[EXEMPLARKIT] termine."
