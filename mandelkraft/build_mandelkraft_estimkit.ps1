# ============================================================
# build_mandelkraft_estimkit.ps1 - MONOLITHE ESTIM v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : estimation d'effort : estimation declaree par tache
#        (plages optimiste/pessimiste), comparaison estime vs
#        reel, facteurs de correction appris, rapport.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/estim.gd            (Estim, class_name EstimKit)
#   - tests/estim_test.gd         (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : estim_add, estim_report
# Commande : /estim
# Cles i18n : estim.titre, estim.add_ok, estim.report, estim.facteur
# Ligne TOOL protocolkit/uidocs :
#   estim_add(tache, optimiste, pessimiste) -> declare une estimation
#   estim_report() -> comparaison estime vs reel et facteur de correction
# COMMANDS cmdkit : estim_add, estim_report ; menu ui : Estim
# BRANCHE DISPATCH (agentcorekit) :
#   var estim_path: String = "res://addons/mandelkrafter/ai/core/estim.gd"
#   if not ResourceLoader.exists(estim_path):
#       estim_path = ""
#   "estim_add": if estim_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-estimkit
# title: Mandelkraft - Estim v1.4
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
		Write-Host "[ESTIMKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[ESTIMKIT] ecrit : $RelPath"
}

$core = @'
class_name EstimKit
extends RefCounted

# Estim : estimation d effort par tache.
# Plage declaree (optimiste, pessimiste), reel mesure ajoute
# apres coup, facteur de correction appris (moyenne des rapports
# reel / milieu de plage), rapport plafonne.

const PLAFOND_TACHES: int = 256
const PLAFOND_HEURES: float = 10000.0

var _taches: Dictionary = {}

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 64:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func add(nom: String, optimiste: float, pessimiste: float) -> Dictionary:
	if not _est_nom_valide(nom):
		return {"ok": false, "resultat": {}, "error": "nom de tache invalide"}
	if _taches.size() >= PLAFOND_TACHES and not _taches.has(nom):
		return {"ok": false, "resultat": {}, "error": "plafond de taches atteint"}
	if optimiste <= 0.0 or pessimiste <= 0.0:
		return {"ok": false, "resultat": {}, "error": "valeurs negatives ou nulles"}
	if optimiste > pessimiste:
		return {"ok": false, "resultat": {}, "error": "optimiste superieur au pessimiste"}
	if pessimiste > PLAFOND_HEURES:
		return {"ok": false, "resultat": {}, "error": "valeur hors bornes"}
	_taches[nom] = {"optimiste": optimiste, "pessimiste": pessimiste, "reel": -1.0}
	return {"ok": true, "resultat": {"nom": nom, "milieu": (optimiste + pessimiste) / 2.0}, "error": ""}

func record_reel(nom: String, reel: float) -> Dictionary:
	if not _taches.has(nom):
		return {"ok": false, "resultat": {}, "error": "tache inconnue : " + nom}
	if reel <= 0.0 or reel > PLAFOND_HEURES:
		return {"ok": false, "resultat": {}, "error": "valeur reelle hors bornes"}
	var tache: Dictionary = _taches[nom] as Dictionary
	if float(tache.get("reel", -1.0)) > 0.0:
		return {"ok": false, "resultat": {}, "error": "reel deja enregistre"}
	tache["reel"] = reel
	return {"ok": true, "resultat": {"nom": nom, "reel": reel}, "error": ""}

func facteur_correction() -> Dictionary:
	var total: float = 0.0
	var compteur: int = 0
	for nom in _taches.keys():
		var tache: Dictionary = _taches[nom] as Dictionary
		var reel: float = float(tache.get("reel", -1.0))
		if reel > 0.0:
			var milieu: float = (float(tache.get("optimiste", 0.0)) + float(tache.get("pessimiste", 0.0))) / 2.0
			if milieu > 0.0:
				total += reel / milieu
				compteur += 1
	if compteur == 0:
		return {"ok": true, "resultat": {"facteur": 1.0, "echantillon": 0}, "error": ""}
	return {"ok": true, "resultat": {"facteur": total / float(compteur), "echantillon": compteur}, "error": ""}

func rapport() -> Dictionary:
	var lignes: Array = []
	for nom in _taches.keys():
		var tache: Dictionary = _taches[nom] as Dictionary
		var reel_texte: String = "non mesure"
		var reel: float = float(tache.get("reel", -1.0))
		if reel > 0.0:
			reel_texte = str(reel)
		lignes.append(str(nom) + " : [" + str(float(tache.get("optimiste", 0.0))) + " ; " + str(float(tache.get("pessimiste", 0.0))) + "] reel " + reel_texte)
	return {"ok": true, "resultat": {"taches": _taches.size(), "lignes": lignes}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["add(nom: String, optimiste: float, pessimiste: float) -> Dictionary", "record_reel(nom: String, reel: float) -> Dictionary", "facteur_correction() -> Dictionary", "rapport() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "estimkit", "version": "1.3", "classe": "EstimKit", "fichiers": ["addons/mandelkrafter/ai/core/estim.gd", "tests/estim_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var e: EstimKit = EstimKit.new()
	var v1: Dictionary = e.add("tache_a", 1.0, 3.0)
	resultats.append({"nom": "add_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = e.add("nom invalide", 1.0, 3.0)
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = e.add("tache_b", 5.0, 2.0)
	resultats.append({"nom": "plage_inversee_refusee", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = e.record_reel("inconnue", 1.0)
	resultats.append({"nom": "tache_inconnue_refusee", "ok": not bool(v4.get("ok", true))})
	var v5: Dictionary = e.record_reel("tache_a", 4.0)
	resultats.append({"nom": "record_ok", "ok": bool(v5.get("ok", false))})
	var v6: Dictionary = e.record_reel("tache_a", 5.0)
	resultats.append({"nom": "double_record_refuse", "ok": not bool(v6.get("ok", true))})
	var f: Dictionary = e.facteur_correction()
	var f_res: Dictionary = f.get("resultat", {}) as Dictionary
	resultats.append({"nom": "facteur_appris", "ok": int(f_res.get("echantillon", 0)) == 1 and float(f_res.get("facteur", 0.0)) == 2.0})
	var rp: Dictionary = e.rapport()
	var rp_res: Dictionary = rp.get("resultat", {}) as Dictionary
	resultats.append({"nom": "rapport_lignes", "ok": int(rp_res.get("taches", 0)) == 2})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'
extends SceneTree

# Harnais headless pour Estim (8 tests). Sans class_name. Sans reseau.

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/estim.gd").new()

func _verifier_add() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.add("t1", 1.0, 2.0)
	return bool(v.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.add("t 1", 1.0, 2.0)
	return not bool(v.get("ok", true))

func _verifier_plage_inversee() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.add("t1", 5.0, 2.0)
	return not bool(v.get("ok", true))

func _verifier_record() -> bool:
	var e: Object = _fabriquer()
	e.add("t1", 1.0, 3.0)
	var v: Dictionary = e.record_reel("t1", 2.0)
	return bool(v.get("ok", false))

func _verifier_double_record() -> bool:
	var e: Object = _fabriquer()
	e.add("t1", 1.0, 3.0)
	e.record_reel("t1", 2.0)
	var v: Dictionary = e.record_reel("t1", 3.0)
	return not bool(v.get("ok", true))

func _verifier_tache_inconnue() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.record_reel("fantome", 1.0)
	return not bool(v.get("ok", true))

func _verifier_facteur() -> bool:
	var e: Object = _fabriquer()
	e.add("t1", 2.0, 4.0)
	e.record_reel("t1", 6.0)
	var f: Dictionary = e.facteur_correction()
	var res: Dictionary = f.get("resultat", {}) as Dictionary
	return float(res.get("facteur", 0.0)) == 1.5

func _verifier_self_test() -> bool:
	var e: Object = _fabriquer()
	var st: Dictionary = e.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["add", _verifier_add],
		["nom_invalide", _verifier_nom_invalide],
		["plage_inversee", _verifier_plage_inversee],
		["record", _verifier_record],
		["double_record", _verifier_double_record],
		["tache_inconnue", _verifier_tache_inconnue],
		["facteur", _verifier_facteur],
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
	print("estim_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/estim.gd" $core
Write-FileUtf8 "tests/estim_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/estim.gd", "tests/estim_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[ESTIMKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[ESTIMKIT] termine."
