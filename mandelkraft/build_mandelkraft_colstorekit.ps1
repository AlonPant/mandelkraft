# ============================================================
# build_mandelkraft_colstorekit.ps1 - MONOLITHE COLSTORE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : stockage par colonnes en memoire : les lignes sont
#        rangees colonne par colonne, ajout par colonne, lecture
#        d une colonne, lecture d une ligne reconstituee, compte,
#        plafond de lignes.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/colstore.gd    (ColStore, class_name ColStoreKit)
#   - tests/colstore_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : colstore_ajoute, colstore_colonne
# Commande : /colstore
# Cles i18n : colstore.titre, colstore.ajoute, colstore.colonne, colstore.ligne
# Ligne TOOL protocolkit/uidocs :
#   colstore_ajoute(ligne) -> ajoute une ligne au stockage colonnes
#   colstore_colonne(nom) -> valeurs d une colonne
# COMMANDS cmdkit : colstore_ajoute, colstore_colonne ; menu ui : ColStore
# BRANCHE DISPATCH (agentcorekit) :
#   var colstore_path: String = "res://addons/mandelkrafter/ai/core/colstore.gd"
#   if not ResourceLoader.exists(colstore_path):
#       colstore_path = ""
#   "colstore_ajoute": if colstore_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-colstorekit
# title: Mandelkraft - ColStore v1.4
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
		Write-Host "[COLSTOREKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[COLSTOREKIT] ecrit : $RelPath"
}

$core = @'
class_name ColStoreKit
extends RefCounted

# ColStore : stockage par colonnes. Chaque cle de colonne garde
# un tableau de valeurs ; une ligne ajoutee complete les colonnes
# existantes (manquantes = chaine vide). Lecture par colonne ou
# par ligne reconstituee, plafond de lignes.

const PLAFOND_LIGNES: int = 500

var _colonnes: Dictionary = {}
var _n_lignes: int = 0

func _init() -> void:
	pass

func ajoute(ligne: Dictionary) -> Dictionary:
	if ligne.is_empty():
		return {"ok": false, "resultat": {}, "error": "ligne vide"}
	if _n_lignes >= PLAFOND_LIGNES:
		return {"ok": false, "resultat": {}, "error": "plafond de lignes atteint"}
	for cle in ligne.keys():
		var nom: String = str(cle)
		if not _colonnes.has(nom):
			_colonnes[nom] = []
			var tableau: Array = _colonnes[nom] as Array
			while tableau.size() < _n_lignes:
				tableau.append("")
		(_colonnes[nom] as Array).append(str(ligne[cle]))
	for nom in _colonnes.keys():
		var tableau: Array = _colonnes[nom] as Array
		while tableau.size() < _n_lignes + 1:
			tableau.append("")
	_n_lignes += 1
	return {"ok": true, "resultat": {"lignes": _n_lignes, "colonnes": _colonnes.size()}, "error": ""}

func colonne(nom: String) -> Dictionary:
	if not _colonnes.has(nom):
		return {"ok": false, "resultat": {}, "error": "colonne inconnue : " + nom}
	return {"ok": true, "resultat": {"valeurs": _colonnes[nom], "total": (_colonnes[nom] as Array).size()}, "error": ""}

func ligne(index: int) -> Dictionary:
	if index < 0 or index >= _n_lignes:
		return {"ok": false, "resultat": {}, "error": "index hors bornes : " + str(index)}
	var objet: Dictionary = {}
	for nom in _colonnes.keys():
		objet[nom] = str((_colonnes[nom] as Array)[index])
	return {"ok": true, "resultat": {"ligne": objet}, "error": ""}

func compte() -> Dictionary:
	return {"ok": true, "resultat": {"lignes": _n_lignes, "colonnes": _colonnes.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["ajoute(ligne: Dictionary) -> Dictionary", "colonne(nom: String) -> Dictionary", "ligne(index: int) -> Dictionary", "compte() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "colstorekit", "version": "1.3", "classe": "ColStoreKit", "fichiers": ["addons/mandelkrafter/ai/core/colstore.gd", "tests/colstore_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: ColStoreKit = ColStoreKit.new()
	var v1: Dictionary = k.ajoute({"nom": "alice", "age": "30"})
	resultats.append({"nom": "ajoute_ok", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("lignes", 0)) == 1})
	var v2: Dictionary = k.colonne("nom")
	var valeurs: Array = v2.get("resultat", {}).get("valeurs", []) as Array
	resultats.append({"nom": "colonne", "ok": bool(v2.get("ok", false)) and str(valeurs[0]) == "alice"})
	k.ajoute({"nom": "bob", "age": "25", "ville": "paris"})
	var v3: Dictionary = k.ligne(1)
	var ligne: Dictionary = v3.get("resultat", {}).get("ligne", {}) as Dictionary
	resultats.append({"nom": "ligne_reconstituee", "ok": str(ligne.get("ville", "")) == "paris" and str(ligne.get("nom", "")) == "bob"})
	k.ajoute({"nom": "carla"})
	var v4: Dictionary = k.colonne("age")
	var valeurs4: Array = v4.get("resultat", {}).get("valeurs", []) as Array
	resultats.append({"nom": "colonnes_croissantes", "ok": str(valeurs4[2]) == "" and valeurs4.size() == 3})
	resultats.append({"nom": "compte", "ok": int(k.compte().get("resultat", {}).get("lignes", 0)) == 3})
	resultats.append({"nom": "vide_refuse", "ok": not bool(k.ajoute({}).get("ok", true))})
	resultats.append({"nom": "colonne_inconnue", "ok": not bool(k.colonne("xyz").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour ColStore (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/colstore.gd").new()

func _verifier_ajoute_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute({"nom": "alice", "age": "30"})
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("lignes", 0)) == 1

func _verifier_colonne() -> bool:
	var r: Object = _fabriquer()
	r.ajoute({"nom": "alice"})
	var v: Dictionary = r.colonne("nom")
	var valeurs: Array = v.get("resultat", {}).get("valeurs", []) as Array
	return bool(v.get("ok", false)) and str(valeurs[0]) == "alice"

func _verifier_ligne_reconstituee() -> bool:
	var r: Object = _fabriquer()
	r.ajoute({"nom": "alice"})
	r.ajoute({"nom": "bob", "ville": "paris"})
	var v: Dictionary = r.ligne(1)
	var ligne: Dictionary = v.get("resultat", {}).get("ligne", {}) as Dictionary
	return str(ligne.get("ville", "")) == "paris" and str(ligne.get("nom", "")) == "bob"

func _verifier_colonnes_croissantes() -> bool:
	var r: Object = _fabriquer()
	r.ajoute({"nom": "alice", "age": "30"})
	r.ajoute({"nom": "bob"})
	var v: Dictionary = r.colonne("age")
	var valeurs: Array = v.get("resultat", {}).get("valeurs", []) as Array
	return str(valeurs[1]) == "" and valeurs.size() == 2

func _verifier_compte() -> bool:
	var r: Object = _fabriquer()
	r.ajoute({"a": "1"})
	r.ajoute({"a": "2"})
	var v: Dictionary = r.compte()
	return int(v.get("resultat", {}).get("lignes", 0)) == 2

func _verifier_vide_refuse() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute({})
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/colstore.gd").new()
	var dernier: Dictionary = {}
	for i in range(501):
		dernier = r.ajoute({"i": str(i)})
	return not bool(dernier.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajoute_ok", _verifier_ajoute_ok],
		["colonne", _verifier_colonne],
		["ligne_reconstituee", _verifier_ligne_reconstituee],
		["colonnes_croissantes", _verifier_colonnes_croissantes],
		["compte", _verifier_compte],
		["vide_refuse", _verifier_vide_refuse],
		["plafond", _verifier_plafond],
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
	print("colstore_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/colstore.gd" $core
Write-FileUtf8 "tests/colstore_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/colstore.gd", "tests/colstore_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[COLSTOREKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[COLSTOREKIT] termine."
