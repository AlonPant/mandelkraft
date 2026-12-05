# ============================================================
# build_mandelkraft_kpireportkit.ps1 - MONOLITHE KPIREPORT v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : rapport d indicateurs : KPI nommes avec valeur, cible
#        et unite, statut atteint / rate, rapport trie manuellement
#        (pires d abord), KPI inconnu refuse, plafond de KPI.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/kpi_report.gd    (KpiReport, class_name KpireportKit)
#   - tests/kpi_report_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : kpireport_kpi, kpireport_rapport
# Commande : /kpireport
# Cles i18n : kpireport.titre, kpireport.indicateur, kpireport.atteint, kpireport.rate
# Ligne TOOL protocolkit/uidocs :
#   kpireport_kpi(nom, valeur, cible) -> declare un indicateur
#   kpireport_rapport() -> rapport trie par ecart a la cible
# COMMANDS cmdkit : kpireport_kpi, kpireport_rapport ; menu ui : KpiReport
# BRANCHE DISPATCH (agentcorekit) :
#   var kpireport_path: String = "res://addons/mandelkrafter/ai/core/kpi_report.gd"
#   if not ResourceLoader.exists(kpireport_path):
#       kpireport_path = ""
#   "kpireport_kpi": if kpireport_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-kpireportkit
# title: Mandelkraft - KpiReport v1.4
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
		Write-Host "[KPIREPORTKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[KPIREPORTKIT] ecrit : $RelPath"
}

$core = @'
class_name KpireportKit
extends RefCounted

# KpiReport : rapport d indicateurs. KPI nommes avec valeur et
# cible (valeur >= cible = atteint). Rapport trie manuellement
# par ecart a la cible croissant (pires d abord), sans lambda.
# Plafond de KPI, valeurs negatives refusees.

const PLAFOND_KPIS: int = 30

var _kpis: Dictionary = {}

func _init() -> void:
	pass

func kpi(nom: String, valeur: int, cible: int) -> Dictionary:
	if nom.length() < 1 or nom.length() > 40:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if valeur < 0 or cible < 0:
		return {"ok": false, "resultat": {}, "error": "valeur negative : " + str(valeur) + "/" + str(cible)}
	if not _kpis.has(nom) and _kpis.size() >= PLAFOND_KPIS:
		return {"ok": false, "resultat": {}, "error": "plafond de KPI atteint"}
	var ecart: int = valeur - cible
	_kpis[nom] = {"valeur": valeur, "cible": cible, "ecart": ecart, "atteint": ecart >= 0}
	return {"ok": true, "resultat": {"nom": nom, "atteint": ecart >= 0}, "error": ""}

func rapport() -> Dictionary:
	if _kpis.size() == 0:
		return {"ok": false, "resultat": {}, "error": "aucun KPI"}
	var paires: Array = []
	for nom in _kpis.keys():
		var k: Dictionary = _kpis[nom] as Dictionary
		paires.append({"nom": str(nom), "valeur": int(k.get("valeur", 0)), "cible": int(k.get("cible", 0)), "ecart": int(k.get("ecart", 0)), "atteint": bool(k.get("atteint", false))})
	var trie: Array = []
	for p in paires:
		var insere: bool = false
		var i: int = 0
		while i < trie.size() and not insere:
			if int((p as Dictionary).get("ecart", 0)) < int((trie[i] as Dictionary).get("ecart", 0)):
				trie.insert(i, p)
				insere = true
			i += 1
		if not insere:
			trie.append(p)
	var atteints: int = 0
	for p in trie:
		if bool((p as Dictionary).get("atteint", false)):
			atteints += 1
	return {"ok": true, "resultat": {"kpis": trie, "atteints": atteints, "total": trie.size()}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["kpi(nom: String, valeur: int, cible: int) -> Dictionary", "rapport() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "kpireportkit", "version": "1.3", "classe": "KpireportKit", "fichiers": ["addons/mandelkrafter/ai/core/kpi_report.gd", "tests/kpi_report_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: KpireportKit = KpireportKit.new()
	k.kpi("couverture", 90, 80)
	resultats.append({"nom": "kpi_atteint", "ok": bool(k.rapport().get("resultat", {}).get("kpis", [{}])[0].get("atteint", false))})
	k.kpi("latence", 200, 100)
	var r: Dictionary = k.rapport().get("resultat", {})
	var kpis: Array = r.get("kpis", []) as Array
	resultats.append({"nom": "kpi_rate", "ok": not bool((kpis[0] as Dictionary).get("atteint", true))})
	resultats.append({"nom": "rapport_tri", "ok": str((kpis[0] as Dictionary).get("nom", "")) == "latence" and str((kpis[1] as Dictionary).get("nom", "")) == "couverture"})
	resultats.append({"nom": "rapport_complet", "ok": int(r.get("atteints", 0)) == 1 and int(r.get("total", 0)) == 2})
	resultats.append({"nom": "invalide", "ok": not bool(k.kpi("x", -1, 10).get("ok", true)) and not bool(k.kpi("", 1, 1).get("ok", true))})
	resultats.append({"nom": "inconnu", "ok": not bool(KpireportKit.new().rapport().get("ok", true))})
	var gros: KpireportKit = KpireportKit.new()
	var i: int = 0
	while i < 30:
		gros.kpi("k" + str(i), 1, 1)
		i += 1
	resultats.append({"nom": "plafond", "ok": not bool(gros.kpi("de_trop", 1, 1).get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour KpiReport (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/kpi_report.gd").new()

func _verifier_kpi_atteint() -> bool:
	var r: Object = _fabriquer()
	r.kpi("couverture", 90, 80)
	var kpis: Array = r.rapport().get("resultat", {}).get("kpis", []) as Array
	return bool((kpis[0] as Dictionary).get("atteint", false))

func _verifier_kpi_rate() -> bool:
	var r: Object = _fabriquer()
	r.kpi("latence", 200, 100)
	var kpis: Array = r.rapport().get("resultat", {}).get("kpis", []) as Array
	return not bool((kpis[0] as Dictionary).get("atteint", true))

func _verifier_rapport_tri() -> bool:
	var r: Object = _fabriquer()
	r.kpi("couverture", 90, 80)
	r.kpi("latence", 200, 100)
	var kpis: Array = r.rapport().get("resultat", {}).get("kpis", []) as Array
	return str((kpis[0] as Dictionary).get("nom", "")) == "latence"

func _verifier_rapport_complet() -> bool:
	var r: Object = _fabriquer()
	r.kpi("couverture", 90, 80)
	r.kpi("latence", 200, 100)
	var v: Dictionary = r.rapport()
	return int(v.get("resultat", {}).get("atteints", 0)) == 1 and int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_invalide() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.kpi("x", -1, 10)
	var b: Dictionary = r.kpi("", 1, 1)
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rapport()
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 30:
		r.kpi("k" + str(i), 1, 1)
		i += 1
	var v: Dictionary = r.kpi("de_trop", 1, 1)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["kpi_atteint", _verifier_kpi_atteint],
		["kpi_rate", _verifier_kpi_rate],
		["rapport_tri", _verifier_rapport_tri],
		["rapport_complet", _verifier_rapport_complet],
		["invalide", _verifier_invalide],
		["inconnu", _verifier_inconnu],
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
	print("kpireport_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/kpi_report.gd" $core
Write-FileUtf8 "tests/kpi_report_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/kpi_report.gd", "tests/kpi_report_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[KPIREPORTKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[KPIREPORTKIT] termine."
