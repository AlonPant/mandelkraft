# ============================================================
# build_mandelkraft_memmapkit.ps1 - MONOLITHE MEMMAP v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : cartographie memoire : arbre des stores et caches par
#        domaine avec tailles et compteurs, export texte du plan,
#        comparaison de deux cartes, plafonds.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/mem_map.gd          (MemMap, class_name MemMapKit)
#   - tests/memmap_test.gd        (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : memmap_export, memmap_diff
# Commande : /memmap
# Cles i18n : memmap.titre, memmap.export_ok, memmap.diff_ok, memmap.vide
# Ligne TOOL protocolkit/uidocs :
#   memmap_export() -> export texte de la carte memoire
#   memmap_diff(carte_a, carte_b) -> differences entre deux cartes
# COMMANDS cmdkit : memmap_export, memmap_diff ; menu ui : MemMap
# BRANCHE DISPATCH (agentcorekit) :
#   var memmap_path: String = "res://addons/mandelkrafter/ai/core/mem_map.gd"
#   if not ResourceLoader.exists(memmap_path):
#       memmap_path = ""
#   "memmap_export": if memmap_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-memmapkit
# title: Mandelkraft - MemMap v1.4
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
		Write-Host "[MEMMAPKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[MEMMAPKIT] ecrit : $RelPath"
}

$core = @'
class_name MemMapKit
extends RefCounted

# MemMap : cartographie memoire. Chaque store declare un domaine
# et un nom avec taille (octets ou unites) et compteur d entrees.
# Export texte lisible, comparaison de deux cartes, plafonds.

const PLAFOND_DOMAINES: int = 16
const PLAFOND_STORES: int = 64
const PLAFOND_TAILLE: int = 1000000000
const PLAFOND_ENTREES: int = 1000000
const PLAFOND_EXPORT: int = 2000

var _stores: Dictionary = {}

		# var nom: String = (t as Array)[0] as String
		# var nom: String = (t as Array)[0] as String
func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-z_]+$")
	return regex.search(nom) != null

func declarer_store(domaine: String, nom: String, taille: int, entrees: int) -> Dictionary:
	if not _est_nom_valide(domaine) or not _est_nom_valide(nom):
		return {"ok": false, "resultat": {}, "error": "nom ou domaine invalide"}
	if taille < 0 or taille > PLAFOND_TAILLE:
		return {"ok": false, "resultat": {}, "error": "taille hors bornes"}
	if entrees < 0 or entrees > PLAFOND_ENTREES:
		return {"ok": false, "resultat": {}, "error": "compteur hors bornes"}
	if not _stores.has(domaine):
		if _stores.size() >= PLAFOND_DOMAINES:
			return {"ok": false, "resultat": {}, "error": "plafond de domaines atteint"}
		_stores[domaine] = {}
	var domaine_stores: Dictionary = _stores[domaine] as Dictionary
	if not domaine_stores.has(nom) and _compter_stores() >= PLAFOND_STORES:
		return {"ok": false, "resultat": {}, "error": "plafond de stores atteint"}
	domaine_stores[nom] = {"taille": taille, "entrees": entrees}
	return {"ok": true, "resultat": {"domaine": domaine, "nom": nom}, "error": ""}

func _compter_stores() -> int:
	var total: int = 0
	for domaine in _stores.keys():
		total += (_stores[domaine] as Dictionary).size()
	return total

func carte() -> Dictionary:
	var arbre: Dictionary = {}
	var total_taille: int = 0
	var total_entrees: int = 0
	for domaine in _stores.keys():
		var domaine_stores: Dictionary = _stores[domaine] as Dictionary
		var lignes: Array = []
		var taille_domaine: int = 0
		var entrees_domaine: int = 0
		for nom in domaine_stores.keys():
			var store: Dictionary = domaine_stores[nom] as Dictionary
			var taille: int = int(store.get("taille", 0))
			var entrees: int = int(store.get("entrees", 0))
			lignes.append({"nom": nom, "taille": taille, "entrees": entrees})
			taille_domaine += taille
			entrees_domaine += entrees
		lignes.sort_custom(Callable(self, "_comparer_lignes"))
		arbre[domaine] = {"stores": lignes, "taille": taille_domaine, "entrees": entrees_domaine}
		total_taille += taille_domaine
		total_entrees += entrees_domaine
	return {"ok": true, "resultat": {"arbre": arbre, "total_taille": total_taille, "total_entrees": total_entrees}, "error": ""}

func _comparer_lignes(a: Dictionary, b: Dictionary) -> bool:
	return str(a.get("nom", "")) < str(b.get("nom", ""))

func export_texte(plafond_lignes: int = PLAFOND_EXPORT) -> Dictionary:
	if plafond_lignes < 1 or plafond_lignes > PLAFOND_EXPORT:
		return {"ok": false, "resultat": {}, "error": "plafond hors bornes"}
	var c: Dictionary = carte()
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	var arbre: Dictionary = res.get("arbre", {}) as Dictionary
	var lignes: Array = []
	lignes.append("CARTE MEMOIRE")
	lignes.append("total taille : " + str(int(res.get("total_taille", 0))))
	lignes.append("total entrees : " + str(int(res.get("total_entrees", 0))))
	for domaine in arbre.keys():
		var branche: Dictionary = arbre[domaine] as Dictionary
		lignes.append("[" + str(domaine) + "] taille " + str(int(branche.get("taille", 0))) + " entrees " + str(int(branche.get("entrees", 0))))
		for store in branche.get("stores", []) as Array:
			var s: Dictionary = store as Dictionary
			lignes.append("  " + str(s.get("nom", "")) + " : taille " + str(int(s.get("taille", 0))) + ", entrees " + str(int(s.get("entrees", 0))))
		if lignes.size() > plafond_lignes:
			break
	if lignes.size() > plafond_lignes:
		lignes = lignes.slice(0, plafond_lignes)
	var texte: String = ""
	for ligne in lignes:
		texte += (ligne as String) + "\n"
	return {"ok": true, "resultat": {"texte": texte, "lignes": lignes.size()}, "error": ""}

func diff(carte_a: Dictionary, carte_b: Dictionary) -> Dictionary:
	var res_a: Dictionary = carte_a.get("resultat", carte_a) as Dictionary
	var res_b: Dictionary = carte_b.get("resultat", carte_b) as Dictionary
	var arbre_a: Dictionary = res_a.get("arbre", {}) as Dictionary
	var arbre_b: Dictionary = res_b.get("arbre", {}) as Dictionary
	var ajoutes: Array = []
	var supprimes: Array = []
	var changes: Array = []
	for domaine in arbre_a.keys():
		if not arbre_b.has(domaine):
			supprimes.append(str(domaine))
			continue
		var branche_b: Dictionary = arbre_b[domaine] as Dictionary
		var stores_b: Dictionary = {}
		for store in branche_b.get("stores", []) as Array:
			var s: Dictionary = store as Dictionary
			stores_b[str(s.get("nom", ""))] = s
		var branche_a: Dictionary = arbre_a[domaine] as Dictionary
		for store in branche_a.get("stores", []) as Array:
			var s: Dictionary = store as Dictionary
			var nom: String = str(s.get("nom", ""))
			if not stores_b.has(nom):
				supprimes.append(str(domaine) + "/" + nom)
			else:
				var autre: Dictionary = stores_b[nom] as Dictionary
				if int(s.get("taille", 0)) != int(autre.get("taille", 0)) or int(s.get("entrees", 0)) != int(autre.get("entrees", 0)):
					changes.append(str(domaine) + "/" + nom)
	for domaine in arbre_b.keys():
		if not arbre_a.has(domaine):
			ajoutes.append(str(domaine))
			continue
		var branche_b: Dictionary = arbre_b[domaine] as Dictionary
		var stores_a: Dictionary = {}
		var branche_a: Dictionary = arbre_a[domaine] as Dictionary
		for store in branche_a.get("stores", []) as Array:
			stores_a[str((store as Dictionary).get("nom", ""))] = true
		for store in branche_b.get("stores", []) as Array:
			var nom: String = str((store as Dictionary).get("nom", ""))
			if not stores_a.has(nom):
				ajoutes.append(str(domaine) + "/" + nom)
	return {"ok": true, "resultat": {"ajoutes": ajoutes, "supprimes": supprimes, "changes": changes, "total": ajoutes.size() + supprimes.size() + changes.size()}, "error": ""}
func aide() -> Array:
	var methodes: Array = ["declarer_store(domaine: String, nom: String, taille: int, entrees: int) -> Dictionary", "carte() -> Dictionary", "export_texte(plafond_lignes: int = PLAFOND_EXPORT) -> Dictionary", "diff(carte_a: Dictionary, carte_b: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "memmapkit", "version": "1.3", "classe": "MemMapKit", "fichiers": ["addons/mandelkrafter/ai/core/mem_map.gd", "tests/memmap_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var m: MemMapKit = MemMapKit.new()
	var r1: Dictionary = m.declarer_store("agent", "cache_a", 100, 10)
	resultats.append({"nom": "declare_ok", "ok": bool(r1.get("ok", false))})
	var r2: Dictionary = m.declarer_store("MAUVAIS NOM", "x", 1, 1)
	resultats.append({"nom": "nom_invalide_refuse", "ok": not bool(r2.get("ok", true))})
	var r3: Dictionary = m.declarer_store("ui", "cache_b", -5, 1)
	resultats.append({"nom": "taille_negative_refusee", "ok": not bool(r3.get("ok", true))})
	m.declarer_store("ui", "cache_c", 200, 20)
	var c: Dictionary = m.carte()
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	resultats.append({"nom": "carte_totaux", "ok": int(res.get("total_taille", 0)) == 300 and int(res.get("total_entrees", 0)) == 30})
	var ex: Dictionary = m.export_texte()
	var ex_res: Dictionary = ex.get("resultat", {}) as Dictionary
	resultats.append({"nom": "export_texte", "ok": str(ex_res.get("texte", "")).length() > 10})
	var m2: MemMapKit = MemMapKit.new()
	m2.declarer_store("agent", "cache_a", 150, 10)
	m2.declarer_store("tests", "cache_d", 50, 5)
	var d: Dictionary = m.diff(c, m2.carte())
	var d_res: Dictionary = d.get("resultat", {}) as Dictionary
	resultats.append({"nom": "diff_changes", "ok": (d_res.get("changes", []) as Array).has("agent/cache_a")})
	resultats.append({"nom": "diff_ajoutes", "ok": (d_res.get("ajoutes", []) as Array).has("tests/cache_d")})
	var ex2: Dictionary = m.export_texte(0)
	resultats.append({"nom": "plafond_refuse", "ok": not bool(ex2.get("ok", true))})
	var tout_ok: bool = true
	for r in resultats:
		if not bool((r as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'
extends SceneTree

# Harnais headless pour MemMap (8 tests). Sans class_name. Sans reseau.

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/mem_map.gd").new()

func _verifier_declare() -> bool:
	var m: Object = _fabriquer()
	var r: Dictionary = m.declarer_store("agent", "cache", 100, 5)
	return bool(r.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var m: Object = _fabriquer()
	var r: Dictionary = m.declarer_store("Agent", "cache", 1, 1)
	return not bool(r.get("ok", true))

func _verifier_hors_bornes() -> bool:
	var m: Object = _fabriquer()
	var r1: Dictionary = m.declarer_store("agent", "cache", -1, 1)
	var r2: Dictionary = m.declarer_store("agent", "cache", 1, -1)
	return (not bool(r1.get("ok", true))) and (not bool(r2.get("ok", true)))

func _verifier_carte() -> bool:
	var m: Object = _fabriquer()
	m.declarer_store("agent", "cache_a", 100, 5)
	m.declarer_store("ui", "cache_b", 50, 2)
	var c: Dictionary = m.carte()
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	return int(res.get("total_taille", 0)) == 150 and int(res.get("total_entrees", 0)) == 7

func _verifier_export() -> bool:
	var m: Object = _fabriquer()
	m.declarer_store("agent", "cache", 100, 5)
	var ex: Dictionary = m.export_texte()
	var texte: String = str((ex.get("resultat", {}) as Dictionary).get("texte", ""))
	return texte.begins_with("CARTE MEMOIRE") and texte.contains("cache")

func _verifier_diff() -> bool:
	var m: Object = _fabriquer()
	m.declarer_store("agent", "cache", 100, 5)
	var c1: Dictionary = m.carte()
	m.declarer_store("agent", "cache", 120, 5)
	var d: Dictionary = m.diff(c1, m.carte())
	var res: Dictionary = d.get("resultat", {}) as Dictionary
	return (res.get("changes", []) as Array).size() == 1

func _verifier_diff_ajout_suppression() -> bool:
	var m: Object = _fabriquer()
	m.declarer_store("agent", "a", 1, 1)
	var c1: Dictionary = m.carte()
	var m2: Object = _fabriquer()
	m2.declarer_store("ui", "b", 1, 1)
	var d: Dictionary = m.diff(c1, m2.carte())
	var res: Dictionary = d.get("resultat", {}) as Dictionary
	return (res.get("supprimes", []) as Array).has("agent/a") and (res.get("ajoutes", []) as Array).has("ui/b")

func _verifier_self_test() -> bool:
	var m: Object = _fabriquer()
	var st: Dictionary = m.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["declare", _verifier_declare],
		["nom_invalide", _verifier_nom_invalide],
		["hors_bornes", _verifier_hors_bornes],
		["carte", _verifier_carte],
		["export", _verifier_export],
		["diff", _verifier_diff],
		["diff_ajout_suppression", _verifier_diff_ajout_suppression],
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
	print("memmap_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/mem_map.gd" $core
Write-FileUtf8 "tests/memmap_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/mem_map.gd", "tests/memmap_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[MEMMAPKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[MEMMAPKIT] termine."
