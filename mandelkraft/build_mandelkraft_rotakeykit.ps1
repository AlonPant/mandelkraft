# ============================================================
# build_mandelkraft_rotakeykit.ps1 - MONOLITHE ROTAKEY v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : rotation de cles : cles etiquetees avec date de
#        creation, la rotation genere une nouvelle cle (graine
#        injectable), garde N generations, verifie qu une cle
#        est bien la cle active.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/rotakey.gd    (RotaKey, class_name RotaKeyKit)
#   - tests/rotakey_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : rotakey_active, rotakey_rotation
# Commande : /rotakey
# Cles i18n : rotakey.titre, rotakey.rotation, rotakey.active, rotakey.expire
# Ligne TOOL protocolkit/uidocs :
#   rotakey_active() -> cle active courante
#   rotakey_rotation() -> genere une nouvelle generation de cle
# COMMANDS cmdkit : rotakey_active, rotakey_rotation ; menu ui : RotaKey
# BRANCHE DISPATCH (agentcorekit) :
#   var rotakey_path: String = "res://addons/mandelkrafter/ai/core/rotakey.gd"
#   if not ResourceLoader.exists(rotakey_path):
#       rotakey_path = ""
#   "rotakey_active": if rotakey_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-rotakeykit
# title: Mandelkraft - RotaKey v1.4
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
		Write-Host "[ROTAKEYKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[ROTAKEYKIT] ecrit : $RelPath"
}

$core = @'
class_name RotaKeyKit
extends RefCounted

# RotaKey : rotation de cles. Chaque generation porte une etiquette
# et une date de creation ; la rotation genere une nouvelle cle
# a partir d une graine deterministe, ne garde que N generations,
# et la verification distingue cle active, ancienne et inconnue.

const GENERATIONS_MAX: int = 3
const LONGUEUR_CLE: int = 16

var _historique: Array = []
var _graine: int

func _init(graine: int = 1) -> void:
	_graine = graine
	_rotation_interne("init")

func _suivant() -> int:
	_graine = (_graine * 1103515245 + 12345) % 2147483648
	return _graine

func _rotation_interne(etiquette: String) -> void:
	var caracteres: String = "abcdef0123456789"
	var cle: String = ""
	for i in range(LONGUEUR_CLE):
		cle += caracteres[_suivant() % caracteres.length()]
	_historique.append({"cle": cle, "etiquette": etiquette, "creation": _historique.size() + 1})
	while _historique.size() > GENERATIONS_MAX:
		_historique.pop_front()

func rotation() -> Dictionary:
	_rotation_interne("rotation_" + str(_historique.size() + 1))
	var active: Dictionary = _historique[_historique.size() - 1] as Dictionary
	return {"ok": true, "resultat": {"cle": str(active.get("cle", "")), "etiquette": str(active.get("etiquette", ""))}, "error": ""}

func active() -> Dictionary:
	if _historique.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucune cle"}
	var active: Dictionary = _historique[_historique.size() - 1] as Dictionary
	return {"ok": true, "resultat": {"cle": str(active.get("cle", "")), "etiquette": str(active.get("etiquette", ""))}, "error": ""}

func verifie(cle: String) -> Dictionary:
	if cle.length() < 1:
		return {"ok": false, "resultat": {}, "error": "cle vide"}
	var i: int = _historique.size() - 1
	while i >= 0:
		var entree: Dictionary = _historique[i] as Dictionary
		if str(entree.get("cle", "")) == cle:
			if i == _historique.size() - 1:
				return {"ok": true, "resultat": {"statut": "active"}, "error": ""}
			return {"ok": true, "resultat": {"statut": "expiree"}, "error": ""}
		i -= 1
	return {"ok": true, "resultat": {"statut": "inconnue"}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["rotation() -> Dictionary", "active() -> Dictionary", "verifie(cle: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "rotakeykit", "version": "1.3", "classe": "RotaKeyKit", "fichiers": ["addons/mandelkrafter/ai/core/rotakey.gd", "tests/rotakey_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var a: RotaKeyKit = RotaKeyKit.new(7)
	var b: RotaKeyKit = RotaKeyKit.new(7)
	var v1: Dictionary = a.active()
	resultats.append({"nom": "premiere_cle", "ok": bool(v1.get("ok", false)) and (v1.get("resultat", {}).get("etiquette", "x") as String) == "rotation_1"})
	var c1: String = v1.get("resultat", {}).get("cle", "") as String
	var v2: Dictionary = a.rotation()
	var c2: String = v2.get("resultat", {}).get("cle", "") as String
	resultats.append({"nom": "rotation", "ok": bool(v2.get("ok", false)) and c2 != c1})
	a.rotation()
	a.rotation()
	var statut1: String = a.verifie(c1).get("resultat", {}).get("statut", "") as String
	resultats.append({"nom": "garde_generations", "ok": statut1 == "inconnue"})
	var v4: Dictionary = a.verifie(c2)
	resultats.append({"nom": "cle_active", "ok": (v4.get("resultat", {}).get("statut", "") as String) == "active"})
	resultats.append({"nom": "cle_inconnue", "ok": (a.verifie("ffffffffffffffff").get("resultat", {}).get("statut", "") as String) == "inconnue"})
	var w1: Dictionary = b.active()
	resultats.append({"nom": "etiquettes", "ok": (w1.get("resultat", {}).get("etiquette", "") as String) == "rotation_1"})
	var w2: Dictionary = b.rotation()
	var c3: String = w2.get("resultat", {}).get("cle", "") as String
	var a2: RotaKeyKit = RotaKeyKit.new(7)
	a2.rotation()
	var c4: String = a2.active().get("resultat", {}).get("cle", "") as String
	resultats.append({"nom": "graine_deterministe", "ok": c3 == c4})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour RotaKey (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/rotakey.gd").new(7)

func _verifier_premiere_cle() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.active()
	return bool(v.get("ok", false)) and (v.get("resultat", {}).get("cle", "").length() == 16)

func _verifier_rotation() -> bool:
	var r: Object = _fabriquer()
	var c1: String = r.active().get("resultat", {}).get("cle", "") as String
	var v: Dictionary = r.rotation()
	var c2: String = v.get("resultat", {}).get("cle", "") as String
	return c2 != c1

func _verifier_garde_generations() -> bool:
	var r: Object = _fabriquer()
	var c1: String = r.active().get("resultat", {}).get("cle", "") as String
	r.rotation()
	r.rotation()
	r.rotation()
	var v: Dictionary = r.verifie(c1)
	return (v.get("resultat", {}).get("statut", "") as String) == "inconnue"

func _verifier_cle_active() -> bool:
	var r: Object = _fabriquer()
	var c1: String = r.active().get("resultat", {}).get("cle", "") as String
	r.rotation()
	var v: Dictionary = r.verifie(c1)
	return (v.get("resultat", {}).get("statut", "") as String) == "expiree"

func _verifier_cle_inconnue() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie("ffffffffffffffff")
	return (v.get("resultat", {}).get("statut", "") as String) == "inconnue"

func _verifier_etiquettes() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rotation()
	return (v.get("resultat", {}).get("etiquette", "") as String) == "rotation_2"

func _verifier_graine_deterministe() -> bool:
	var a: Object = _fabriquer()
	var b: Object = _fabriquer()
	var ca: String = a.active().get("resultat", {}).get("cle", "") as String
	var cb: String = b.active().get("resultat", {}).get("cle", "") as String
	return ca == cb

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["premiere_cle", _verifier_premiere_cle],
		["rotation", _verifier_rotation],
		["garde_generations", _verifier_garde_generations],
		["cle_active", _verifier_cle_active],
		["cle_inconnue", _verifier_cle_inconnue],
		["etiquettes", _verifier_etiquettes],
		["graine_deterministe", _verifier_graine_deterministe],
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
	print("rotakey_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/rotakey.gd" $core
Write-FileUtf8 "tests/rotakey_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/rotakey.gd", "tests/rotakey_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[ROTAKEYKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[ROTAKEYKIT] termine."
