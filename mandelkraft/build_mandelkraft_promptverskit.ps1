# ============================================================
# build_mandelkraft_promptverskit.ps1 - MONOLITHE PROMPTVERS v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : versions de prompts : historique versionne des prompts
#        systeme et outils, comparaison de deux versions (lignes
#        ajoutees / retirees), retour arriere, plafonds.
# Fichiers generes :
#   - addons/mandelkrafter/ai/tools/prompt_vers.gd    (PromptVers, class_name PromptVersKit)
#   - tests/prompt_vers_test.gd  (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : promptvers_save, promptvers_diff
# Commande : /promptvers
# Cles i18n : promptvers.titre, promptvers.save_ok, promptvers.diff, promptvers.rollback
# Ligne TOOL protocolkit/uidocs :
#   promptvers_save(nom, contenu) -> enregistre une nouvelle version
#   promptvers_diff(nom, v1, v2) -> lignes ajoutees et retirees entre deux versions
# COMMANDS cmdkit : promptvers_save, promptvers_diff ; menu ui : PromptVers
# BRANCHE DISPATCH (agentcorekit) :
#   var promptvers_path: String = "res://addons/mandelkrafter/ai/tools/prompt_vers.gd"
#   if not ResourceLoader.exists(promptvers_path):
#       promptvers_path = ""
#   "promptvers_save": if promptvers_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-promptverskit
# title: Mandelkraft - PromptVers v1.4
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
		Write-Host "[PROMPTVERSKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[PROMPTVERSKIT] ecrit : $RelPath"
}

$core = @'
class_name PromptVersKit
extends RefCounted

# PromptVers : historique versionne des prompts. Chaque prompt
# nomme porte une liste plafonnee de versions ; comparaison de
# deux versions (lignes ajoutees / retirees), retour arriere qui
# remet une ancienne version en tete, lecture de la version
# courante. Plafonds stricts.

const PLAFOND_PROMPTS: int = 32
const PLAFOND_VERSIONS: int = 20
const CONTENU_MAX: int = 4000

var _prompts: Dictionary = {}

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func save(nom: String, contenu: String) -> Dictionary:
	if not _est_nom_valide(nom):
		return {"ok": false, "resultat": {}, "error": "nom invalide"}
	if contenu.length() < 1 or contenu.length() > CONTENU_MAX:
		return {"ok": false, "resultat": {}, "error": "contenu invalide"}
	if not _prompts.has(nom):
		if _prompts.size() >= PLAFOND_PROMPTS:
			return {"ok": false, "resultat": {}, "error": "plafond de prompts atteint"}
		_prompts[nom] = []
	var versions: Array = _prompts[nom] as Array
	if versions.size() >= PLAFOND_VERSIONS:
		return {"ok": false, "resultat": {}, "error": "plafond de versions atteint"}
	versions.append(contenu)
	return {"ok": true, "resultat": {"nom": nom, "version": versions.size()}, "error": ""}

func _versions(nom: String) -> Array:
	if not _prompts.has(nom):
		return []
	return _prompts[nom] as Array

func diff(nom: String, v1: int, v2: int) -> Dictionary:
	var versions: Array = _versions(nom)
	if versions.is_empty():
		return {"ok": false, "resultat": {}, "error": "prompt inconnu : " + nom}
	if v1 < 1 or v1 > versions.size() or v2 < 1 or v2 > versions.size():
		return {"ok": false, "resultat": {}, "error": "version hors bornes"}
	var lignes_a: Array = (versions[v1 - 1] as String).split("\n")
	var lignes_b: Array = (versions[v2 - 1] as String).split("\n")
	var retires: Array = []
	var ajoutes: Array = []
	for l in lignes_a:
		if not lignes_b.has(l):
			retires.append(l)
	for l in lignes_b:
		if not lignes_a.has(l):
			ajoutes.append(l)
	return {"ok": true, "resultat": {"retires": retires, "ajoutes": ajoutes}, "error": ""}

func rollback(nom: String, v: int) -> Dictionary:
	var versions: Array = _versions(nom)
	if versions.is_empty():
		return {"ok": false, "resultat": {}, "error": "prompt inconnu : " + nom}
	if v < 1 or v > versions.size():
		return {"ok": false, "resultat": {}, "error": "version hors bornes"}
	if versions.size() >= PLAFOND_VERSIONS:
		return {"ok": false, "resultat": {}, "error": "plafond de versions atteint"}
	versions.append(versions[v - 1])
	return {"ok": true, "resultat": {"version": versions.size()}, "error": ""}

func courant(nom: String) -> Dictionary:
	var versions: Array = _versions(nom)
	if versions.is_empty():
		return {"ok": false, "resultat": {}, "error": "prompt inconnu : " + nom}
	return {"ok": true, "resultat": {"version": versions.size(), "contenu": versions[versions.size() - 1]}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["save(nom: String, contenu: String) -> Dictionary", "diff(nom: String, v1: int, v2: int) -> Dictionary", "rollback(nom: String, v: int) -> Dictionary", "courant(nom: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "promptverskit", "version": "1.3", "classe": "PromptVersKit", "fichiers": ["addons/mandelkrafter/ai/tools/prompt_vers.gd", "tests/prompt_vers_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var p: PromptVersKit = PromptVersKit.new()
	var v1: Dictionary = p.save("systeme", "ligne un\nligne deux")
	resultats.append({"nom": "save_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = p.save("systeme", "")
	resultats.append({"nom": "contenu_vide_refuse", "ok": not bool(v2.get("ok", true))})
	p.save("systeme", "ligne un\nligne trois")
	var v3: Dictionary = p.diff("systeme", 1, 2)
	var v3_res: Dictionary = v3.get("resultat", {}) as Dictionary
	var ajoutes: Array = v3_res.get("ajoutes", []) as Array
	var retires: Array = v3_res.get("retires", []) as Array
	resultats.append({"nom": "diff_ajoute", "ok": ajoutes.size() == 1 and (ajoutes[0] as String) == "ligne trois"})
	resultats.append({"nom": "diff_retire", "ok": retires.size() == 1 and (retires[0] as String) == "ligne deux"})
	var v4: Dictionary = p.rollback("systeme", 1)
	var v4_res: Dictionary = v4.get("resultat", {}) as Dictionary
	resultats.append({"nom": "rollback", "ok": int(v4_res.get("version", 0)) == 3})
	var v5: Dictionary = p.diff("systeme", 9, 1)
	resultats.append({"nom": "version_hors_bornes_refusee", "ok": not bool(v5.get("ok", true))})
	var v6: Dictionary = p.courant("systeme")
	var v6_res: Dictionary = v6.get("resultat", {}) as Dictionary
	resultats.append({"nom": "courant", "ok": int(v6_res.get("version", 0)) == 3 and (v6_res.get("contenu", "") as String) == "ligne un\nligne deux"})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour PromptVers (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var p: Object = load("res://addons/mandelkrafter/ai/tools/prompt_vers.gd").new()
	p.save("systeme", "ligne un\nligne deux")
	p.save("systeme", "ligne un\nligne trois")
	return p

func _verifier_save_ok() -> bool:
	var p: Object = _fabriquer()
	var v: Dictionary = p.save("autre", "texte")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(v.get("ok", false)) and int(res.get("version", 0)) == 1

func _verifier_contenu_vide() -> bool:
	var p: Object = _fabriquer()
	var v: Dictionary = p.save("systeme", "")
	return not bool(v.get("ok", true))

func _verifier_diff_ajoute() -> bool:
	var p: Object = _fabriquer()
	var v: Dictionary = p.diff("systeme", 1, 2)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var ajoutes: Array = res.get("ajoutes", []) as Array
	return ajoutes.size() == 1 and (ajoutes[0] as String) == "ligne trois"

func _verifier_diff_retire() -> bool:
	var p: Object = _fabriquer()
	var v: Dictionary = p.diff("systeme", 1, 2)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var retires: Array = res.get("retires", []) as Array
	return retires.size() == 1 and (retires[0] as String) == "ligne deux"

func _verifier_rollback() -> bool:
	var p: Object = _fabriquer()
	var v: Dictionary = p.rollback("systeme", 1)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(v.get("ok", false)) and int(res.get("version", 0)) == 3

func _verifier_version_hors_bornes() -> bool:
	var p: Object = _fabriquer()
	var v: Dictionary = p.diff("systeme", 0, 2)
	return not bool(v.get("ok", true))

func _verifier_courant() -> bool:
	var p: Object = _fabriquer()
	var v: Dictionary = p.courant("systeme")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("version", 0)) == 2

func _verifier_self_test() -> bool:
	var p: Object = _fabriquer()
	var st: Dictionary = p.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["save_ok", _verifier_save_ok],
		["contenu_vide", _verifier_contenu_vide],
		["diff_ajoute", _verifier_diff_ajoute],
		["diff_retire", _verifier_diff_retire],
		["rollback", _verifier_rollback],
		["version_hors_bornes", _verifier_version_hors_bornes],
		["courant", _verifier_courant],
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
	print("promptvers_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/prompt_vers.gd" $core
Write-FileUtf8 "tests/prompt_vers_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/tools/prompt_vers.gd", "tests/prompt_vers_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[PROMPTVERSKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[PROMPTVERSKIT] termine."
