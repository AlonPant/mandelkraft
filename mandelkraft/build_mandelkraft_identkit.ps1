# ============================================================
# build_mandelkraft_identkit.ps1 - MONOLITHE IDENT v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : identifiants courts : cle unique par entree (hash
#        simple de la chaine), meme chaine = meme cle, deux
#        chaines differentes ont des cles differentes dans la
#        limite du hachage, journal plafonne, chaine vide refusee.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/ident.gd    (Ident, class_name IdentKit)
#   - tests/ident_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : ident_cle, ident_verifie
# Commande : /ident
# Cles i18n : ident.titre, ident.cle, ident.unique, ident.verifie
# Ligne TOOL protocolkit/uidocs :
#   ident_cle(chaine) -> cle numerique stable d une chaine
#   ident_verifie(chaine, cle) -> teste si une cle correspond
# COMMANDS cmdkit : ident_cle, ident_verifie ; menu ui : Ident
# BRANCHE DISPATCH (agentcorekit) :
#   var ident_path: String = "res://addons/mandelkrafter/ai/core/ident.gd"
#   if not ResourceLoader.exists(ident_path):
#       ident_path = ""
#   "ident_cle": if ident_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-identkit
# title: Mandelkraft - Ident v1.4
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
		Write-Host "[IDENTKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[IDENTKIT] ecrit : $RelPath"
}

$core = @'
class_name IdentKit
extends RefCounted

# Ident : cles numeriques stables pour les entrees. Hash simple
# (somme ponderee des caracteres modulo un nombre premier).
# Meme chaine = meme cle. Verification chaine/cle disponible.
# Journal plafonne des cles produites.

const PREMIER: int = 2147483647
const PLAFOND_JOURNAL: int = 100

var _journal: Array = []

func _init() -> void:
	pass

func cle(chaine: String) -> Dictionary:
	if chaine.length() < 1 or chaine.length() > 200:
		return {"ok": false, "resultat": {}, "error": "chaine invalide"}
	var h: int = 0
	var i: int = 0
	while i < chaine.length():
		h = (h * 31 + chaine.unicode_at(i)) % PREMIER
		i += 1
	if h == 0:
		h = 1
	_journal.append({"chaine": chaine, "cle": h})
	while _journal.size() > PLAFOND_JOURNAL:
		_journal.pop_front()
	return {"ok": true, "resultat": {"chaine": chaine, "cle": h}, "error": ""}

func verifie(chaine: String, cle_attendue: int) -> Dictionary:
	var v: Dictionary = cle(chaine)
	if not bool(v.get("ok", false)):
		return v
	var ok: bool = int(v.get("resultat", {}).get("cle", 0)) == cle_attendue
	return {"ok": true, "resultat": {"correspond": ok}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["cle(chaine: String) -> Dictionary", "verifie(chaine: String, cle_attendue: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "identkit", "version": "1.3", "classe": "IdentKit", "fichiers": ["addons/mandelkrafter/ai/core/ident.gd", "tests/ident_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: IdentKit = IdentKit.new()
	var c1: Dictionary = k.cle("fichier_alpha")
	resultats.append({"nom": "cle_stable", "ok": bool(c1.get("ok", false)) and int(c1.get("resultat", {}).get("cle", 0)) > 0})
	var c2: Dictionary = k.cle("fichier_alpha")
	resultats.append({"nom": "cle_stable_bis", "ok": int(c1.get("resultat", {}).get("cle", 0)) == int(c2.get("resultat", {}).get("cle", 0))})
	var c3: Dictionary = k.cle("fichier_beta")
	resultats.append({"nom": "cles_differentes", "ok": int(c3.get("resultat", {}).get("cle", 0)) != int(c1.get("resultat", {}).get("cle", 0))})
	resultats.append({"nom": "chaine_vide", "ok": not bool(k.cle("").get("ok", true))})
	resultats.append({"nom": "verifie_ok", "ok": bool(k.verifie("fichier_alpha", int(c1.get("resultat", {}).get("cle", 0))).get("resultat", {}).get("correspond", false))})
	resultats.append({"nom": "verifie_ko", "ok": not bool(k.verifie("fichier_alpha", 12345).get("resultat", {}).get("correspond", true))})
	var maj: Dictionary = k.cle("Fichier_Alpha")
	resultats.append({"nom": "casse", "ok": int(maj.get("resultat", {}).get("cle", 0)) != int(c1.get("resultat", {}).get("cle", 0))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour Ident (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/ident.gd").new()

func _verifier_cle_stable() -> bool:
	var r: Object = _fabriquer()
	var c1: Dictionary = r.cle("fichier_alpha")
	var c2: Dictionary = r.cle("fichier_alpha")
	return int(c1.get("resultat", {}).get("cle", 0)) == int(c2.get("resultat", {}).get("cle", 0))

func _verifier_cles_differentes() -> bool:
	var r: Object = _fabriquer()
	var c1: Dictionary = r.cle("fichier_alpha")
	var c2: Dictionary = r.cle("fichier_beta")
	return int(c1.get("resultat", {}).get("cle", 0)) != int(c2.get("resultat", {}).get("cle", 0))

func _verifier_chaine_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.cle("")
	return not bool(v.get("ok", true))

func _verifier_verifie_ok() -> bool:
	var r: Object = _fabriquer()
	var c: Dictionary = r.cle("fichier_alpha")
	var v: Dictionary = r.verifie("fichier_alpha", int(c.get("resultat", {}).get("cle", 0)))
	return bool(v.get("resultat", {}).get("correspond", false))

func _verifier_verifie_ko() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie("fichier_alpha", 12345)
	return not bool(v.get("resultat", {}).get("correspond", true))

func _verifier_casse() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.cle("alpha")
	var b: Dictionary = r.cle("Alpha")
	return int(a.get("resultat", {}).get("cle", 0)) != int(b.get("resultat", {}).get("cle", 0))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 100:
		r.cle("c" + str(i))
		i += 1
	var v: Dictionary = r.cle("de_trop")
	return bool(v.get("ok", false))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["cle_stable", _verifier_cle_stable],
		["cles_differentes", _verifier_cles_differentes],
		["chaine_vide", _verifier_chaine_vide],
		["verifie_ok", _verifier_verifie_ok],
		["verifie_ko", _verifier_verifie_ko],
		["casse", _verifier_casse],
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
	print("ident_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/ident.gd" $core
Write-FileUtf8 "tests/ident_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/ident.gd", "tests/ident_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[IDENTKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[IDENTKIT] termine."
