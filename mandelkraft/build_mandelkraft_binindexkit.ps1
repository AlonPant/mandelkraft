# ============================================================
# build_mandelkraft_binindexkit.ps1 - MONOLITHE BININDEX v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : index binaire de presence : chaque cle enregistree est
#        marquee presente ou absente (bit), compte des presents,
#        liste des absents dans un intervalle, bascule d etat,
#        plafond de cles.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/bin_index.gd    (BinIndex, class_name BinindexKit)
#   - tests/bin_index_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : binindex_marque, binindex_presents
# Commande : /binindex
# Cles i18n : binindex.titre, binindex.present, binindex.absent, binindex.bascule
# Ligne TOOL protocolkit/uidocs :
#   binindex_marque(cle, present) -> marque une cle
#   binindex_presents() -> cles marquees presentes
# COMMANDS cmdkit : binindex_marque, binindex_presents ; menu ui : BinIndex
# BRANCHE DISPATCH (agentcorekit) :
#   var binindex_path: String = "res://addons/mandelkrafter/ai/core/bin_index.gd"
#   if not ResourceLoader.exists(binindex_path):
#       binindex_path = ""
#   "binindex_marque": if binindex_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-binindexkit
# title: Mandelkraft - BinIndex v1.4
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
		Write-Host "[BININDEXKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[BININDEXKIT] ecrit : $RelPath"
}

$core = @'
class_name BinindexKit
extends RefCounted

# BinIndex : index binaire de presence. Chaque cle enregistree
# porte un bit present / absent. Bascule d etat, compte des
# presents, liste des absents dans un intervalle d index, plafond.

const PLAFOND: int = 200

var _bits: Dictionary = {}
var _ordre: Array = []

func _init() -> void:
	pass

func _est_cle_valide(cle: String) -> bool:
	if cle.length() < 1 or cle.length() > 64:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(cle) != null

func marque(cle: String, present: bool) -> Dictionary:
	if not _est_cle_valide(cle):
		return {"ok": false, "resultat": {}, "error": "cle invalide : " + cle}
	if not _bits.has(cle):
		if _bits.size() >= PLAFOND:
			return {"ok": false, "resultat": {}, "error": "plafond de cles atteint"}
		_ordre.append(cle)
	_bits[cle] = present
	return {"ok": true, "resultat": {"cle": cle, "present": present, "total": _bits.size()}, "error": ""}

func bascule(cle: String) -> Dictionary:
	if not _bits.has(cle):
		return {"ok": false, "resultat": {}, "error": "cle inconnue : " + cle}
	var nouveau: bool = not bool(_bits[cle])
	_bits[cle] = nouveau
	return {"ok": true, "resultat": {"cle": cle, "present": nouveau}, "error": ""}

func presents() -> Dictionary:
	var liste: Array = []
	for cle in _ordre:
		if bool(_bits[cle]):
			liste.append(cle)
	return {"ok": true, "resultat": {"cles": liste, "total": liste.size()}, "error": ""}

func absents(depuis: int, jusqu_a: int) -> Dictionary:
	if depuis < 0 or jusqu_a > _ordre.size() or depuis > jusqu_a:
		return {"ok": false, "resultat": {}, "error": "intervalle invalide"}
	var liste: Array = []
	var i: int = depuis
	while i < jusqu_a:
		var cle: String = str(_ordre[i])
		if not bool(_bits[cle]):
			liste.append(cle)
		i += 1
	return {"ok": true, "resultat": {"cles": liste, "total": liste.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["marque(cle: String, present: bool) -> Dictionary", "bascule(cle: String) -> Dictionary", "presents() -> Dictionary", "absents(depuis: int, jusqu_a: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "binindexkit", "version": "1.3", "classe": "BinindexKit", "fichiers": ["addons/mandelkrafter/ai/core/bin_index.gd", "tests/bin_index_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: BinindexKit = BinindexKit.new()
	var v1: Dictionary = k.marque("a", true)
	resultats.append({"nom": "marque_ok", "ok": bool(v1.get("ok", false))})
	resultats.append({"nom": "present_absent", "ok": bool(k.presents().get("resultat", {}).get("cles", []).has("a"))})
	var v2: Dictionary = k.bascule("a")
	resultats.append({"nom": "bascule", "ok": bool(v2.get("ok", false)) and not bool(v2.get("resultat", {}).get("present", true))})
	k.marque("b", true)
	k.marque("c", false)
	var v3: Dictionary = k.presents()
	resultats.append({"nom": "presents", "ok": int(v3.get("resultat", {}).get("total", 0)) == 1 and str((v3.get("resultat", {}).get("cles", [])[0] as String)) == "b"})
	k.marque("d", false)
	var v4: Dictionary = k.absents(1, 4)
	resultats.append({"nom": "absents_intervalle", "ok": int(v4.get("resultat", {}).get("total", 0)) == 2})
	var v5: Dictionary = k.marque("a", true)
	resultats.append({"nom": "doublon_ok", "ok": bool(v5.get("ok", false)) and int(v5.get("resultat", {}).get("total", 0)) == 4})
	var v6: Dictionary = k.marque("mauvaise cle!", true)
	resultats.append({"nom": "cle_invalide", "ok": not bool(v6.get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour BinIndex (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/bin_index.gd").new()

func _verifier_marque_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.marque("a", true)
	return bool(v.get("ok", false))

func _verifier_present_absent() -> bool:
	var r: Object = _fabriquer()
	r.marque("a", true)
	var v: Dictionary = r.presents()
	var cles: Array = v.get("resultat", {}).get("cles", []) as Array
	return cles.has("a")

func _verifier_bascule() -> bool:
	var r: Object = _fabriquer()
	r.marque("a", true)
	var v: Dictionary = r.bascule("a")
	return bool(v.get("ok", false)) and not bool(v.get("resultat", {}).get("present", true))

func _verifier_presents() -> bool:
	var r: Object = _fabriquer()
	r.marque("a", false)
	r.marque("b", true)
	var v: Dictionary = r.presents()
	return int(v.get("resultat", {}).get("total", 0)) == 1

func _verifier_absents_intervalle() -> bool:
	var r: Object = _fabriquer()
	r.marque("a", true)
	r.marque("b", false)
	r.marque("c", true)
	r.marque("d", false)
	var v: Dictionary = r.absents(0, 4)
	return int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_doublon_ok() -> bool:
	var r: Object = _fabriquer()
	r.marque("a", true)
	var v: Dictionary = r.marque("a", false)
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("total", 0)) == 1

func _verifier_cle_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.marque("mauvaise cle!", true)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["marque_ok", _verifier_marque_ok],
		["present_absent", _verifier_present_absent],
		["bascule", _verifier_bascule],
		["presents", _verifier_presents],
		["absents_intervalle", _verifier_absents_intervalle],
		["doublon_ok", _verifier_doublon_ok],
		["cle_invalide", _verifier_cle_invalide],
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
	print("binindex_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/bin_index.gd" $core
Write-FileUtf8 "tests/bin_index_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/bin_index.gd", "tests/bin_index_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[BININDEXKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[BININDEXKIT] termine."
