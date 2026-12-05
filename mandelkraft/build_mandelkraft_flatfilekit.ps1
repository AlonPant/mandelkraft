# ============================================================
# build_mandelkraft_flatfilekit.ps1 - MONOLITHE FLATFILE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : fichier plat cle = valeur par sections : analyse d un
#        texte en sections [nom] contenant des cles = valeurs,
#        ecriture inverse, cle dupliquee refusee, cles et valeurs
#        epurees, plafond de sections.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/flat_file.gd    (FlatFile, class_name FlatfileKit)
#   - tests/flat_file_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : flatfile_lit, flatfile_ecrit
# Commande : /flatfile
# Cles i18n : flatfile.titre, flatfile.section, flatfile.cle, flatfile.dupliquee
# Ligne TOOL protocolkit/uidocs :
#   flatfile_lit(texte) -> sections avec cles et valeurs
#   flatfile_ecrit(sections) -> texte du fichier plat
# COMMANDS cmdkit : flatfile_lit, flatfile_ecrit ; menu ui : FlatFile
# BRANCHE DISPATCH (agentcorekit) :
#   var flatfile_path: String = "res://addons/mandelkrafter/ai/core/flat_file.gd"
#   if not ResourceLoader.exists(flatfile_path):
#       flatfile_path = ""
#   "flatfile_lit": if flatfile_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-flatfilekit
# title: Mandelkraft - FlatFile v1.4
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
		Write-Host "[FLATFILEKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[FLATFILEKIT] ecrit : $RelPath"
}

$core = @'
class_name FlatfileKit
extends RefCounted

# FlatFile : fichier plat par sections. Format :
#   [section]
#   cle = valeur
# Les lignes avant la premiere section vont dans la section "".
# Cle dupliquee dans une meme section refusee. Plafond de sections.

const PLAFOND_SECTIONS: int = 50

func _init() -> void:
	pass

func _est_cle_valide(cle: String) -> bool:
	if cle.length() < 1 or cle.length() > 64:
		return false
	var regex: RegEx = RegEx.new()
	regex.compile("^[a-zA-Z0-9_.-]+$")
	return regex.search(cle) != null

func lit(texte: String) -> Dictionary:
	if texte.length() < 1:
		return {"ok": false, "resultat": {}, "error": "texte vide"}
	var sections: Dictionary = {}
	var courante: String = ""
	sections[courante] = {}
	var lignes: PackedStringArray = texte.split("\n")
	for l in lignes:
		var ligne: String = l.strip_edges()
		if ligne.length() < 1:
			continue
		if ligne.begins_with("[") and ligne.ends_with("]"):
			courante = ligne.substr(1, ligne.length() - 2)
			if sections.has(courante):
				return {"ok": false, "resultat": {}, "error": "section dupliquee : " + courante}
			if sections.size() >= PLAFOND_SECTIONS:
				return {"ok": false, "resultat": {}, "error": "plafond de sections depasse"}
			sections[courante] = {}
			continue
		var pos: int = ligne.find("=")
		if pos < 1:
			return {"ok": false, "resultat": {}, "error": "ligne sans cle : " + ligne}
		var cle: String = ligne.substr(0, pos).strip_edges()
		var valeur: String = ligne.substr(pos + 1).strip_edges()
		if not _est_cle_valide(cle):
			return {"ok": false, "resultat": {}, "error": "cle invalide : " + cle}
		var section: Dictionary = sections[courante] as Dictionary
		if section.has(cle):
			return {"ok": false, "resultat": {}, "error": "cle dupliquee : " + cle}
		section[cle] = valeur
	return {"ok": true, "resultat": {"sections": sections, "total": sections.size()}, "error": ""}

func ecrit(sections: Dictionary) -> Dictionary:
	if sections.is_empty():
		return {"ok": false, "resultat": {}, "error": "aucune section"}
	var morceaux: Array = []
	for nom in sections.keys():
		var section: Dictionary = sections[nom] as Dictionary
		if str(nom).length() > 0:
			morceaux.append("[" + str(nom) + "]")
		for cle in section.keys():
			morceaux.append(str(cle) + " = " + str(section[cle]))
	return {"ok": true, "resultat": {"texte": "\n".join(morceaux) + "\n"}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["lit(texte: String) -> Dictionary", "ecrit(sections: Dictionary) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "flatfilekit", "version": "1.3", "classe": "FlatfileKit", "fichiers": ["addons/mandelkrafter/ai/core/flat_file.gd", "tests/flat_file_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: FlatfileKit = FlatfileKit.new()
	var v1: Dictionary = k.lit("[general]\nnom = alice\n[reseau]\nport = 8080\n")
	var sections: Dictionary = v1.get("resultat", {}).get("sections", {}) as Dictionary
	resultats.append({"nom": "sections", "ok": sections.size() == 2 and sections.has("general") and sections.has("reseau")})
	var general: Dictionary = sections.get("general", {}) as Dictionary
	resultats.append({"nom": "cles_valeurs", "ok": str(general.get("nom", "")) == "alice" and str((sections.get("reseau", {}) as Dictionary).get("port", "")) == "8080"})
	var v2: Dictionary = k.lit("[a]\nx = 1\nx = 2\n")
	resultats.append({"nom": "dupliquee", "ok": not bool(v2.get("ok", true))})
	var v3: Dictionary = k.lit("racine = oui\n[a]\nx = 1\n")
	var s3: Dictionary = v3.get("resultat", {}).get("sections", {}) as Dictionary
	resultats.append({"nom": "sans_section", "ok": str((s3.get("", {}) as Dictionary).get("racine", "")) == "oui"})
	var v4: Dictionary = k.ecrit({"general": {"nom": "alice"}})
	var t4: String = v4.get("resultat", {}).get("texte", "") as String
	resultats.append({"nom": "ecrit_ok", "ok": t4.find("[general]") >= 0 and t4.find("nom = alice") >= 0})
	var e: Dictionary = k.ecrit({"a": {"x": "1"}})
	var t: String = e.get("resultat", {}).get("texte", "") as String
	var _retour: Dictionary = k.lit(t)
	var s5: Dictionary = _retour.get("resultat", {}).get("sections", {}) as Dictionary
	resultats.append({"nom": "aller_retour", "ok": str((s5.get("a", {}) as Dictionary).get("x", "")) == "1"})
	resultats.append({"nom": "texte_vide", "ok": not bool(k.lit("").get("ok", true))})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour FlatFile (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/flat_file.gd").new()

func _verifier_sections() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("[general]\nnom = alice\n[reseau]\nport = 8080\n")
	var sections: Dictionary = v.get("resultat", {}).get("sections", {}) as Dictionary
	return sections.size() == 2

func _verifier_cles_valeurs() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("[general]\nnom = alice\n")
	var sections: Dictionary = v.get("resultat", {}).get("sections", {}) as Dictionary
	return str((sections.get("general", {}) as Dictionary).get("nom", "")) == "alice"

func _verifier_dupliquee() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("[a]\nx = 1\nx = 2\n")
	return not bool(v.get("ok", true))

func _verifier_sans_section() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("racine = oui\n")
	var sections: Dictionary = v.get("resultat", {}).get("sections", {}) as Dictionary
	return str((sections.get("", {}) as Dictionary).get("racine", "")) == "oui"

func _verifier_ecrit_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ecrit({"general": {"nom": "alice"}})
	var t: String = v.get("resultat", {}).get("texte", "") as String
	return t.find("[general]") >= 0 and t.find("nom = alice") >= 0

func _verifier_aller_retour() -> bool:
	var r: Object = _fabriquer()
	var e: Dictionary = r.ecrit({"a": {"x": "1"}})
	var t: String = e.get("resultat", {}).get("texte", "") as String
	var l: Dictionary = r.lit(t)
	var sections: Dictionary = l.get("resultat", {}).get("sections", {}) as Dictionary
	return str((sections.get("a", {}) as Dictionary).get("x", "")) == "1"

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["sections", _verifier_sections],
		["cles_valeurs", _verifier_cles_valeurs],
		["dupliquee", _verifier_dupliquee],
		["sans_section", _verifier_sans_section],
		["ecrit_ok", _verifier_ecrit_ok],
		["aller_retour", _verifier_aller_retour],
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
	print("flatfile_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/flat_file.gd" $core
Write-FileUtf8 "tests/flat_file_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/flat_file.gd", "tests/flat_file_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[FLATFILEKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[FLATFILEKIT] termine."
