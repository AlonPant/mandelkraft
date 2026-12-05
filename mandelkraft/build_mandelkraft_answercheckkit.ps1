# ============================================================
# build_mandelkraft_answercheckkit.ps1 - MONOLITHE ANSWERCHECK v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : verification de reponse : contrat de format declare
#        (champs attendus, types, plages), verdict ok/ko avec
#        motifs, complements de verifierkit par le format.
# Fichiers generes :
#   - addons/mandelkrafter/ai/tools/answer_check.gd   (AnswerCheck, class_name AnswerCheckKit)
#   - tests/answer_check_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : answercheck_run, answercheck_set
# Commande : /answercheck
# Cles i18n : answercheck.titre, answercheck.set_ok, answercheck.verdict, answercheck.motifs
# Ligne TOOL protocolkit/uidocs :
#   answercheck_set(contrat) -> declare le contrat de format attendu
#   answercheck_run(reponse) -> verdict ok/ko avec motifs
# COMMANDS cmdkit : answercheck_run, answercheck_set ; menu ui : AnswerCheck
# BRANCHE DISPATCH (agentcorekit) :
#   var answercheck_path: String = "res://addons/mandelkrafter/ai/tools/answer_check.gd"
#   if not ResourceLoader.exists(answercheck_path):
#       answercheck_path = ""
#   "answercheck_run": if answercheck_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-answercheckkit
# title: Mandelkraft - AnswerCheck v1.4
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
		Write-Host "[ANSWERCHECKKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[ANSWERCHECKKIT] ecrit : $RelPath"
}

$core = @'
class_name AnswerCheckKit
extends RefCounted

# AnswerCheck : verification de reponse contre un contrat de
# format declare (champs, types, plages). Verdict ok/ko avec
# motifs explicites, jamais de correction automatique.

const PLAFOND_CHAMPS: int = 16

var _contrat: Dictionary = {}

func set_contrat(contrat: Dictionary) -> Dictionary:
	if contrat.size() < 1 or contrat.size() > PLAFOND_CHAMPS:
		return {"ok": false, "resultat": {}, "error": "contrat vide ou trop grand"}
	for champ in contrat.keys():
		var spec: Dictionary = contrat[champ] as Dictionary
		if spec.is_empty():
			return {"ok": false, "resultat": {}, "error": "spec vide pour : " + (champ as String)}
		var type: String = spec.get("type", "") as String
		if type != "string" and type != "int":
			return {"ok": false, "resultat": {}, "error": "type inconnu : " + type}
	_contrat = contrat
	return {"ok": true, "resultat": {"champs": contrat.size()}, "error": ""}

func run(reponse: Dictionary) -> Dictionary:
	if _contrat.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucun contrat declare"}
	var motifs: Array = []
	for champ in _contrat.keys():
		var nom_champ: String = champ as String
		var spec: Dictionary = _contrat[champ] as Dictionary
		var requis: bool = bool(spec.get("requis", false))
		if not reponse.has(champ):
			if requis:
				motifs.append("champ manquant : " + nom_champ)
			continue
		var valeur: Variant = reponse[champ]
		var type: String = spec.get("type", "") as String
		if type == "string":
			if not (valeur is String):
				motifs.append("type attendu string : " + nom_champ)
				continue
			var texte: String = valeur as String
			var mn: int = int(spec.get("min", 0))
			var mx: int = int(spec.get("max", 10000))
			if texte.length() < mn or texte.length() > mx:
				motifs.append("longueur hors plage : " + nom_champ)
		else:
			if not (valeur is int):
				motifs.append("type attendu int : " + nom_champ)
				continue
			var n: int = valeur as int
			var mn2: int = int(spec.get("min", -1000000))
			var mx2: int = int(spec.get("max", 1000000))
			if n < mn2 or n > mx2:
				motifs.append("valeur hors plage : " + nom_champ)
	var verdict: String = "ko"
	if motifs.is_empty():
		verdict = "ok"
	return {"ok": true, "resultat": {"verdict": verdict, "motifs": motifs}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["set_contrat(contrat: Dictionary) -> Dictionary", "run(reponse: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "answercheckkit", "version": "1.3", "classe": "AnswerCheckKit", "fichiers": ["addons/mandelkrafter/ai/tools/answer_check.gd", "tests/answer_check_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var a: AnswerCheckKit = AnswerCheckKit.new()
	var contrat: Dictionary = {"titre": {"type": "string", "requis": true, "min": 1, "max": 50}, "score": {"type": "int", "requis": true, "min": 0, "max": 100}, "note": {"type": "string", "requis": false, "min": 0, "max": 200}}
	var v1: Dictionary = a.set_contrat(contrat)
	resultats.append({"nom": "set_ok", "ok": bool(v1.get("ok", false))})
	var mauvais: Dictionary = {"x": {"type": "float"}}
	var v2: Dictionary = a.set_contrat(mauvais)
	resultats.append({"nom": "type_inconnu_refuse", "ok": not bool(v2.get("ok", true))})
	var sans: AnswerCheckKit = AnswerCheckKit.new()
	var v3: Dictionary = sans.run({})
	resultats.append({"nom": "sans_contrat_refuse", "ok": not bool(v3.get("ok", true))})
	var v4: Dictionary = a.run({"titre": "bonjour", "score": 50})
	var v4_res: Dictionary = v4.get("resultat", {}) as Dictionary
	resultats.append({"nom": "verdict_ok", "ok": (v4_res.get("verdict", "") as String) == "ok"})
	var v5: Dictionary = a.run({"score": 50})
	var v5_res: Dictionary = v5.get("resultat", {}) as Dictionary
	resultats.append({"nom": "champ_requis_manquant", "ok": (v5_res.get("verdict", "ok") as String) == "ko"})
	var v6: Dictionary = a.run({"titre": "bonjour", "score": 200})
	var v6_res: Dictionary = v6.get("resultat", {}) as Dictionary
	resultats.append({"nom": "plage_hors", "ok": (v6_res.get("verdict", "ok") as String) == "ko"})
	var v7: Dictionary = a.run({"titre": 12, "score": 50})
	var v7_res: Dictionary = v7.get("resultat", {}) as Dictionary
	resultats.append({"nom": "type_faux", "ok": (v7_res.get("verdict", "ok") as String) == "ko"})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour AnswerCheck (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/tools/answer_check.gd").new()

func _contrat() -> Dictionary:
	return {"titre": {"type": "string", "requis": true, "min": 1, "max": 50}, "score": {"type": "int", "requis": true, "min": 0, "max": 100}}

func _verifier_set_ok() -> bool:
	var a: Object = _fabriquer()
	var v: Dictionary = a.set_contrat(_contrat())
	return bool(v.get("ok", false))

func _verifier_type_inconnu() -> bool:
	var a: Object = _fabriquer()
	var v: Dictionary = a.set_contrat({"x": {"type": "float"}})
	return not bool(v.get("ok", true))

func _verifier_sans_contrat() -> bool:
	var a: Object = _fabriquer()
	var v: Dictionary = a.run({})
	return not bool(v.get("ok", true))

func _verifier_verdict_ok() -> bool:
	var a: Object = _fabriquer()
	a.set_contrat(_contrat())
	var v: Dictionary = a.run({"titre": "t", "score": 10})
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("verdict", "") as String) == "ok"

func _verifier_champ_manquant() -> bool:
	var a: Object = _fabriquer()
	a.set_contrat(_contrat())
	var v: Dictionary = a.run({"titre": "t"})
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var motifs: Array = res.get("motifs", []) as Array
	return motifs.size() == 1

func _verifier_plage_hors() -> bool:
	var a: Object = _fabriquer()
	a.set_contrat(_contrat())
	var v: Dictionary = a.run({"titre": "t", "score": 999})
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("verdict", "ok") as String) == "ko"

func _verifier_type_faux() -> bool:
	var a: Object = _fabriquer()
	a.set_contrat(_contrat())
	var v: Dictionary = a.run({"titre": 5, "score": 10})
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("verdict", "ok") as String) == "ko"

func _verifier_self_test() -> bool:
	var a: Object = _fabriquer()
	var st: Dictionary = a.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["set_ok", _verifier_set_ok],
		["type_inconnu", _verifier_type_inconnu],
		["sans_contrat", _verifier_sans_contrat],
		["verdict_ok", _verifier_verdict_ok],
		["champ_manquant", _verifier_champ_manquant],
		["plage_hors", _verifier_plage_hors],
		["type_faux", _verifier_type_faux],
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
	print("answercheck_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/answer_check.gd" $core
Write-FileUtf8 "tests/answer_check_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/tools/answer_check.gd", "tests/answer_check_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[ANSWERCHECKKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[ANSWERCHECKKIT] termine."
