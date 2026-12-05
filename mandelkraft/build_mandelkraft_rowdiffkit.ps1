# ============================================================
# build_mandelkraft_rowdiffkit.ps1 - MONOLITHE ROWDIFF v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : comparaison de deux tableaux de dictionnaires par cle
#        primaire : lignes ajoutees, supprimees, modifiees (avec
#        les champs changes), bilan compte, cle primaire obligatoire.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/row_diff.gd    (RowDiff, class_name RowdiffKit)
#   - tests/row_diff_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : rowdiff_compare, rowdiff_bilan
# Commande : /rowdiff
# Cles i18n : rowdiff.titre, rowdiff.ajoute, rowdiff.modifie, rowdiff.supprime
# Ligne TOOL protocolkit/uidocs :
#   rowdiff_compare(avant, apres, cle) -> diff par cle primaire
#   rowdiff_bilan() -> bilan compte du dernier passage
# COMMANDS cmdkit : rowdiff_compare, rowdiff_bilan ; menu ui : RowDiff
# BRANCHE DISPATCH (agentcorekit) :
#   var rowdiff_path: String = "res://addons/mandelkrafter/ai/core/row_diff.gd"
#   if not ResourceLoader.exists(rowdiff_path):
#       rowdiff_path = ""
#   "rowdiff_compare": if rowdiff_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-rowdiffkit
# title: Mandelkraft - RowDiff v1.4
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
		Write-Host "[ROWDIFFKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[ROWDIFFKIT] ecrit : $RelPath"
}

$core = @'
class_name RowdiffKit
extends RefCounted

# RowDiff : comparaison de deux tableaux de dictionnaires par cle
# primaire. Lignes ajoutees, supprimees, modifiees (liste des
# champs changes). Doublons de cle primaire refuses. Bilan compte.

var _dernier_bilan: Dictionary = {}

func _init() -> void:
	pass

func _indexe(lignes: Array, cle: String) -> Dictionary:
	var index: Dictionary = {}
	for l in lignes:
		var ligne: Dictionary = l as Dictionary
		if not ligne.has(cle):
			return {}
		var identifiant: String = str(ligne[cle])
		if index.has(identifiant):
			return {}
		index[identifiant] = ligne
	return index

func compare(avant: Array, apres: Array, cle: String) -> Dictionary:
	if cle.length() < 1:
		return {"ok": false, "resultat": {}, "error": "cle primaire vide"}
	var index_avant: Dictionary = _indexe(avant, cle)
	if index_avant.is_empty() and avant.size() > 0:
		return {"ok": false, "resultat": {}, "error": "cle primaire absente ou dupliquee dans avant"}
	var index_apres: Dictionary = _indexe(apres, cle)
	if index_apres.is_empty() and apres.size() > 0:
		return {"ok": false, "resultat": {}, "error": "cle primaire absente ou dupliquee dans apres"}
	var ajoutees: Array = []
	var supprimees: Array = []
	var modifiees: Array = []
	for identifiant in index_apres.keys():
		if not index_avant.has(identifiant):
			ajoutees.append(identifiant)
			continue
		var ligne_avant: Dictionary = index_avant[identifiant] as Dictionary
		var ligne_apres: Dictionary = index_apres[identifiant] as Dictionary
		var champs_changes: Array = []
		for champ in ligne_apres.keys():
			if not ligne_avant.has(champ) or str(ligne_avant[champ]) != str(ligne_apres[champ]):
				champs_changes.append(str(champ))
		if champs_changes.size() > 0:
			modifiees.append({"cle": identifiant, "champs": champs_changes})
	for identifiant in index_avant.keys():
		if not index_apres.has(identifiant):
			supprimees.append(identifiant)
	_dernier_bilan = {"ajoutees": ajoutees.size(), "supprimees": supprimees.size(), "modifiees": modifiees.size()}
	return {"ok": true, "resultat": {"ajoutees": ajoutees, "supprimees": supprimees, "modifiees": modifiees, "bilan": _dernier_bilan}, "error": ""}

func bilan() -> Dictionary:
	return {"ok": true, "resultat": _dernier_bilan, "error": ""}

func aide() -> Array:
	var methodes: Array = ["compare(avant: Array, apres: Array, cle: String) -> Dictionary", "bilan() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "rowdiffkit", "version": "1.3", "classe": "RowdiffKit", "fichiers": ["addons/mandelkrafter/ai/core/row_diff.gd", "tests/row_diff_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: RowdiffKit = RowdiffKit.new()
	var avant: Array = [{"id": "1", "nom": "alice"}, {"id": "2", "nom": "bob"}]
	var apres: Array = [{"id": "2", "nom": "bob"}, {"id": "3", "nom": "carla"}, {"id": "1", "nom": "alice2"}]
	var v1: Dictionary = k.compare(avant, apres, "id")
	var r1: Dictionary = v1.get("resultat", {}) as Dictionary
	resultats.append({"nom": "ajoutes", "ok": (r1.get("ajoutees", []) as Array).has("3")})
	resultats.append({"nom": "modifiees", "ok": int((r1.get("modifiees", []) as Array).size()) == 1 and ((r1.get("modifiees", [])[0] as Dictionary).get("champs", []) as Array).has("nom")})
	var v2: Dictionary = k.compare(apres, avant, "id")
	resultats.append({"nom": "supprimees", "ok": (v2.get("resultat", {}).get("supprimees", []) as Array).has("3")})
	var v3: Dictionary = k.compare(avant, avant.duplicate(true), "id")
	var r3: Dictionary = v3.get("resultat", {}) as Dictionary
	resultats.append({"nom": "sans_changement", "ok": int(r3.get("bilan", {}).get("ajoutees", 1)) == 0 and int(r3.get("bilan", {}).get("modifiees", 1)) == 0 and int(r3.get("bilan", {}).get("supprimees", 1)) == 0})
	var sans_cle: Array = [{"nom": "alice"}]
	resultats.append({"nom": "cle_primaire_manquante", "ok": not bool(k.compare(sans_cle, [], "id").get("ok", true))})
	var doublon: Array = [{"id": "1"}, {"id": "1"}]
	resultats.append({"nom": "doublon_refuse", "ok": not bool(k.compare(doublon, [], "id").get("ok", true))})
	resultats.append({"nom": "bilan", "ok": int(k.bilan().get("resultat", {}).get("modifiees", 9)) == 0})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour RowDiff (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/row_diff.gd").new()

func _verifier_ajoutes() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare([{"id": "1"}], [{"id": "1"}, {"id": "2"}], "id")
	return (v.get("resultat", {}).get("ajoutees", []) as Array).has("2")

func _verifier_supprimees() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare([{"id": "1"}, {"id": "2"}], [{"id": "1"}], "id")
	return (v.get("resultat", {}).get("supprimees", []) as Array).has("2")

func _verifier_modifiees() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare([{"id": "1", "nom": "a"}], [{"id": "1", "nom": "b"}], "id")
	var modifiees: Array = v.get("resultat", {}).get("modifiees", []) as Array
	return modifiees.size() == 1 and ((modifiees[0] as Dictionary).get("champs", []) as Array).has("nom")

func _verifier_sans_changement() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare([{"id": "1"}], [{"id": "1"}], "id")
	var bilan: Dictionary = v.get("resultat", {}).get("bilan", {}) as Dictionary
	return int(bilan.get("ajoutees", 1)) == 0 and int(bilan.get("modifiees", 1)) == 0 and int(bilan.get("supprimees", 1)) == 0

func _verifier_cle_primaire_manquante() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare([{"nom": "a"}], [], "id")
	return not bool(v.get("ok", true))

func _verifier_doublon_refuse() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare([{"id": "1"}, {"id": "1"}], [], "id")
	return not bool(v.get("ok", true))

func _verifier_bilan() -> bool:
	var r: Object = _fabriquer()
	r.compare([{"id": "1"}], [{"id": "1"}, {"id": "2"}], "id")
	var b: Dictionary = r.bilan()
	return int(b.get("resultat", {}).get("ajoutees", 0)) == 1

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajoutes", _verifier_ajoutes],
		["supprimees", _verifier_supprimees],
		["modifiees", _verifier_modifiees],
		["sans_changement", _verifier_sans_changement],
		["cle_primaire_manquante", _verifier_cle_primaire_manquante],
		["doublon_refuse", _verifier_doublon_refuse],
		["bilan", _verifier_bilan],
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
	print("rowdiff_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/row_diff.gd" $core
Write-FileUtf8 "tests/row_diff_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/row_diff.gd", "tests/row_diff_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[ROWDIFFKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[ROWDIFFKIT] termine."
