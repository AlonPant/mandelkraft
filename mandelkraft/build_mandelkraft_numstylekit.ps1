# ============================================================
# build_mandelkraft_numstylekit.ps1 - MONOLITHE NUMSTYLE v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : mise en forme de nombres : milliers separes par des
#        espaces, pourcentage, octets en Ko/Mo lisibles, nombre
#        negatif gere, zero, plafond de valeur.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/num_style.gd    (NumStyle, class_name NumstyleKit)
#   - tests/num_style_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : numstyle_milliers, numstyle_octets
# Commande : /numstyle
# Cles i18n : numstyle.titre, numstyle.nombre, numstyle.octets, numstyle.pourcent
# Ligne TOOL protocolkit/uidocs :
#   numstyle_milliers(n) -> nombre avec separateurs de milliers
#   numstyle_octets(n) -> taille lisible en Ko / Mo / Go
# COMMANDS cmdkit : numstyle_milliers, numstyle_octets ; menu ui : NumStyle
# BRANCHE DISPATCH (agentcorekit) :
#   var numstyle_path: String = "res://addons/mandelkrafter/ai/core/num_style.gd"
#   if not ResourceLoader.exists(numstyle_path):
#       numstyle_path = ""
#   "numstyle_milliers": if numstyle_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-numstylekit
# title: Mandelkraft - NumStyle v1.4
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
		Write-Host "[NUMSTYLEKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[NUMSTYLEKIT] ecrit : $RelPath"
}

$core = @'
class_name NumstyleKit
extends RefCounted

# NumStyle : mise en forme de nombres. Milliers separes par des
# espaces ; pourcentage arrondi ; octets en Ko / Mo / Go
# lisibles ; negatifs et zero geres ; valeur trop grande
# refusee.

const PLAFOND_VALEUR: int = 999999999999

func _init() -> void:
	pass

func milliers(n: int) -> Dictionary:
	if n > PLAFOND_VALEUR or n < -PLAFOND_VALEUR:
		return {"ok": false, "resultat": {}, "error": "valeur trop grande : " + str(n)}
	var negatif: bool = n < 0
	var v: int = n
	if negatif:
		v = -v
	var chiffres: String = str(v)
	var sortie: String = ""
	var compte: int = 0
	var i: int = chiffres.length() - 1
	while i >= 0:
		sortie = chiffres[i] + sortie
		compte += 1
		if compte % 3 == 0 and i > 0:
			sortie = " " + sortie
		i -= 1
	if negatif:
		sortie = "-" + sortie
	return {"ok": true, "resultat": {"texte": sortie}, "error": ""}

func pourcent(partie: int, total: int) -> Dictionary:
	if total <= 0:
		return {"ok": false, "resultat": {}, "error": "total invalide : " + str(total)}
	if partie < 0 or partie > total:
		return {"ok": false, "resultat": {}, "error": "partie invalide : " + str(partie)}
	var p: int = int(partie * 100 / total)
	return {"ok": true, "resultat": {"pourcent": p}, "error": ""}

func octets(n: int) -> Dictionary:
	if n < 0 or n > PLAFOND_VALEUR:
		return {"ok": false, "resultat": {}, "error": "taille invalide : " + str(n)}
	var valeur: int = n
	if valeur < 1024:
		return {"ok": true, "resultat": {"texte": str(valeur) + " o"}, "error": ""}
	var ko: int = int(valeur / 1024)
	if ko < 1024:
		return {"ok": true, "resultat": {"texte": str(ko) + " Ko"}, "error": ""}
	var mo: int = int(ko / 1024)
	if mo < 1024:
		return {"ok": true, "resultat": {"texte": str(mo) + " Mo"}, "error": ""}
	var go: int = int(mo / 1024)
	return {"ok": true, "resultat": {"texte": str(go) + " Go"}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["milliers(n: int) -> Dictionary", "pourcent(partie: int, total: int) -> Dictionary", "octets(n: int) -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "numstylekit", "version": "1.3", "classe": "NumstyleKit", "fichiers": ["addons/mandelkrafter/ai/core/num_style.gd", "tests/num_style_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var k: NumstyleKit = NumstyleKit.new()
	resultats.append({"nom": "milliers", "ok": str(k.milliers(1234567).get("resultat", {}).get("texte", "")) == "1 234 567"})
	resultats.append({"nom": "petit_nombre", "ok": str(k.milliers(42).get("resultat", {}).get("texte", "")) == "42"})
	resultats.append({"nom": "negatif", "ok": str(k.milliers(-9876).get("resultat", {}).get("texte", "")) == "-9 876"})
	resultats.append({"nom": "zero", "ok": str(k.milliers(0).get("resultat", {}).get("texte", "")) == "0"})
	resultats.append({"nom": "pourcent", "ok": int(k.pourcent(1, 3).get("resultat", {}).get("pourcent", 0)) == 33 and int(k.pourcent(2, 4).get("resultat", {}).get("pourcent", 0)) == 50})
	resultats.append({"nom": "octets_ko", "ok": str(k.octets(2048).get("resultat", {}).get("texte", "")) == "2 Ko"})
	resultats.append({"nom": "octets_mo", "ok": str(k.octets(3145728).get("resultat", {}).get("texte", "")) == "3 Mo"})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour NumStyle (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/num_style.gd").new()

func _verifier_milliers() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.milliers(1234567)
	return str(v.get("resultat", {}).get("texte", "")) == "1 234 567"

func _verifier_petit_nombre() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.milliers(42)
	return str(v.get("resultat", {}).get("texte", "")) == "42"

func _verifier_negatif() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.milliers(-9876)
	return str(v.get("resultat", {}).get("texte", "")) == "-9 876"

func _verifier_zero() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.milliers(0)
	return str(v.get("resultat", {}).get("texte", "")) == "0"

func _verifier_pourcent() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.pourcent(1, 3)
	var b: Dictionary = r.pourcent(2, 4)
	return int(a.get("resultat", {}).get("pourcent", 0)) == 33 and int(b.get("resultat", {}).get("pourcent", 0)) == 50

func _verifier_octets_ko() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.octets(2048)
	return str(v.get("resultat", {}).get("texte", "")) == "2 Ko"

func _verifier_octets_mo() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.octets(3145728)
	return str(v.get("resultat", {}).get("texte", "")) == "3 Mo"

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["milliers", _verifier_milliers],
		["petit_nombre", _verifier_petit_nombre],
		["negatif", _verifier_negatif],
		["zero", _verifier_zero],
		["pourcent", _verifier_pourcent],
		["octets_ko", _verifier_octets_ko],
		["octets_mo", _verifier_octets_mo],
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
	print("numstyle_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/num_style.gd" $core
Write-FileUtf8 "tests/num_style_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/num_style.gd", "tests/num_style_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[NUMSTYLEKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[NUMSTYLEKIT] termine."
