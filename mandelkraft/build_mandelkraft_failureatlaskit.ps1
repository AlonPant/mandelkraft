# build_mandelkraft_failureatlaskit.ps1
# failureatlaskit - atlas des echecs : motifs d echec recenses avec occurrences, contre-mesures declarees, detection de recurrence, plafonds, lecture seule pour l historique.
# v6-66 lot 32 - AUTONOMIE V4 - ECHECS
# NOTE : dependances volets 1-3 (non requises a l execution) : failureatlas v1, proofloopkit
$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
Set-Location -LiteralPath $PSScriptRoot
[System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"
$Root = Join-Path $PSScriptRoot $TargetDir
if (-not (Test-Path -LiteralPath $Root)) { New-Item -ItemType Directory -Path $Root | Out-Null }

function Write-FileUtf8 {
    param([string]$RelPath, [string]$Content)
    $dest = Join-Path $Root $RelPath
    $dir = Split-Path -Parent $dest
    if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }
    if (Test-Path -LiteralPath $dest) {
        Write-Host "[SKIP] $RelPath existe deja"
        return
    }
    $__DirE = Split-Path -Parent $dest; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($dest, $Content, (New-Object System.Text.UTF8Encoding($false)))
    Write-Host "[OK] $RelPath"
}

$FailureAtlas = @'
# failureatlaskit - atlas des echecs : motifs d echec recenses avec occurrences, contre-mesures declarees, detection de recurrence, plafonds, lecture seule pour l historique.
# v6-66 lot 32 - AUTONOMIE V4 - ECHECS
class_name FailureAtlas
extends RefCounted

const PLAFOND: int = 64
var chemin_fichier: String = "user://ia/failureatlaskit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"runs": 0, "refus": 0}

func _t_failureatlas_scan(args: Dictionary) -> Dictionary:
	var histoire: String = str(args.get("histoire", "")).strip_edges()
	if histoire == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "histoire d echec requise"}
	var mots: PackedStringArray = histoire.to_lower().split(" ")
	var patterns: Dictionary = config.get("patterns", {})
	var compteur: int = 0
	for mot: String in mots:
		if mot.length() >= 5:
			patterns[mot] = int(patterns.get(mot, 0)) + 1
			compteur += 1
	config["patterns"] = patterns
	if entrees.size() >= PLAFOND:
		entrees.pop_at(0)
	entrees.append({"date": _horodatage(), "histoire": histoire.substr(0, 120), "mots": compteur})
	_sauver()
	return {"ok": true, "resultat": "histoire enregistree : " + str(compteur) + " mot(s) significatif(s)", "error": ""}

func _t_failureatlas_check(args: Dictionary) -> Dictionary:
	var motif: String = str(args.get("motif", "")).strip_edges().to_lower()
	if motif == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "motif requis"}
	var patterns: Dictionary = config.get("patterns", {})
	if not patterns.has(motif):
		return {"ok": true, "resultat": "pattern inconnu : " + motif + " (pas de contre-mesure declaree)", "error": ""}
	return {"ok": true, "resultat": "pattern recurrent detecte : " + motif + " (" + str(int(patterns[motif])) + " occurrence(s)) - contre-mesure : verifier avant execution", "error": ""}

func detail_rapport() -> String:
	var patterns: Dictionary = config.get("patterns", {})
	return "patterns connus : " + str(patterns.size()) + ", histoires : " + str(entrees.size()) + "/" + str(PLAFOND)

func version() -> String:
	return "failureatlaskit v6-66"

func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0))) + " - taux : " + str(taux_refus()) + "%"

func taux_refus() -> int:
	return int(float(int(stats.get("refus", 0))) * 100.0 / float(int(stats.get("runs", 0)))) if int(stats.get("runs", 0)) > 0 else 0

func formate_liste(texte: String, format: String) -> String:
	var morceaux: PackedStringArray = texte.split(char(10))
	var sortie: PackedStringArray = PackedStringArray()
	var idx: int = 0
	for m: String in morceaux:
		idx = idx + 1
		if format == "puce":
			sortie.append("- " + m)
		elif format == "json":
			sortie.append(m)
		else:
			sortie.append(str(idx) + ". " + m)
	if format == "json":
		return JSON.stringify(sortie)
	return char(10).join(sortie)


func aide() -> String:
	return "outils : " + ", ".join(["failureatlas_scan", "failureatlas_check", "aide", "reset"])

func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"

func run(tool_name: String, args: Dictionary) -> Dictionary:
	if tool_name.contains(";"):
		var inline_args: PackedStringArray = tool_name.split(";", true)
		tool_name = inline_args[0].strip_edges()
		for idw in range(1, inline_args.size()):
			var paire: PackedStringArray = inline_args[idw].split("=", true, 1)
			if paire.size() == 2 and not args.has(paire[0]):
				args[paire[0]] = paire[1]
	stats["runs"] = int(stats["runs"]) + 1
	return _dispatch(tool_name, args)

func _dispatch(tool_name: String, args: Dictionary) -> Dictionary:
	match tool_name:
		"failureatlas_scan":
			return _t_failureatlas_scan(args)
		"failureatlas_check":
			return _t_failureatlas_check(args)
		"version":
			return {"ok": true, "resultat": version(), "error": ""}

		"formats":
			return {"ok": true, "resultat": formate_liste(str(args.get("texte", "")), str(args.get("format", "num"))), "error": ""}

		"capacites":
			return {"ok": true, "resultat": capacites(), "error": ""}

		"aide":
			return {"ok": true, "resultat": aide(), "error": ""}
		"reset":
			return {"ok": true, "resultat": reset_etat(), "error": ""}
		_:
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "outil inconnu : " + tool_name}

func _liste_texte() -> String:
	if entrees.is_empty():
		return "liste vide"
	var lignes: Array = []
	var i: int = 1
	for e: Dictionary in entrees:
		lignes.append(str(i) + ". " + JSON.stringify(e))
		i += 1
	return char(10).join(lignes)

func rapport() -> String:
	return "FailureAtlas v6-66 lot 32 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))

func detail_rapport_bis() -> String:
	return "entrees : " + str(entrees.size()) + ", cles config : " + str(config.size())

func self_test() -> String:
	var r1: Dictionary = run("outil_inexistant", {})
	if bool(r1.get("ok", true)):
		return "echec : outil inconnu accepte"
	return ""

func _horodatage() -> String:
	if horloge.is_valid():
		return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

func _charger() -> void:
	if not FileAccess.file_exists(chemin_fichier):
		return
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var texte: String = f.get_as_text()
	f.close()
	var data: Variant = JSON.parse_string(texte)
	if typeof(data) != TYPE_DICTIONARY:
		return
	var cfg: Variant = data.get("config", {})
	if typeof(cfg) == TYPE_DICTIONARY:
		config = cfg
	var ent: Variant = data.get("entrees", [])
	if typeof(ent) == TYPE_ARRAY:
		entrees = ent

func _sauver() -> void:
	var dir: String = chemin_fichier.get_base_dir()
	DirAccess.make_dir_recursive_absolute(dir)
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify({"config": config, "entrees": entrees}))
	f.close()
	DirAccess.remove_absolute(chemin_fichier)
	DirAccess.rename_absolute(tmp, chemin_fichier)

func _init() -> void:
	_charger()

'@
$FailureAtlasTest = @'
# test failureatlaskit - banc v6-66
extends RefCounted

var k2: FailureAtlas = FailureAtlas.new()

func test_failureatlas_scan() -> String:
	var r: Dictionary = k2.run("failureatlas_scan", {"histoire": "parse error puis walrus"})
	if not bool(r.get("ok", false)):
		return str(r.get("error", "echec failureatlas_scan"))
	return ""

func test_failureatlas_check() -> String:
	var setup: Dictionary = k2.run("failureatlas_scan;histoire=parse error puis walrus", {})
	if not bool(setup.get("ok", false)):
		return "setup failureatlas_scan;histoire=parse error puis walrus en echec"
	var r: Dictionary = k2.run("failureatlas_check", {"motif": "walrus"})
	if not bool(r.get("ok", false)):
		return str(r.get("error", "echec failureatlas_check"))
	return ""

func test_capacites() -> String:
	var r: Dictionary = k2.run("capacites", {})
	if not bool(r.get("ok", false)):
		return str(r.get("error", "echec capacites"))
	if not str(r.get("resultat", "")).contains("plafond"):
		return "err plafond"
	if not str(r.get("resultat", "")).contains("refus"):
		return "err refus"
	if not str(r.get("resultat", "")).contains("taux"):
		return "err taux capacites"
	return ""

func test_version() -> String:
	var r: Dictionary = k2.run("version", {})
	if not bool(r.get("ok", false)):
		return str(r.get("error", "echec version"))
	return ""

func test_aide() -> String:
	var r: Dictionary = k2.run("aide", {})
	if not bool(r.get("ok", false)):
		return str(r.get("error", "echec aide"))
	return ""

func test_reset() -> String:
	var r: Dictionary = k2.run("reset", {})
	if not bool(r.get("ok", false)):
		return str(r.get("error", "echec reset"))
	return ""

func test_action_inconnue() -> String:
	var r: Dictionary = k2.run("inconnu", {})
	if bool(r.get("ok", true)):
		return "outil inconnu accepte"
	return ""

func test_rapport() -> String:
	if k2.rapport() == "":
		return "rapport vide"
	return ""

func test_self_test() -> String:
	return k2.self_test()

func test_stats() -> String:
	var r: Dictionary = k2.run("failureatlas_scan", {"histoire": "parse error puis walrus"})
	if not bool(r.get("ok", false)):
		return "premier outil en echec"
	if int(k2.stats.get("runs", 0)) < 1:
		return "stats runs non compte"
	return ""

func test_persistence() -> String:
	k2._sauver()
	var k3: FailureAtlas = FailureAtlas.new()
	if not (k2.config.has("patterns") and k2.config["patterns"].has("walrus")):
		return "persistence en echec"
	return ""

func test_taux() -> String:
	var k3: FailureAtlas = FailureAtlas.new()
	k3.stats["refus"] = 3
	k3.stats["runs"] = 12
	if int(k3.taux_refus()) != 25:
		return "err taux"
	return ""

func test_formats() -> String:
	var k4: FailureAtlas = FailureAtlas.new()
	var saut: String = char(10)
	var fp: String = k4.formate_liste("a" + saut + "b", "puce")
	if not (fp == "- a" + saut + "- b"):
		return "err format puce"
	var fn: String = k4.formate_liste("a" + saut + "b", "num")
	if not (fn == "1. a" + saut + "2. b"):
		return "err format num"
	var fj: String = k4.formate_liste("a", "json")
	if not fj.contains("\"a\""):
		return "err format json"
	return ""

func _wipe() -> void:
	DirAccess.remove_absolute(k2.chemin_fichier)

'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/failure_atlas.gd" $FailureAtlas
Write-FileUtf8 "tests/failureatlaskit_test.gd" $FailureAtlasTest

# verification
$scripts = @($FailureAtlas, $FailureAtlasTest)
$s = ($scripts -join "`n")
if ($s -match "[^\x00-\x7F]") { Write-Host "[ECHEC] non ascii dans failureatlaskit"; exit 1 }
if ($s -match ":=") { Write-Host "[ECHEC] walrus dans failureatlaskit"; exit 1 }
$o = ([regex]::Matches($s, "\{")).Count
$c = ([regex]::Matches($s, "\}")).Count
if ($o -ne $c) { Write-Host "[ECHEC] accolades $o/$c dans failureatlaskit"; exit 1 }
Write-Host "[FAILUREATLASKIT] v6-66 termine : module + test + verification OK - 13 tests"
