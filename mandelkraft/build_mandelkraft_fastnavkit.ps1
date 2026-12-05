# ============================================================
# build_mandelkraft_fastnavkit.ps1 - MONOLITHE FASTNAV v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : navigation rapide : index de raccourcis (touche ->
#        cible), enregistrement, resolution, conflits refuses
#        (une touche = une cible), suppression, liste triee.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/fast_nav.gd    (FastNav, class_name FastnavKit)
#   - tests/fast_nav_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : fastnav_resout, fastnav_enregistre
# Commande : /fastnav
# Cles i18n : fastnav.titre, fastnav.raccourci, fastnav.cible, fastnav.conflit
# Ligne TOOL protocolkit/uidocs :
#   fastnav_resout(touche) -> cible associee au raccourci
#   fastnav_enregistre(touche, cible) -> enregistre un raccourci
# COMMANDS cmdkit : fastnav_resout, fastnav_enregistre ; menu ui : FastNav
# BRANCHE DISPATCH (agentcorekit) :
#   var fastnav_path: String = "res://addons/mandelkrafter/ai/core/fast_nav.gd"
#   if not ResourceLoader.exists(fastnav_path):
#       fastnav_path = ""
#   "fastnav_resout": if fastnav_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-fastnavkit
# title: Mandelkraft - FastNav v1.4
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
		Write-Host "[FASTNAVKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[FASTNAVKIT] ecrit : $RelPath"
}

$core = @'
class_name FastnavKit
extends RefCounted

# FastNav : navigation rapide. Index de raccourcis touche ->
# cible. Conflits refuses (une touche = une cible) sauf
# reassociation explicite. Cibles validees, liste triee.

const PLAFOND: int = 50

var _raccourcis: Dictionary = {}

func _init() -> void:
	pass

func _est_touche_valide(touche: String) -> bool:
	if touche.length() < 1 or touche.length() > 12:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9]+$")
	return regex.search(touche) != null

func _est_cible_valide(cible: String) -> bool:
	if cible.length() < 1 or cible.length() > 64:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_./-]+$")
	return regex.search(cible) != null

func enregistre(touche: String, cible: String, reassocie: bool = false) -> Dictionary:
	if not _est_touche_valide(touche):
		return {"ok": false, "resultat": {}, "error": "touche invalide : " + touche}
	if not _est_cible_valide(cible):
		return {"ok": false, "resultat": {}, "error": "cible invalide : " + cible}
	if _raccourcis.has(touche) and not reassocie:
		return {"ok": false, "resultat": {}, "error": "conflit de raccourci : " + touche}
	if _raccourcis.size() >= PLAFOND and not _raccourcis.has(touche):
		return {"ok": false, "resultat": {}, "error": "plafond de raccourcis atteint"}
	_raccourcis[touche] = cible
	return {"ok": true, "resultat": {"touche": touche, "cible": cible, "total": _raccourcis.size()}, "error": ""}

func resout(touche: String) -> Dictionary:
	if not _raccourcis.has(touche):
		return {"ok": true, "resultat": {"cible": "", "trouve": false}, "error": ""}
	return {"ok": true, "resultat": {"cible": str(_raccourcis[touche]), "trouve": true}, "error": ""}

func supprime(touche: String) -> Dictionary:
	if not _raccourcis.has(touche):
		return {"ok": false, "resultat": {}, "error": "raccourci inconnu : " + touche}
	_raccourcis.erase(touche)
	return {"ok": true, "resultat": {"touche": touche}, "error": ""}

func liste() -> Dictionary:
	var touches: Array = _raccourcis.keys()
	var trie: Array = []
	for t in touches:
		trie.append(str(t))
	var n: int = trie.size()
	var i: int = 0
	while i < n:
		var j: int = i + 1
		while j < n:
			if str(trie[j]) < str(trie[i]):
				var tmp = trie[i]
				trie[i] = trie[j]
				trie[j] = tmp
			j += 1
		i += 1
	return {"ok": true, "resultat": {"touches": trie, "total": trie.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["enregistre(touche: String, cible: String, reassocie: bool = false) -> Dictionary", "resout(touche: String) -> Dictionary", "supprime(touche: String) -> Dictionary", "liste() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "fastnavkit", "version": "1.3", "classe": "FastnavKit", "fichiers": ["addons/mandelkrafter/ai/core/fast_nav.gd", "tests/fast_nav_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: FastnavKit = FastnavKit.new()
	var v1: Dictionary = k.enregistre("g", "fichiers/grep")
	resultats.append({"nom": "enregistre_resout", "ok": bool(v1.get("ok", false)) and str(k.resout("g").get("resultat", {}).get("cible", "")) == "fichiers/grep"})
	var v2: Dictionary = k.enregistre("g", "autre/cible")
	resultats.append({"nom": "conflit", "ok": not bool(v2.get("ok", true))})
	k.enregistre("t", "outils/tests")
	var v3: Dictionary = k.supprime("t")
	resultats.append({"nom": "supprime", "ok": bool(v3.get("ok", false)) and not bool(k.resout("t").get("resultat", {}).get("trouve", true))})
	resultats.append({"nom": "inconnue", "ok": not bool(k.resout("z").get("resultat", {}).get("trouve", true))})
	resultats.append({"nom": "touche_invalide", "ok": not bool(k.enregistre("ctrl+g", "x").get("ok", true))})
	resultats.append({"nom": "cible_invalide", "ok": not bool(k.enregistre("x", "mauvaise cible!").get("ok", true))})
	var v4: Dictionary = k.enregistre("g", "nouvelle/cible", true)
	resultats.append({"nom": "reassociation", "ok": bool(v4.get("ok", false)) and str(k.resout("g").get("resultat", {}).get("cible", "")) == "nouvelle/cible"})
	resultats.append({"nom": "liste", "ok": int(k.liste().get("resultat", {}).get("total", 0)) == 1 and str((k.liste().get("resultat", {}).get("touches", [])[0] as String)) == "g"})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour FastNav (9 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/fast_nav.gd").new()

func _verifier_enregistre_resout() -> bool:
	var r: Object = _fabriquer()
	r.enregistre("g", "fichiers/grep")
	var v: Dictionary = r.resout("g")
	return bool(v.get("resultat", {}).get("trouve", false)) and str(v.get("resultat", {}).get("cible", "")) == "fichiers/grep"

func _verifier_conflit() -> bool:
	var r: Object = _fabriquer()
	r.enregistre("g", "a")
	var v: Dictionary = r.enregistre("g", "b")
	return not bool(v.get("ok", true))

func _verifier_supprime() -> bool:
	var r: Object = _fabriquer()
	r.enregistre("g", "a")
	var v: Dictionary = r.supprime("g")
	return bool(v.get("ok", false))

func _verifier_inconnue() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.resout("z")
	return not bool(v.get("resultat", {}).get("trouve", true))

func _verifier_touche_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.enregistre("ctrl+g", "x")
	return not bool(v.get("ok", true))

func _verifier_cible_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.enregistre("x", "mauvaise cible!")
	return not bool(v.get("ok", true))

func _verifier_reassociation() -> bool:
	var r: Object = _fabriquer()
	r.enregistre("g", "a")
	var v: Dictionary = r.enregistre("g", "b", true)
	return bool(v.get("ok", false)) and str(r.resout("g").get("resultat", {}).get("cible", "")) == "b"

func _verifier_liste() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.liste()
	return bool(v.get("ok", false))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["enregistre_resout", _verifier_enregistre_resout],
		["conflit", _verifier_conflit],
		["supprime", _verifier_supprime],
		["inconnue", _verifier_inconnue],
		["touche_invalide", _verifier_touche_invalide],
		["cible_invalide", _verifier_cible_invalide],
		["reassociation", _verifier_reassociation],
		["liste", _verifier_liste],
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
	print("fastnav_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/fast_nav.gd" $core
Write-FileUtf8 "tests/fast_nav_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/fast_nav.gd", "tests/fast_nav_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[FASTNAVKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[FASTNAVKIT] termine."
