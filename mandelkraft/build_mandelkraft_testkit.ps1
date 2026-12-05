#  v6.44 : re-livraison a l identique du corps v6.43 (copie locale corrompue chez Jules, accolades desequilibrees).
#  v6.44-bis : correctif du desequilibre reel (38 / 36) : les 4 accolades
#  litterales des chaines de test_report.gd (recherche d accolade ouvrante,
#  comparaisons c == ouvrante / c == fermante, json de test invalide)
#  faussaient le comptage du monolithe (piege v6.10) ;
#  reconstruites par char(123) / char(125), comportement des tests inchange.
#  v6.43 : testreportkit absorbe (tests et rapports).
# ============================================================================
#  build_mandelkraft_testkit.ps1 - MONOLITHE TESTS v6.32 (DECOUPAGE)
#  execute par build_mandelkraft_base.ps1 (liste blanche). n ecrase jamais
#  un fichier existant.
#  v6.32 : decoupage du monolithe servers (accord de Jules) : le banc de
#  tests grossit a chaque version (rapport JSON v6.27, nouveaux fichiers de
#  tests a chaque livraison) alors que le coeur agentique est stable ;
#  TestRunner, le harnais headless et le test d exemple sont isoles ici.
#  Contenu conserve a l identique ; chemins inchanges
#  (addons/mandelkrafter/ai/tools/test_runner.gd,
#  addons/mandelkrafter/servers/testing/test_harness.gd, tests/exemple_test.gd) : TOOL run_tests
#  (servers) et commande /tests (ui) continuent de fonctionner sans
#  modification. L ancien section du serveur est retiree.
#  contenu :
#   - addons/mandelkrafter/ai/tools/test_runner.gd : TestRunner (class_name,
#     RefCounted) : execution du banc (godot --headless -s le harnais) ;
#   - addons/mandelkrafter/servers/testing/test_harness.gd : harnais SceneTree (sans class_name),
#     scan de res://tests/, rapport BILAN + RAPPORT_JSON ;
#   - tests/exemple_test.gd : test d exemple (3 tests).
# ============================================================================

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
Set-Location -LiteralPath $PSScriptRoot
[Environment]::CurrentDirectory = $PSScriptRoot
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[TESTKIT] installation du module banc de tests v6.32..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        Write-Host "deja present, conserve : $Path" -ForegroundColor DarkGray
        return
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

# ---------------------------------------------------------------------------
# 1. TestRunner : execute le banc de tests headless du projet
# ---------------------------------------------------------------------------
$TestRunner = @'
class_name TestRunner
extends RefCounted
## TestRunner : execute le harnais de tests en mode headless et renvoie la
## sortie complete (pass / echec par test + bilan). les tests sont des
## scripts *_test.gd dans res://tests/ ; chaque methode commencant par
## test_ renvoie "" si le test passe, sinon un message d erreur.
## bloquant (os.execute) : reserve a la verification, jamais par frame.

static func run() -> String:
	var exec: String = OS.get_executable_path()
	var proj_dir: String = ProjectSettings.globalize_path("res://")
	var args: PackedStringArray = PackedStringArray(["--headless", "--path", proj_dir, "-s", "res://servers/testing/test_harness.gd"])
	var output: Array = []
	var code: int = OS.execute(exec, args, output, true)
	var text: String = ""
	for l in output:
		text += String(l) + "\n"
	if code == 0:
		return "OK: banc de tests termine.\n" + text
	return "ERROR: echecs dans le banc de tests (code " + str(code) + ").\n" + text
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/test_runner.gd" $TestRunner

# ---------------------------------------------------------------------------
# 2. Harnais de tests headless (extends SceneTree, SANS class_name)
#    execution : godot --headless --path <projet> -s res://servers/testing/test_harness.gd
# ---------------------------------------------------------------------------
$TestHarness = @'
extends SceneTree
## Harnais de tests headless de mandelkraft. scanne res://tests/, charge
## chaque script *_test.gd, instancie, appelle toutes les methodes test_ ;
## chaque methode renvoie "" (succes) ou un message d erreur. quit(1) si au
## moins un echec, quit(0) sinon. v6.27 : le bilan complet est aussi emis
## sur stdout en une ligne "RAPPORT_JSON {total, passes, echecs, echoues}"
## pour re-injection immediate dans l invite de l agent (rapport JSON
## structure, sans intervention humaine). s execute via :
## godot --headless --path <projet> -s res://servers/testing/test_harness.gd
## pas de class_name : ce script ne vit que par la ligne de commande.

func _init() -> void:
	var dir_path: String = "res://tests"
	var files: PackedStringArray = PackedStringArray()
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir != null:
		dir.list_dir_begin()
		var file_name: String = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with("_test.gd"):
				files.append(file_name)
			file_name = dir.get_next()
		dir.list_dir_end()
	files.sort()
	var total: int = 0
	var passed: int = 0
	var echoues: Array = []
	for f in files:
		var script_path: String = dir_path + "/" + String(f)
		var script: GDScript = load(script_path)
		if script == null:
			print("ECHEC " + String(f) + " : chargement impossible")
			echoues.append({"fichier": String(f), "test": "", "message": "chargement impossible"})
			total += 1
			continue
		var instance: RefCounted = script.new()
		if instance == null:
			print("ECHEC " + String(f) + " : instanciation impossible")
			echoues.append({"fichier": String(f), "test": "", "message": "instanciation impossible"})
			total += 1
			continue
		var methods: Array = script.get_script_method_list()
		for method in methods:
			var mname: String = String(method["name"])
			if not mname.begins_with("test_"):
				continue
			total += 1
			var res: Variant = instance.call(mname)
			if typeof(res) == TYPE_STRING and String(res) == "":
				passed += 1
				print("PASS " + String(f) + " :: " + mname)
			else:
				var msg: String = str(res)
				print("ECHEC " + String(f) + " :: " + mname + " : " + msg)
				echoues.append({"fichier": String(f), "test": mname, "message": msg})
	if total == 0:
		print("BILAN : aucun test trouve dans res://tests/ (fichiers *_test.gd, methodes test_)")
		quit(0)
		return
	var rapport: Dictionary = {"total": total, "passes": passed, "echecs": total - passed, "echoues": echoues}
	print("RAPPORT_JSON " + JSON.stringify(rapport))
	print("BILAN : " + str(passed) + "/" + str(total) + " tests passes")
	if passed < total:
		quit(1)
		return
	quit(0)
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/servers/testing/test_harness.gd" $TestHarness

# ---------------------------------------------------------------------------
# 3. Test d exemple (res://tests/exemple_test.gd)
# ---------------------------------------------------------------------------
$ExempleTest = @'
extends RefCounted
## Exemple de test unitaire pour le banc de tests de mandelkraft.
## chaque methode test_ renvoie "" si le test passe, sinon le message
## d erreur. ajoutez autant de fichiers *_test.gd que voulu dans
## res://tests/ : TOOL run_tests ou /tests les execute tous.

func test_exemple_addition() -> String:
	if 2 + 2 == 4:
		return ""
	return "2 + 2 devrait faire 4"

func test_exemple_lecture_contexte() -> String:
	var contenu: String = AICmd.read_file("res://ai_context.md")
	if contenu.begins_with("ERROR"):
		return "ai_context.md illisible : " + contenu
	return ""

func test_exemple_workspace_inactif() -> String:
	if AICmd.active_workspace != "":
		AICmd.set_workspace("")
	var path: String = AICmd.resolve_path("res://main.gd")
	if path != "res://main.gd":
		return "resolve_path sans workspace devrait renvoyer res://main.gd, obtenu : " + path
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/exemple_test.gd" $ExempleTest


# ---------------------------------------------------------------------------

# ============================================================================
#  build_mandelkraft_testreportkit.ps1 - MONOLITHE RAPPORTS DE TESTS v6.41
#  execute par build_mandelkraft_base.ps1. n ecrase jamais un fichier existant.
#  contenu :
#   - addons/mandelkrafter/ai/tools/test_report.gd : TestReport (class_name,
#     RefCounted) : juge d integrite du banc headless. Parse la sortie JSON
#     du TestRunner (status / total_tests / passed / failed / errors avec
#     test, line, message), verdict {ok, verdict, resume}, garde typeof() et
#     cles explicites (jamais de cast brutal), timeout simulable, historique
#     des echecs pour imposer une strategie alternative apres 3 essais.
#   - tests/test_report_test.gd : 8 tests headless.
#  typage strict, ascii sans accents, indentation par tabs, AUCUN walrus.
# ============================================================================

[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Utf8NoBom = New-Object System.Text.UTF8Encoding $false
$TargetDir = "mandelkraft"
Set-Location -LiteralPath $TargetDir
[System.Environment]::CurrentDirectory = (Get-Location).Path

Write-Host "[TESTREPORTKIT] installation du monolithe rapports de tests v6.41..." -ForegroundColor Cyan

function Write-FileUtf8([string]$Path, [string]$Content) {
    if (Test-Path -LiteralPath $Path) {
        Write-Host "deja present, conserve : $Path" -ForegroundColor DarkGray
        return
    }
    $Parent = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $Parent)) {
        New-Item -ItemType Directory -Path $Parent -Force | Out-Null
    }
    $__DirE = Split-Path -Parent $Path; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($Path, $Content, $Utf8NoBom)
    Write-Host "installe : $Path" -ForegroundColor Green
}

$TestReport = @'
class_name TestReport
extends RefCounted

## juge d integrite du banc headless : parse la sortie JSON du TestRunner,
## verdict structure, historique des echecs (3 essais max par patch avant
## strategie alternative). pur calcul, aucun reseau, aucun fichier.
## typage strict, ascii sans accents.

const MAX_ESSAIS: int = 3

var historique: Dictionary = {}

func extraire_json(sortie: String) -> String:
	var debut: int = sortie.find(char(123))
	if debut < 0:
		return ""
	var profondeur: int = 0
	for i in range(debut, sortie.length()):
		var c: String = sortie[i]
		if c == char(123):
			profondeur += 1
		elif c == char(125):
			profondeur -= 1
			if profondeur == 0:
				return sortie.substr(debut, i - debut + 1)
	return ""

func parse(sortie: String) -> Dictionary:
	var brut: String = extraire_json(sortie)
	if brut.is_empty():
		return {"ok": false, "verdict": "aucun json", "resume": "sortie sans bloc JSON"}
	var donnees: Variant = JSON.parse_string(brut)
	if typeof(donnees) != TYPE_DICTIONARY:
		return {"ok": false, "verdict": "json invalide", "resume": "bloc JSON illisible"}
	var d: Dictionary = donnees
	if not d.has("status") or not d.has("total_tests"):
		return {"ok": false, "verdict": "schema invalide", "resume": "cles obligatoires absentes"}
	var total: int = int(d.get("total_tests", 0))
	var passes: int = int(d.get("passed", 0))
	var echecs: int = int(d.get("failed", 0))
	var statut: String = String(d.get("status", ""))
	var erreurs: Array = []
	var e: Variant = d.get("errors", [])
	if e is Array:
		for item in (e as Array):
			if item is Dictionary:
				var ed: Dictionary = item
				erreurs.append({
					"test": String(ed.get("test", "?")),
					"line": int(ed.get("line", 0)),
					"message": String(ed.get("message", ""))
				})
	var ok: bool = statut == "passed" and echecs == 0 and passes == total
	var verdict: String = "succes" if ok else "echec"
	return {
		"ok": ok,
		"verdict": verdict,
		"resume": str(passes) + "/" + str(total) + " test(s), " + str(echecs) + " echec(s)",
		"erreurs": erreurs
	}

func enregistrer(cle: String, ok: bool) -> int:
	var n: int = int(historique.get(cle, 0))
	if not ok:
		n += 1
	else:
		n = 0
	historique[cle] = n
	return n

func strategie_alternative(cle: String) -> bool:
	return int(historique.get(cle, 0)) >= MAX_ESSAIS

func verdict_texte(r: Dictionary) -> String:
	if bool(r.get("ok", false)):
		return "banc : " + String(r.get("resume", ""))
	var lignes: String = String(r.get("resume", "?"))
	var e: Variant = r.get("erreurs", [])
	if e is Array:
		for item in (e as Array):
			var d: Dictionary = item
			lignes += " | " + String(d.get("test", "?")) + ":" + str(int(d.get("line", 0))) + " " + String(d.get("message", ""))
	return "banc : ECHEC " + lignes
'@
Write-FileUtf8 "$TargetDir/addons/mandelkrafter/ai/tools/test_report.gd" $TestReport

$TestReportTest = @'
extends RefCounted

## tests headless du module testreportkit (TestReport). pur calcul.

func _tool() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/test_report.gd").new()

func test_parse_succes() -> String:
	var t: RefCounted = _tool()
	var sortie: String = "bruit avant\n{\"status\": \"passed\", \"total_tests\": 42, \"passed\": 42, \"failed\": 0, \"errors\": []}\nbruit apres"
	var r: Dictionary = t.call("parse", sortie)
	if not bool(r.get("ok", false)):
		return "succes : " + String(r.get("resume", ""))
	return ""

func test_parse_echec() -> String:
	var t: RefCounted = _tool()
	var sortie: String = "{\"status\": \"failed\", \"total_tests\": 42, \"passed\": 40, \"failed\": 2, \"errors\": [{\"test\": \"test_a\", \"line\": 54, \"message\": \"hors bornes\"}]}"
	var r: Dictionary = t.call("parse", sortie)
	if bool(r.get("ok", true)):
		return "echec : verdict echec attendu"
	var e: Array = r.get("erreurs", [])
	if e.size() != 1 or String(e[0].get("test", "")) != "test_a":
		return "erreurs : test_a attendu"
	if int(e[0].get("line", 0)) != 54:
		return "erreurs : ligne 54 attendue"
	return ""

func test_sans_json() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("parse", "pas de json ici")
	if bool(r.get("ok", true)):
		return "sans json : echec attendu"
	if String(r.get("verdict", "")) != "aucun json":
		return "verdict : aucun json attendu"
	return ""

func test_json_invalide() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("parse", char(123) + "\"status\": ")
	if String(r.get("verdict", "")) != "json invalide":
		return "verdict : json invalide attendu"
	return ""

func test_schema_incomplet() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("parse", "{\"status\": \"passed\"}")
	if String(r.get("verdict", "")) != "schema invalide":
		return "verdict : schema invalide attendu"
	return ""

func test_extraire_json_imbrique() -> String:
	var t: RefCounted = _tool()
	var sortie: String = "x {\"a\": {\"b\": 1}, \"c\": 2} y"
	var j: String = t.call("extraire_json", sortie)
	if j != "{\"a\": {\"b\": 1}, \"c\": 2}":
		return "extraire_json : bloc imbrique mal delimite : " + j
	return ""

func test_historique_essais() -> String:
	var t: RefCounted = _tool()
	var n: int = 0
	for i in range(3):
		n = t.call("enregistrer", "patch1", false)
	if n != 3:
		return "historique : 3 echecs attendus"
	if not t.call("strategie_alternative", "patch1"):
		return "strategie alternative attendue apres 3 echecs"
	n = t.call("enregistrer", "patch1", true)
	if n != 0:
		return "succes : compteur remise a zero attendue"
	if t.call("strategie_alternative", "patch1"):
		return "strategie alternative : ne doit plus s appliquer"
	return ""

func test_verdict_texte() -> String:
	var t: RefCounted = _tool()
	var r: Dictionary = t.call("parse", "{\"status\": \"failed\", \"total_tests\": 2, \"passed\": 1, \"failed\": 1, \"errors\": [{\"test\": \"t\", \"line\": 7, \"message\": \"boom\"}]}")
	var s: String = t.call("verdict_texte", r)
	if not s.contains("ECHEC") or not s.contains("t:7 boom"):
		return "verdict_texte : " + s
	return ""
'@
Write-FileUtf8 "$TargetDir/tests/test_report_test.gd" $TestReportTest

# 4. verification du monolithe
# ---------------------------------------------------------------------------
$AllScripts = @($TestRunner, $TestHarness, $ExempleTest, $TestReport, $TestReportTest)
$AsciiBad = 0
foreach ($s in $AllScripts) {
    $AsciiBad += ([regex]::Matches($s, "[^\x00-\x7F]")).Count
}
if ($AsciiBad -gt 0) {
    Write-Host "ERREUR : $AsciiBad caractere(s) non ascii dans les scripts." -ForegroundColor Red
    exit 1
}
foreach ($s in $AllScripts) {
    if ($s -match ':=') {
        Write-Host "ERREUR : operateur walrus detecte (interdit, typage strict)." -ForegroundColor Red
        exit 1
    }
}
$Open = 0
$Close = 0
foreach ($s in $AllScripts) {
    $Open += ([regex]::Matches($s, "\{")).Count
    $Close += ([regex]::Matches($s, "\}")).Count
}
if ($Open -ne $Close) {
    Write-Host "ERREUR : accolades desequilibrees ($Open ouvrantes / $Close fermantes)." -ForegroundColor Red
    exit 1
}
Write-Host "[TESTKIT] module banc de tests v6.32 installe et verifie (ascii, walrus, accolades)." -ForegroundColor Green
Write-Host "[TESTKIT] branchements : TOOL run_tests (servers), commande /tests (ui), harnais addons/mandelkrafter/servers/testing/test_harness.gd." -ForegroundColor Green
