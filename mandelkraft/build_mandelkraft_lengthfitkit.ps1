# ============================================================
# build_mandelkraft_lengthfitkit.ps1 - MONOLITHE LENGTHFIT v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : ajustement de longueur : budgets de taille declares par
#        contexte (reponse, resume, titre), mesure, condensation
#        plafonnee proposee jamais appliquee, rapport.
# Fichiers generes :
#   - addons/mandelkrafter/ai/tools/length_fit.gd     (LengthFit, class_name LengthFitKit)
#   - tests/length_fit_test.gd   (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : lengthfit_fit, lengthfit_set
# Commande : /lengthfit
# Cles i18n : lengthfit.titre, lengthfit.set_ok, lengthfit.long, lengthfit.court
# Ligne TOOL protocolkit/uidocs :
#   lengthfit_set(contexte, min_c, max_c) -> declare un budget de taille
#   lengthfit_fit(contexte, texte) -> etat (juste, long, court) et proposition
# COMMANDS cmdkit : lengthfit_fit, lengthfit_set ; menu ui : LengthFit
# BRANCHE DISPATCH (agentcorekit) :
#   var lengthfit_path: String = "res://addons/mandelkrafter/ai/tools/length_fit.gd"
#   if not ResourceLoader.exists(lengthfit_path):
#       lengthfit_path = ""
#   "lengthfit_fit": if lengthfit_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-lengthfitkit
# title: Mandelkraft - LengthFit v1.4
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
		Write-Host "[LENGTHFITKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[LENGTHFITKIT] ecrit : $RelPath"
}

$core = @'
class_name LengthFitKit
extends RefCounted

# LengthFit : budgets de taille declares par contexte. Mesure du
# texte, etat (juste, long, court) ; si le texte est trop long,
# une condensation plafonnee est proposee (troncature au dernier
# espace) sans jamais etre appliquee automatiquement.

const PLAFOND_BUDGETS: int = 16
const BUDGET_MAX: int = 100000

var _budgets: Dictionary = {}

func _est_nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_]+$")
	return regex.search(nom) != null

func set_budget(contexte: String, min_c: int, max_c: int) -> Dictionary:
	if not _est_nom_valide(contexte):
		return {"ok": false, "resultat": {}, "error": "contexte invalide"}
	if min_c < 1 or max_c < min_c or max_c > BUDGET_MAX:
		return {"ok": false, "resultat": {}, "error": "budget hors bornes"}
	_budgets[contexte] = {"min": min_c, "max": max_c}
	return {"ok": true, "resultat": {"contexte": contexte, "min": min_c, "max": max_c}, "error": ""}

func fit(contexte: String, texte: String) -> Dictionary:
	if not _budgets.has(contexte):
		return {"ok": false, "resultat": {}, "error": "contexte sans budget : " + contexte}
	if texte.length() < 1 or texte.length() > BUDGET_MAX:
		return {"ok": false, "resultat": {}, "error": "texte invalide"}
	var b: Dictionary = _budgets[contexte] as Dictionary
	var n: int = texte.length()
	if n > int(b.get("max", 0)):
		var coupe: String = texte.substr(0, int(b.get("max", 0)))
		var dernier_espace: int = coupe.rfind(" ")
		if dernier_espace > 0:
			coupe = coupe.substr(0, dernier_espace)
		return {"ok": true, "resultat": {"etat": "long", "longueur": n, "proposition": coupe}, "error": ""}
	if n < int(b.get("min", 0)):
		return {"ok": true, "resultat": {"etat": "court", "longueur": n, "proposition": ""}, "error": ""}
	return {"ok": true, "resultat": {"etat": "juste", "longueur": n, "proposition": ""}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["set_budget(contexte: String, min_c: int, max_c: int) -> Dictionary", "fit(contexte: String, texte: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "lengthfitkit", "version": "1.3", "classe": "LengthFitKit", "fichiers": ["addons/mandelkrafter/ai/tools/length_fit.gd", "tests/length_fit_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var f: LengthFitKit = LengthFitKit.new()
	var v1: Dictionary = f.set_budget("resume", 10, 40)
	resultats.append({"nom": "set_ok", "ok": bool(v1.get("ok", false))})
	var v2: Dictionary = f.set_budget("resume", 50, 10)
	resultats.append({"nom": "budget_invalide_refuse", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = f.fit("titre", "abc")
	resultats.append({"nom": "contexte_inconnu_refuse", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = f.fit("resume", "abcdefghij")
	var v4_res: Dictionary = v4.get("resultat", {}) as Dictionary
	resultats.append({"nom": "juste", "ok": (v4_res.get("etat", "") as String) == "juste"})
	var long: String = "mot "
	for i in range(20):
		long = long + "mot "
	var v5: Dictionary = f.fit("resume", long)
	var v5_res: Dictionary = v5.get("resultat", {}) as Dictionary
	resultats.append({"nom": "long_proposition", "ok": (v5_res.get("etat", "") as String) == "long" and ((v5_res.get("proposition", "x") as String).length()) <= 40})
	var v6: Dictionary = f.fit("resume", "court")
	var v6_res: Dictionary = v6.get("resultat", {}) as Dictionary
	resultats.append({"nom": "court", "ok": (v6_res.get("etat", "") as String) == "court"})
	var v7: Dictionary = f.set_budget("resume", 5, 8)
	var v7_fit: Dictionary = f.fit("resume", "abcdefghij")
	var v7_res: Dictionary = v7_fit.get("resultat", {}) as Dictionary
	resultats.append({"nom": "budget_majore", "ok": bool(v7.get("ok", false)) and (v7_res.get("etat", "") as String) == "long"})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour LengthFit (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var f: Object = load("res://addons/mandelkrafter/ai/tools/length_fit.gd").new()
	f.set_budget("resume", 10, 40)
	return f

func _verifier_set_ok() -> bool:
	var f: Object = _fabriquer()
	var v: Dictionary = f.set_budget("titre", 5, 20)
	return bool(v.get("ok", false))

func _verifier_budget_invalide() -> bool:
	var f: Object = _fabriquer()
	var v: Dictionary = f.set_budget("titre", 50, 10)
	return not bool(v.get("ok", true))

func _verifier_contexte_inconnu() -> bool:
	var f: Object = _fabriquer()
	var v: Dictionary = f.fit("titre", "abc")
	return not bool(v.get("ok", true))

func _verifier_juste() -> bool:
	var f: Object = _fabriquer()
	var v: Dictionary = f.fit("resume", "abcdefghij")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("etat", "") as String) == "juste"

func _verifier_long_proposition() -> bool:
	var f: Object = _fabriquer()
	var long: String = "mot "
	for i in range(20):
		long = long + "mot "
	var v: Dictionary = f.fit("resume", long)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	if (res.get("etat", "") as String) != "long":
		return false
	return ((res.get("proposition", "x") as String).length()) <= 40

func _verifier_court() -> bool:
	var f: Object = _fabriquer()
	var v: Dictionary = f.fit("resume", "court")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("etat", "") as String) == "court"

func _verifier_budget_majore() -> bool:
	var f: Object = _fabriquer()
	var v: Dictionary = f.set_budget("resume", 5, 8)
	if not bool(v.get("ok", false)):
		return false
	var c: Dictionary = f.fit("resume", "abcdefghij")
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	return (res.get("etat", "") as String) == "long"

func _verifier_self_test() -> bool:
	var f: Object = _fabriquer()
	var st: Dictionary = f.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["set_ok", _verifier_set_ok],
		["budget_invalide", _verifier_budget_invalide],
		["contexte_inconnu", _verifier_contexte_inconnu],
		["juste", _verifier_juste],
		["long_proposition", _verifier_long_proposition],
		["court", _verifier_court],
		["budget_majore", _verifier_budget_majore],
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
	print("lengthfit_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/length_fit.gd" $core
Write-FileUtf8 "tests/length_fit_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/tools/length_fit.gd", "tests/length_fit_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[LENGTHFITKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[LENGTHFITKIT] termine."
