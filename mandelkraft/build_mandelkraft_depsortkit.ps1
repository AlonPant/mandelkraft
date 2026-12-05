# ============================================================
# build_mandelkraft_depsortkit.ps1 - MONOLITHE DEPSORT v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : tri des taches par dependances : graphe declare, ordre
#        d'execution valide (cycles refuses), niveaux de
#        parallelisme possibles, rapport.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/dep_sort.gd         (DepSort, class_name DepSortKit)
#   - tests/depsort_test.gd       (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : depsort_run, depsort_check
# Commande : /depsort
# Cles i18n : depsort.titre, depsort.run_ok, depsort.cycle, depsort.status
# Ligne TOOL protocolkit/uidocs :
#   depsort_run() -> ordre d'execution valide du graphe courant
#   depsort_check() -> detection de cycles et rapport
# COMMANDS cmdkit : depsort_run, depsort_check ; menu ui : DepSort
# BRANCHE DISPATCH (agentcorekit) :
#   var depsort_path: String = "res://addons/mandelkrafter/ai/core/dep_sort.gd"
#   if not ResourceLoader.exists(depsort_path):
#       depsort_path = ""
#   "depsort_run": if depsort_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-depsortkit
# title: Mandelkraft - DepSort v1.4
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
		Write-Host "[DEPSORTKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[DEPSORTKIT] ecrit : $RelPath"
}

$core = @'
class_name DepSortKit
extends RefCounted

# DepSort : tri topologique de taches par dependances.
# Graphe declare tache par tache, algorithme de Kahn.
# Cycles refuses (ordre impossible signale), niveaux de
# parallelisme calcules, plafonds bornes.

const PLAFOND_TACHES: int = 256
const PLAFOND_DEPS: int = 16

var _taches: Dictionary = {}

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func ajouter_tache(nom: String, dependances: Array) -> Dictionary:
	if not _est_nom_valide(nom):
		return {"ok": false, "resultat": {}, "error": "nom de tache invalide"}
	if _taches.size() >= PLAFOND_TACHES and not _taches.has(nom):
		return {"ok": false, "resultat": {}, "error": "plafond de taches atteint"}
	if dependances.size() > PLAFOND_DEPS:
		return {"ok": false, "resultat": {}, "error": "trop de dependances"}
	for d in dependances:
		if not _est_nom_valide(str(d)):
			return {"ok": false, "resultat": {}, "error": "dependance invalide : " + str(d)}
	_taches[nom] = {"deps": dependances}
	return {"ok": true, "resultat": {"nom": nom, "dependances": dependances.size()}, "error": ""}

func _verifier_dependances_connu() -> Dictionary:
	for nom in _taches.keys():
		var deps: Array = (_taches[nom] as Dictionary).get("deps", []) as Array
		for d in deps:
			if not _taches.has(str(d)):
				return {"ok": false, "resultat": {}, "error": "dependance inconnue : " + str(d)}
	return {"ok": true, "resultat": {}, "error": ""}

func trier() -> Dictionary:
	var base: Dictionary = _verifier_dependances_connu()
	if not bool(base.get("ok", false)):
		return base
	var degres: Dictionary = {}
	var successeurs: Dictionary = {}
	for nom in _taches.keys():
		degres[nom] = int(((_taches[nom] as Dictionary).get("deps", []) as Array).size())
		successeurs[nom] = []
	for nom in _taches.keys():
		var deps: Array = (_taches[nom] as Dictionary).get("deps", []) as Array
		for d in deps:
			(successeurs[str(d)] as Array).append(str(nom))
	var prets: Array = []
	for nom in degres.keys():
		if int(degres[nom]) == 0:
			prets.append(str(nom))
	prets.sort()
	var ordre: Array = []
	var niveaux: Array = []
	while prets.size() > 0:
		var niveau_courant: Array = []
		var suivants: Array = []
		for nom in prets:
			niveau_courant.append(str(nom))
			ordre.append(str(nom))
			for s in successeurs[str(nom)] as Array:
				degres[str(s)] = int(degres[str(s)]) - 1
				if int(degres[str(s)]) == 0:
					suivants.append(str(s))
		niveau_courant.sort()
		niveaux.append(niveau_courant)
		suivants.sort()
		prets = suivants
	if ordre.size() != _taches.size():
		return {"ok": false, "resultat": {}, "error": "cycle detecte dans le graphe"}
	return {"ok": true, "resultat": {"ordre": ordre, "niveaux": niveaux, "parallelisme_max": _plus_grand_niveau(niveaux)}, "error": ""}

func _plus_grand_niveau(niveaux: Array) -> int:
	var max_t: int = 0
	for n in niveaux:
		var taille: int = (n as Array).size()
		if taille > max_t:
			max_t = taille
	return max_t

func verifier_cycles() -> Dictionary:
	var t: Dictionary = trier()
	if bool(t.get("ok", false)):
		return {"ok": true, "resultat": {"cycle": false}, "error": ""}
	if str(t.get("error", "")).contains("cycle"):
		return {"ok": true, "resultat": {"cycle": true}, "error": ""}
	return {"ok": false, "resultat": {}, "error": str(t.get("error", ""))}

func rapport() -> Dictionary:
	var lignes: Array = []
	for nom in _taches.keys():
		var deps: Array = (_taches[nom] as Dictionary).get("deps", []) as Array
		var texte_deps: String = "aucune"
		if deps.size() > 0:
			texte_deps = ", ".join(deps)
		lignes.append(str(nom) + " <- " + texte_deps)
	return {"ok": true, "resultat": {"taches": _taches.size(), "lignes": lignes}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajouter_tache(nom: String, dependances: Array) -> Dictionary", "trier() -> Dictionary", "verifier_cycles() -> Dictionary", "rapport() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "depsortkit", "version": "1.3", "classe": "DepSortKit", "fichiers": ["addons/mandelkrafter/ai/core/dep_sort.gd", "tests/depsort_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var d: DepSortKit = DepSortKit.new()
	var v1: Dictionary = d.ajouter_tache("a", [])
	d.ajouter_tache("b", ["a"])
	d.ajouter_tache("c", ["a"])
	d.ajouter_tache("d", ["b", "c"])
	resultats.append({"nom": "ajout_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = d.ajouter_tache("nom invalide", [])
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = d.ajouter_tache("e", ["fantome"])
	var v3_t: Dictionary = d.trier()
	resultats.append({"nom": "dependance_inconnue_refusee", "ok": not bool(v3_t.get("ok", true))})
	d.ajouter_tache("e", [])
	var t: Dictionary = d.trier()
	var t_res: Dictionary = t.get("resultat", {}) as Dictionary
	var ordre: Array = t_res.get("ordre", []) as Array
	resultats.append({"nom": "ordre_valide", "ok": ordre.size() == 5 and ordre.find("a") == 0 and ordre.find("d") == 4})
	resultats.append({"nom": "niveaux", "ok": (t_res.get("niveaux", []) as Array).size() == 3})
	var d2: DepSortKit = DepSortKit.new()
	d2.ajouter_tache("x", ["y"])
	d2.ajouter_tache("y", ["x"])
	var v4: Dictionary = d2.trier()
	resultats.append({"nom": "cycle_refuse", "ok": not bool(v4.get("ok", true))})
	var c: Dictionary = d2.verifier_cycles()
	var c_res: Dictionary = c.get("resultat", {}) as Dictionary
	resultats.append({"nom": "cycle_detecte", "ok": bool(c_res.get("cycle", false))})
	var rp: Dictionary = d.rapport()
	var rp_res: Dictionary = rp.get("resultat", {}) as Dictionary
	resultats.append({"nom": "rapport_taches", "ok": int(rp_res.get("taches", 0)) == 5})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'
extends SceneTree

# Harnais headless pour DepSort (8 tests). Sans class_name. Sans reseau.

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/dep_sort.gd").new()

func _verifier_ajout() -> bool:
	var d: Object = _fabriquer()
	var v: Dictionary = d.ajouter_tache("a", [])
	return bool(v.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var d: Object = _fabriquer()
	var v: Dictionary = d.ajouter_tache("a b", [])
	return not bool(v.get("ok", true))

func _verifier_tri_simple() -> bool:
	var d: Object = _fabriquer()
	d.ajouter_tache("b", ["a"])
	d.ajouter_tache("a", [])
	var t: Dictionary = d.trier()
	var ordre: Array = (t.get("resultat", {}) as Dictionary).get("ordre", []) as Array
	return ordre.size() == 2 and str(ordre[0]) == "a"

func _verifier_cycle() -> bool:
	var d: Object = _fabriquer()
	d.ajouter_tache("x", ["y"])
	d.ajouter_tache("y", ["x"])
	var t: Dictionary = d.trier()
	return not bool(t.get("ok", true))

func _verifier_dependance_inconnue() -> bool:
	var d: Object = _fabriquer()
	d.ajouter_tache("a", ["fantome"])
	var t: Dictionary = d.trier()
	return not bool(t.get("ok", true))

func _verifier_niveaux() -> bool:
	var d: Object = _fabriquer()
	d.ajouter_tache("a", [])
	d.ajouter_tache("b", [])
	d.ajouter_tache("c", ["a", "b"])
	var t: Dictionary = d.trier()
	var res: Dictionary = t.get("resultat", {}) as Dictionary
	return int(res.get("parallelisme_max", 0)) == 2

func _verifier_verifier_cycles() -> bool:
	var d: Object = _fabriquer()
	d.ajouter_tache("a", [])
	var c: Dictionary = d.verifier_cycles()
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	return not bool(res.get("cycle", true))

func _verifier_self_test() -> bool:
	var d: Object = _fabriquer()
	var st: Dictionary = d.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajout", _verifier_ajout],
		["nom_invalide", _verifier_nom_invalide],
		["tri_simple", _verifier_tri_simple],
		["cycle", _verifier_cycle],
		["dependance_inconnue", _verifier_dependance_inconnue],
		["niveaux", _verifier_niveaux],
		["verifier_cycles", _verifier_verifier_cycles],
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
	print("depsort_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/dep_sort.gd" $core
Write-FileUtf8 "tests/depsort_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/dep_sort.gd", "tests/depsort_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[DEPSORTKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[DEPSORTKIT] termine."
