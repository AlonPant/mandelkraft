# ============================================================
# build_mandelkraft_leakscankit.ps1 - MONOLITHE LEAKSCAN v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : detection de fuites dans un texte avant partage :
#        motifs de fuite (cle d api, email, chemin prive, jeton
#        porteur), score de risque, rapport des correspondances
#        tronquees (jamais la valeur complete).
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/leakscan.gd    (LeakScan, class_name LeakScanKit)
#   - tests/leakscan_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : leakscan_scan, leakscan_motifs
# Commande : /leakscan
# Cles i18n : leakscan.titre, leakscan.propre, leakscan.risque, leakscan.rapport
# Ligne TOOL protocolkit/uidocs :
#   leakscan_scan(texte) -> verdict (propre, score, correspondances)
#   leakscan_motifs() -> liste des motifs surveilles
# COMMANDS cmdkit : leakscan_scan, leakscan_motifs ; menu ui : LeakScan
# BRANCHE DISPATCH (agentcorekit) :
#   var leakscan_path: String = "res://addons/mandelkrafter/ai/core/leakscan.gd"
#   if not ResourceLoader.exists(leakscan_path):
#       leakscan_path = ""
#   "leakscan_scan": if leakscan_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-leakscankit
# title: Mandelkraft - LeakScan v1.4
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
		Write-Host "[LEAKSCANKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[LEAKSCANKIT] ecrit : $RelPath"
}

$core = @'
class_name LeakScanKit
extends RefCounted

# LeakScan : detection de fuites dans un texte. Motifs surveilles :
# cle d api, email, chemin prive, jeton porteur. Score de risque
# par correspondance, rapport tronque (jamais la valeur complete).

const SEUIL_RISQUE: int = 3
const RAPPORT_MAX: int = 5

var _motifs: Array = []

func _init() -> void:
	_motifs.append({"nom": "cle_api", "regex": "sk-[A-Za-z0-9]{8,}", "risque": 3})
	_motifs.append({"nom": "email", "regex": "[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+", "risque": 1})
	_motifs.append({"nom": "jeton_porteur", "regex": "Bearer [A-Za-z0-9._-]{8,}", "risque": 3})
	_motifs.append({"nom": "chemin_prive", "regex": "/home/[a-zA-Z0-9_]+/[a-zA-Z0-9_./-]+", "risque": 2})

func motifs() -> Dictionary:
	var noms: Array = []
	for m in _motifs:
		noms.append(str((m as Dictionary).get("nom", "")))
	return {"ok": true, "resultat": {"noms": noms}, "error": ""}

func scan(texte: String) -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	var correspondances: Array = []
	var score: int = 0
	for m in _motifs:
		var def: Dictionary = m as Dictionary
		var regex: RegEx = RegEx.new()
		regex.compile(str(def.get("regex", "")))
		var trouves: Array = regex.search_all(texte)
		for t in trouves:
			var trouve: RegExMatch = t as RegExMatch
			var valeur: String = trouve.get_string()
			var extrait: String = valeur.substr(0, 4) + "..."
			score += int(def.get("risque", 0))
			correspondances.append({"motif": str(def.get("nom", "")), "extrait": extrait, "position": trouve.get_start()})
	var propre: bool = correspondances.is_empty()
	var rapport: Array = []
	var i: int = 0
	for c in correspondances:
		if i >= RAPPORT_MAX:
			break
		rapport.append(c)
		i += 1
	return {"ok": true, "resultat": {"propre": propre, "score": score, "total": correspondances.size(), "rapport": rapport}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["motifs() -> Dictionary", "scan(texte: String) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "leakscankit", "version": "1.3", "classe": "LeakScanKit", "fichiers": ["addons/mandelkrafter/ai/core/leakscan.gd", "tests/leakscan_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: LeakScanKit = LeakScanKit.new()
	var v1: Dictionary = k.scan("ma cle est sk-abcdef12345678 ok")
	resultats.append({"nom": "detecte_cle", "ok": not bool(v1.get("resultat", {}).get("propre", true)) and int(v1.get("resultat", {}).get("score", 0)) >= 3})
	var v2: Dictionary = k.scan("ecrire a jules@exemple.com")
	var r2: Dictionary = v2.get("resultat", {}) as Dictionary
	resultats.append({"nom": "detecte_email", "ok": not bool(r2.get("propre", true)) and int(r2.get("score", 0)) == 1})
	var v3: Dictionary = k.scan("voir /home/jules/projet/main.gd")
	resultats.append({"nom": "detecte_chemin", "ok": not bool(v3.get("resultat", {}).get("propre", true))})
	var v4: Dictionary = k.scan("rien a signaler ici")
	resultats.append({"nom": "texte_propre", "ok": bool(v4.get("resultat", {}).get("propre", false)) and int(v4.get("resultat", {}).get("score", 1)) == 0})
	var v5: Dictionary = k.scan("cle sk-aaaaaaaa11111111 et sk-bbbbbbbb22222222 et sk-cccccccc33333333")
	resultats.append({"nom": "score", "ok": int(v5.get("resultat", {}).get("score", 0)) == 9})
	var gros: String = ""
	for i in range(8):
		gros += " u" + str(i) + "@mail.com"
	var v6: Dictionary = k.scan(gros)
	resultats.append({"nom": "rapport_tronque", "ok": int(v6.get("resultat", {}).get("total", 0)) == 8 and int((v6.get("resultat", {}).get("rapport", []) as Array).size()) == 5})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.scan("").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour LeakScan (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/leakscan.gd").new()

func _verifier_detecte_cle() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.scan("ma cle est sk-abcdef12345678 ok")
	return not bool(v.get("resultat", {}).get("propre", true))

func _verifier_detecte_email() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.scan("ecrire a jules@exemple.com")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return not bool(res.get("propre", true)) and int(res.get("score", 0)) == 1

func _verifier_detecte_chemin() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.scan("voir /home/jules/projet/main.gd")
	return not bool(v.get("resultat", {}).get("propre", true))

func _verifier_texte_propre() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.scan("rien a signaler ici")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(res.get("propre", false)) and int(res.get("score", 1)) == 0

func _verifier_score() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.scan("cle sk-aaaaaaaa11111111 et sk-bbbbbbbb22222222 et sk-cccccccc33333333")
	return int(v.get("resultat", {}).get("score", 0)) == 9

func _verifier_rapport_tronque() -> bool:
	var r: Object = _fabriquer()
	var gros: String = ""
	for i in range(8):
		gros += " u" + str(i) + "@mail.com"
	var v: Dictionary = r.scan(gros)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("total", 0)) == 8 and int((res.get("rapport", []) as Array).size()) == 5

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.scan("")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["detecte_cle", _verifier_detecte_cle],
		["detecte_email", _verifier_detecte_email],
		["detecte_chemin", _verifier_detecte_chemin],
		["texte_propre", _verifier_texte_propre],
		["score", _verifier_score],
		["rapport_tronque", _verifier_rapport_tronque],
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
	print("leakscan_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/leakscan.gd" $core
Write-FileUtf8 "tests/leakscan_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/leakscan.gd", "tests/leakscan_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[LEAKSCANKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[LEAKSCANKIT] termine."
