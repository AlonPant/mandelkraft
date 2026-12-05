# ============================================================
# build_mandelkraft_testseedkit.ps1 - MONOLITHE TESTSEED v1.4
# v1.1 : methode aide() ajoutee dans chaque classe coeur (auto-documentation des methodes publiques).
# v1.2 : methode changelog() ajoutee dans chaque classe coeur (historique des versions consultable au runtime).
# v1.3 : methode meta() ajoutee dans chaque classe coeur (carte identite runtime : kit, version, classe, fichiers, methodes, changelog).
# v1.4 : aide() retourne les signatures completes des methodes publiques (au lieu des simples noms).
# ============================================================
# Role : graines de test reproductibles : graine maitresse
#        injectable, graine derivee par nom de test (hash simple
#        de la chaine), meme nom = meme graine, journal plafonne
#        des graines produites.
# Fichiers generes :
#   - addons/mandelkrafter/ai/core/test_seed.gd    (TestSeed, class_name TestseedKit)
#   - tests/test_seed_test.gd (harnais headless SceneTree, 8 tests)
# TOOLs dispatch : testseed_graine, testseed_journal
# Commande : /testseed
# Cles i18n : testseed.titre, testseed.graine, testseed.reproductible, testseed.journal
# Ligne TOOL protocolkit/uidocs :
#   testseed_graine(nom) -> graine derivee du nom de test
#   testseed_journal() -> journal des graines produites
# COMMANDS cmdkit : testseed_graine, testseed_journal ; menu ui : TestSeed
# BRANCHE DISPATCH (agentcorekit) :
#   var testseed_path: String = "res://addons/mandelkrafter/ai/core/test_seed.gd"
#   if not ResourceLoader.exists(testseed_path):
#       testseed_path = ""
#   "testseed_graine": if testseed_path != "": ...
# RE-COPIER ce monolithe dans le dossier du kit puis lancer install_mandelkraft.ps1 v2.0
# ============================================================
# name: mandelkraft-volet6-testseedkit
# title: Mandelkraft - TestSeed v1.4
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
		Write-Host "[TESTSEEDKIT] deja present, ignore : $RelPath (-Forcer pour ecraser)"
		return
	}
	$Tmp = "$FullPath.tmp"
	$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)
	$__DirE = Split-Path -Parent $Tmp; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Tmp, $Content, $Utf8NoBom)
	Move-Item -Force $Tmp $FullPath
	Write-Host "[TESTSEEDKIT] ecrit : $RelPath"
}

$core = @'
class_name TestseedKit
extends RefCounted

# TestSeed : graines de test reproductibles. La graine d un test
# est derivee de son nom par un hash simple (somme ponderee des
# caracteres) combine a la graine maitresse. Meme nom = meme
# graine. Journal plafonne des graines produites.

const PLAFOND_JOURNAL: int = 100

var _maitresse: int
var _journal: Array = []

func _init(maitresse: int = 1) -> void:
	_maitresse = maitresse

func _hash_nom(nom: String) -> int:
	var h: int = 0
	var i: int = 0
	while i < nom.length():
		h = (h * 31 + nom.unicode_at(i)) % 2147483647
		i += 1
	return h

func graine(nom: String) -> Dictionary:
	if nom.length() < 1 or nom.length() > 64:
		return {"ok": false, "resultat": {}, "error": "nom invalide : " + nom}
	var h: int = _hash_nom(nom)
	var graine: int = (h + _maitresse) % 2147483647
	if graine == 0:
		graine = 1
	_journal.append({"nom": nom, "graine": graine})
	while _journal.size() > PLAFOND_JOURNAL:
		_journal.pop_front()
	return {"ok": true, "resultat": {"nom": nom, "graine": graine}, "error": ""}

func journal() -> Dictionary:
	return {"ok": true, "resultat": {"entrees": _journal.size(), "lignes": _journal}, "error": ""}

func aide() -> Array:
	var methodes: Array = ["graine(nom: String) -> Dictionary", "journal() -> Dictionary", "changelog() -> Array", "meta() -> Dictionary"]
	return methodes

func changelog() -> Array:
	return ["v1.0 : version initiale.", "v1.1 : methode aide() ajoutee.", "v1.2 : methode changelog() ajoutee.", "v1.3 : methode meta() ajoutee.", "v1.4 : aide() retourne les signatures."]

func meta() -> Dictionary:
	return {"kit": "testseedkit", "version": "1.3", "classe": "TestseedKit", "fichiers": ["addons/mandelkrafter/ai/core/test_seed.gd", "tests/test_seed_test.gd"], "methodes": aide(), "changelog": changelog()}

func self_test() -> Dictionary:
	var resultats: Array = []
	var a: TestseedKit = TestseedKit.new(7)
	var b: TestseedKit = TestseedKit.new(7)
	var g1: Dictionary = a.graine("lecture_fichier")
	resultats.append({"nom": "graine_ok", "ok": bool(g1.get("ok", false)) and int(g1.get("resultat", {}).get("graine", 0)) > 0})
	var g2: Dictionary = a.graine("lecture_fichier")
	resultats.append({"nom": "reproductible", "ok": int(g1.get("resultat", {}).get("graine", 0)) == int(g2.get("resultat", {}).get("graine", 0))})
	var g3: Dictionary = a.graine("ecriture_fichier")
	resultats.append({"nom": "noms_differents", "ok": int(g3.get("resultat", {}).get("graine", 0)) != int(g1.get("resultat", {}).get("graine", 0))})
	resultats.append({"nom": "journal", "ok": int(a.journal().get("resultat", {}).get("entrees", 0)) == 3})
	var c: TestseedKit = TestseedKit.new(99)
	var g4: Dictionary = c.graine("lecture_fichier")
	resultats.append({"nom": "graine_maitresse", "ok": int(g4.get("resultat", {}).get("graine", 0)) != int(g1.get("resultat", {}).get("graine", 0))})
	resultats.append({"nom": "nom_invalide", "ok": not bool(a.graine("").get("ok", true))})
	var non_nulles: bool = true
	for e in a.journal().get("resultat", {}).get("lignes", []) as Array:
		if int((e as Dictionary).get("graine", 0)) <= 0:
			non_nulles = false
	resultats.append({"nom": "graine_non_nulle", "ok": non_nulles})
	var tout_ok: bool = true
	for v in resultats:
		if not bool((v as Dictionary).get("ok", false)):
			tout_ok = false
	return {"ok": tout_ok, "resultat": {"tests": resultats}, "error": ""}
'@

$test = @'

extends SceneTree

# Harnais headless pour TestSeed (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/test_seed.gd").new(7)

func _verifier_graine_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.graine("lecture_fichier")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("graine", 0)) > 0

func _verifier_reproductible() -> bool:
	var r: Object = _fabriquer()
	var g1: Dictionary = r.graine("lecture_fichier")
	var g2: Dictionary = r.graine("lecture_fichier")
	return int(g1.get("resultat", {}).get("graine", 0)) == int(g2.get("resultat", {}).get("graine", 0))

func _verifier_noms_differents() -> bool:
	var r: Object = _fabriquer()
	var g1: Dictionary = r.graine("lecture_fichier")
	var g2: Dictionary = r.graine("ecriture_fichier")
	return int(g1.get("resultat", {}).get("graine", 0)) != int(g2.get("resultat", {}).get("graine", 0))

func _verifier_journal() -> bool:
	var r: Object = _fabriquer()
	r.graine("a")
	r.graine("b")
	var v: Dictionary = r.journal()
	return int(v.get("resultat", {}).get("entrees", 0)) == 2

func _verifier_graine_maitresse() -> bool:
	var a: Object = _fabriquer()
	var c: Object = load("res://addons/mandelkrafter/ai/core/test_seed.gd").new(99)
	var g1: Dictionary = a.graine("lecture_fichier")
	var g2: Dictionary = c.graine("lecture_fichier")
	return int(g1.get("resultat", {}).get("graine", 0)) != int(g2.get("resultat", {}).get("graine", 0))

func _verifier_nom_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.graine("")
	return not bool(v.get("ok", true))

func _verifier_graine_non_nulle() -> bool:
	var r: Object = _fabriquer()
	r.graine("a")
	var lignes: Array = r.journal().get("resultat", {}).get("lignes", []) as Array
	for e in lignes:
		if int((e as Dictionary).get("graine", 0)) <= 0:
			return false
	return true

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["graine_ok", _verifier_graine_ok],
		["reproductible", _verifier_reproductible],
		["noms_differents", _verifier_noms_differents],
		["journal", _verifier_journal],
		["graine_maitresse", _verifier_graine_maitresse],
		["nom_invalide", _verifier_nom_invalide],
		["graine_non_nulle", _verifier_graine_non_nulle],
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
	print("testseed_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/test_seed.gd" $core
Write-FileUtf8 "tests/test_seed_test.gd" $test

# --- Verification standard ---
$Erreurs = @()
$Fichiers = @("addons/mandelkrafter/ai/core/test_seed.gd", "tests/test_seed_test.gd")
foreach ($F in $Fichiers) {
	$Contenu = Get-Content (Join-Path $TargetDir $F) -Raw
	if ($Contenu -match '[^\x00-\x7F]') { $Erreurs += "ascii pur viole : $F" }
	if ($Contenu -match ':=') { $Erreurs += "walrus detecte : $F" }
	$Ouv = ([regex]::Matches($Contenu, '\{')).Count
	$Fer = ([regex]::Matches($Contenu, '\}')).Count
	if ($Ouv -ne $Fer) { $Erreurs += "accolades desequilibrees : $F ($Ouv / $Fer)" }
}
if ($Erreurs.Count -gt 0) {
	foreach ($E in $Erreurs) { Write-Host "[TESTSEEDKIT] ERREUR : $E" }
	exit 1
}

Write-Host "[TESTSEEDKIT] termine."
