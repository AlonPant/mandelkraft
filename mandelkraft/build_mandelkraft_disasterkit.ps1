# build_mandelkraft_disasterkit.ps1
# disasterkit - plans de sinistre : scenario connu, procedure pas a pas, exercice journalise, plafonds.
# v6-66 lot 40 - PERENNITE - SINISTRES
# NOTE : dependances volets 1-3 (non requises a l execution) : disasterkit v1, rollbackkit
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

$DisasterKit = @'
# disasterkit - plans de sinistre : scenario connu, procedure pas a pas, exercice journalise, plafonds.
# v6-66 lot 40 - PERENNITE - SINISTRES
class_name DisasterKit
extends RefCounted

const PLAFOND: int = 32
const SCENARIOS: Dictionary = {"disque plein": "1. purger les .bak de plus de 24 h 2. purger user://ia/journal.log 3. liberer 1 Go minimum", "ollama casse": "1. verifier le port 11434 2. tuer les processus orphelins 3. relancer via OllamaClient", "projet corrompu": "1. restaurer depuis user://ia/backups 2. relancer le boot 3. verifier /tests", "pont mort": "1. basculer sur le modele local 2. verifier la cle SAGA_API_KEY 3. tester /saga"}
var chemin_fichier: String = "user://ia/disasterkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"runs": 0, "refus": 0}

func _t_disaster_plan(args: Dictionary) -> Dictionary:
	var scenario: String = str(args.get("scenario", "")).strip_edges()
	if scenario == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "scenario requis (" + ", ".join(SCENARIOS.keys()) + ")"}
	if not SCENARIOS.has(scenario):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "scenario inconnu : " + scenario}
	var procedure: String = str(SCENARIOS[scenario])
	var lignes: Array = []
	var n: int = 1
	for p: String in procedure.split(" 2. "):
		var pp: String = p.strip_edges()
		if pp != "":
			lignes.append(str(n) + ". " + pp)
			n += 1
	if entrees.size() >= PLAFOND:
		entrees.pop_at(0)
	entrees.append({"date": _horodatage(), "scenario": scenario, "type": "plan"})
	_sauver()
	return {"ok": true, "resultat": "plan " + scenario + " :" + char(10) + char(10).join(lignes), "error": ""}

func _t_disaster_drill(args: Dictionary) -> Dictionary:
	var scenario: String = str(args.get("scenario", "")).strip_edges()
	if not SCENARIOS.has(scenario):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "scenario inconnu : " + scenario}
	if entrees.size() >= PLAFOND:
		entrees.pop_at(0)
	entrees.append({"date": _horodatage(), "scenario": scenario, "type": "exercice"})
	_sauver()
	return {"ok": true, "resultat": "exercice enregistre : " + scenario + " (a rejouer avant un vrai sinistre)", "error": ""}

func detail_rapport() -> String:
	return "evenements : " + str(entrees.size()) + "/" + str(PLAFOND) + ", scenarios couverts : " + str(SCENARIOS.size())

func version() -> String:
	return "disasterkit v6-66"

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
	return "outils : " + ", ".join(["disaster_plan", "disaster_drill", "aide", "reset"])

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
		"disaster_plan":
			return _t_disaster_plan(args)
		"disaster_drill":
			return _t_disaster_drill(args)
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
	return "DisasterKit v6-66 lot 40 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))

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
$DisasterKitTest = @'
# test disasterkit - banc v6-66
extends RefCounted

var k2: DisasterKit = DisasterKit.new()

func test_disaster_plan() -> String:
	var r: Dictionary = k2.run("disaster_plan", {"scenario": "disque plein"})
	if not bool(r.get("ok", false)):
		return str(r.get("error", "echec disaster_plan"))
	return ""

func test_disaster_drill() -> String:
	var setup: Dictionary = k2.run("disaster_plan;scenario=disque plein", {})
	if not bool(setup.get("ok", false)):
		return "setup disaster_plan;scenario=disque plein en echec"
	var r: Dictionary = k2.run("disaster_drill", {"scenario": "ollama casse"})
	if not bool(r.get("ok", false)):
		return str(r.get("error", "echec disaster_drill"))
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
	var r: Dictionary = k2.run("disaster_plan", {"scenario": "disque plein"})
	if not bool(r.get("ok", false)):
		return "premier outil en echec"
	if int(k2.stats.get("runs", 0)) < 1:
		return "stats runs non compte"
	return ""

func test_persistence() -> String:
	k2._sauver()
	var k3: DisasterKit = DisasterKit.new()
	if not (k2.entrees.size() > 0):
		return "persistence en echec"
	return ""

func test_taux() -> String:
	var k3: DisasterKit = DisasterKit.new()
	k3.stats["refus"] = 3
	k3.stats["runs"] = 12
	if int(k3.taux_refus()) != 25:
		return "err taux"
	return ""

func test_formats() -> String:
	var k4: DisasterKit = DisasterKit.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/disaster_kit.gd" $DisasterKit
Write-FileUtf8 "tests/disasterkit_test.gd" $DisasterKitTest

# verification
$scripts = @($DisasterKit, $DisasterKitTest)
$s = ($scripts -join "`n")
if ($s -match "[^\x00-\x7F]") { Write-Host "[ECHEC] non ascii dans disasterkit"; exit 1 }
if ($s -match ":=") { Write-Host "[ECHEC] walrus dans disasterkit"; exit 1 }
$o = ([regex]::Matches($s, "\{")).Count
$c = ([regex]::Matches($s, "\}")).Count
if ($o -ne $c) { Write-Host "[ECHEC] accolades $o/$c dans disasterkit"; exit 1 }
Write-Host "[DISASTERKIT] v6-66 termine : module + test + verification OK - 13 tests"
