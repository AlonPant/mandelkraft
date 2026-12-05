# ============================================================
# build_mandelkraft_fixturegenkit.ps1 - MONOLITHE FIXTUREGEN v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : generation de jeux d essai deterministes : fixtures
#        nommees produites depuis une graine, taille parametrable,
#        regeneration identique (meme graine = meme fixture),
#        catalogue des fixtures produites, plafond de taille.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/fixture_gen.gd    (FixtureGen, class_name FixturegenKit)
#   - tests/fixture_gen_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : fixturegen_produit, fixturegen_catalogue
# Commande : /fixturegen
# Cles i18n : fixturegen.titre, fixturegen.produit, fixturegen.graine, fixturegen.catalogue
# Ligne TOOL protocolkit/uidocs :
#   fixturegen_produit(nom, taille) -> fixture deterministe
#   fixturegen_catalogue() -> fixtures produites par cette instance
# COMMANDS cmdkit : fixturegen_produit, fixturegen_catalogue ; menu ui : FixtureGen
# BRANCHE DISPATCH (agentcorekit) :
#   var fixturegen_path: String = "res://addons/mandelkrafter/ai/core/fixture_gen.gd"
#   if not ResourceLoader.exists(fixturegen_path):
#       fixturegen_path = ""
#   "fixturegen_produit": if fixturegen_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-fixturegenkit
# title: Mandelkraft - FixtureGen v1.4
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
		Write-Host "[FIXTUREGENKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[FIXTUREGENKIT] ecrit : $RelPath"
}

$core = @'
class_name FixturegenKit
extends RefCounted

# FixtureGen : generation de jeux d essai deterministes. Une
# fixture nommee est un tableau de dictionnaires produit depuis
# une graine : meme nom + meme graine = meme contenu. Taille
# parametrable et plafonnee, catalogue des fixtures produites.

const TAILLE_MAX: int = 100

var _graine: int
var _catalogue: Dictionary = {}

func _init(graine: int = 1) -> void:
	_graine = graine

func _suivant() -> int:
	_graine = (_graine * 1103515245 + 12345) % 2147483648
	return _graine

func produit(nom: String, taille: int) -> Dictionary:
	if nom.length() < 1 or nom.length() > 32:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	if taille < 1 or taille > TAILLE_MAX:
		return {"ok": false, "resultat": {}, "error": "taille invalide : " + str(taille)}
	var lignes: Array = []
	var i: int = 0
	while i < taille:
		var valeur: int = _suivant()
		lignes.append({"nom": nom + "_" + str(i), "valeur": valeur % 1000, "actif": valeur % 2 == 0})
		i += 1
	_catalogue[nom] = taille
	return {"ok": true, "resultat": {"nom": nom, "lignes": lignes, "total": lignes.size()}, "error": ""}

func catalogue() -> Dictionary:
	return {"ok": true, "resultat": {"fixtures": _catalogue}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["produit(nom: String, taille: int) -> Dictionary", "catalogue() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "fixturegenkit", "version": "1.3", "classe": "FixturegenKit", "fichiers": ["addons/mandelkrafter/ai/core/fixture_gen.gd", "tests/fixture_gen_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var a: FixturegenKit = FixturegenKit.new(7)
	var b: FixturegenKit = FixturegenKit.new(7)
	var v1: Dictionary = a.produit("clients", 5)
	resultats.append({"nom": "produit_ok", "ok": bool(v1.get("ok", false)) and int(v1.get("resultat", {}).get("total", 0)) == 5})
	var l1: Array = v1.get("resultat", {}).get("lignes", []) as Array
	var v2: Dictionary = b.produit("clients", 5)
	var l2: Array = v2.get("resultat", {}).get("lignes", []) as Array
	var pareil: bool = true
	var i: int = 0
	while i < 5:
		if JSON.stringify(l1[i]) != JSON.stringify(l2[i]):
			pareil = false
		i += 1
	resultats.append({"nom": "determinisme", "ok": pareil})
	var v3: Dictionary = a.produit("clients", 3)
	resultats.append({"nom": "taille_parametrable", "ok": int(v3.get("resultat", {}).get("total", 0)) == 3})
	var actifs: int = 0
	for l in l1:
		if bool((l as Dictionary).get("actif", false)):
			actifs += 1
	resultats.append({"nom": "champ_varie", "ok": actifs > 0 and actifs < 5})
	resultats.append({"nom": "catalogue", "ok": int(a.catalogue().get("resultat", {}).get("fixtures", {}).size()) == 1})
	resultats.append({"nom": "taille_invalide", "ok": not bool(a.produit("gros", 101).get("ok", true))})
	var v4: Dictionary = a.produit("clients", 4)
	resultats.append({"nom": "nouvel_appel", "ok": int(v4.get("resultat", {}).get("total", 0)) == 4 and int(a.catalogue().get("resultat", {}).get("fixtures", {}).get("clients", 0)) == 4})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour FixtureGen (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/fixture_gen.gd").new(7)

func _verifier_produit_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.produit("clients", 5)
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("total", 0)) == 5

func _verifier_determinisme() -> bool:
	var a: Object = _fabriquer()
	var b: Object = _fabriquer()
	var l1: Array = a.produit("clients", 5).get("resultat", {}).get("lignes", []) as Array
	var l2: Array = b.produit("clients", 5).get("resultat", {}).get("lignes", []) as Array
	var pareil: bool = true
	var i: int = 0
	while i < 5:
		if JSON.stringify(l1[i]) != JSON.stringify(l2[i]):
			pareil = false
		i += 1
	return pareil

func _verifier_taille_parametrable() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.produit("clients", 3)
	return int(v.get("resultat", {}).get("total", 0)) == 3

func _verifier_champ_varie() -> bool:
	var r: Object = _fabriquer()
	var lignes: Array = r.produit("clients", 10).get("resultat", {}).get("lignes", []) as Array
	var actifs: int = 0
	for l in lignes:
		if bool((l as Dictionary).get("actif", false)):
			actifs += 1
	return actifs > 0 and actifs < 10

func _verifier_catalogue() -> bool:
	var r: Object = _fabriquer()
	r.produit("clients", 2)
	var v: Dictionary = r.catalogue()
	return int(v.get("resultat", {}).get("fixtures", {}).get("clients", 0)) == 2

func _verifier_taille_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.produit("gros", 101)
	return not bool(v.get("ok", true))

func _verifier_nouvel_appel() -> bool:
	var r: Object = _fabriquer()
	r.produit("clients", 2)
	var v: Dictionary = r.produit("clients", 4)
	return int(v.get("resultat", {}).get("total", 0)) == 4

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["produit_ok", _verifier_produit_ok],
		["determinisme", _verifier_determinisme],
		["taille_parametrable", _verifier_taille_parametrable],
		["champ_varie", _verifier_champ_varie],
		["catalogue", _verifier_catalogue],
		["taille_invalide", _verifier_taille_invalide],
		["nouvel_appel", _verifier_nouvel_appel],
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
	print("fixturegen_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/fixture_gen.gd" $core
Write-FileUtf8 "tests/fixture_gen_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/fixture_gen.gd", "tests/fixture_gen_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[FIXTUREGENKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[FIXTUREGENKIT] termine."
