# ============================================================
# build_mandelkraft_pastestackkit.ps1 - MONOLITHE PASTESTACK v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : pile de presse-papiers : empile les copies (texte),
#        depile la derniere, dedoublonnage de la copie consecutive
#        identique, apercu tronque, plafond circulaire.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/paste_stack.gd    (PasteStack, class_name PastestackKit)
#   - tests/paste_stack_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : pastestack_copie, pastestack_colle
# Commande : /pastestack
# Cles i18n : pastestack.titre, pastestack.copie, pastestack.colle, pastestack.vide
# Ligne TOOL protocolkit/uidocs :
#   pastestack_copie(texte) -> empile une copie
#   pastestack_colle() -> depile la derniere copie
# COMMANDS cmdkit : pastestack_copie, pastestack_colle ; menu ui : PasteStack
# BRANCHE DISPATCH (agentcorekit) :
#   var pastestack_path: String = "res://addons/mandelkrafter/ai/core/paste_stack.gd"
#   if not ResourceLoader.exists(pastestack_path):
#       pastestack_path = ""
#   "pastestack_copie": if pastestack_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-pastestackkit
# title: Mandelkraft - PasteStack v1.4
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
		Write-Host "[PASTESTACKKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[PASTESTACKKIT] ecrit : $RelPath"
}

$core = @'
class_name PastestackKit
extends RefCounted

# PasteStack : pile de presse-papiers. Empile les copies, depile
# la derniere, dedoublonne la copie consecutive identique, apercu
# tronque, plafond circulaire.

const PLAFOND: int = 20
const APERCU_MAX: int = 24

var _pile: Array = []

func _init() -> void:
	pass

func copie(texte: String) -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	if _pile.size() > 0 and str(_pile[_pile.size() - 1]) == texte:
		return {"ok": true, "resultat": {"empile": false, "total": _pile.size()}, "error": ""}
	if _pile.size() >= PLAFOND:
		_pile.pop_front()
	_pile.append(texte)
	return {"ok": true, "resultat": {"empile": true, "total": _pile.size()}, "error": ""}

func colle() -> Dictionary:
	if _pile.is_empty():
		return {"ok": false, "resultat": {}, "error": "pile vide"}
	var texte: String = str(_pile[_pile.size() - 1])
	_pile.pop_back()
	return {"ok": true, "resultat": {"texte": texte, "total": _pile.size()}, "error": ""}

func apercu() -> Dictionary:
	var lignes: Array = []
	for t in _pile:
		var texte: String = str(t)
		if texte.length() > APERCU_MAX:
			texte = texte.substr(0, APERCU_MAX) + "..."
		lignes.append(texte)
	return {"ok": true, "resultat": {"lignes": lignes, "total": _pile.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["copie(texte: String) -> Dictionary", "colle() -> Dictionary", "apercu() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "pastestackkit", "version": "1.3", "classe": "PastestackKit", "fichiers": ["addons/mandelkrafter/ai/core/paste_stack.gd", "tests/paste_stack_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: PastestackKit = PastestackKit.new()
	var v1: Dictionary = k.copie("premiere")
	resultats.append({"nom": "copie_ok", "ok": bool(v1.get("resultat", {}).get("empile", false))})
	var v2: Dictionary = k.colle()
	resultats.append({"nom": "colle", "ok": str(v2.get("resultat", {}).get("texte", "")) == "premiere" and int(v2.get("resultat", {}).get("total", 9)) == 0})
	k.copie("a")
	var v3: Dictionary = k.copie("a")
	resultats.append({"nom": "dedoublonne", "ok": not bool(v3.get("resultat", {}).get("empile", true)) and int(v3.get("resultat", {}).get("total", 0)) == 1})
	var p: PastestackKit = PastestackKit.new()
	for i in range(25):
		p.copie("texte " + str(i))
	var v4: Dictionary = p.apercu()
	resultats.append({"nom": "plafond", "ok": int(v4.get("resultat", {}).get("total", 0)) == 20 and str((v4.get("resultat", {}).get("lignes", [])[0] as String)) == "texte 5"})
	k.copie("un texte vraiment beaucoup trop long pour l apercu")
	var v5: Dictionary = k.apercu()
	var lignes: Array = v5.get("resultat", {}).get("lignes", []) as Array
	resultats.append({"nom": "apercu", "ok": str(lignes[lignes.size() - 1]).ends_with("...")})
	resultats.append({"nom": "vide", "ok": not bool(k.colle().get("ok", true))})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.copie("").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour PasteStack (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/paste_stack.gd").new()

func _verifier_copie_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.copie("premiere")
	return bool(v.get("resultat", {}).get("empile", false))

func _verifier_colle() -> bool:
	var r: Object = _fabriquer()
	r.copie("premiere")
	var v: Dictionary = r.colle()
	return str(v.get("resultat", {}).get("texte", "")) == "premiere"

func _verifier_dedoublonne() -> bool:
	var r: Object = _fabriquer()
	r.copie("a")
	var v: Dictionary = r.copie("a")
	return not bool(v.get("resultat", {}).get("empile", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	for i in range(25):
		r.copie("texte " + str(i))
	var v: Dictionary = r.apercu()
	return int(v.get("resultat", {}).get("total", 0)) == 20

func _verifier_apercu() -> bool:
	var r: Object = _fabriquer()
	r.copie("un texte vraiment beaucoup trop long pour l apercu")
	var v: Dictionary = r.apercu()
	var lignes: Array = v.get("resultat", {}).get("lignes", []) as Array
	return str(lignes[0]).ends_with("...")

func _verifier_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.colle()
	return not bool(v.get("ok", true))

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.copie("")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["copie_ok", _verifier_copie_ok],
		["colle", _verifier_colle],
		["dedoublonne", _verifier_dedoublonne],
		["plafond", _verifier_plafond],
		["apercu", _verifier_apercu],
		["vide", _verifier_vide],
		["texte_vide", _verifier_texte_vide],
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
	print("pastestack_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/paste_stack.gd" $core
Write-FileUtf8 "tests/paste_stack_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/paste_stack.gd", "tests/paste_stack_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[PASTESTACKKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[PASTESTACKKIT] termine."
