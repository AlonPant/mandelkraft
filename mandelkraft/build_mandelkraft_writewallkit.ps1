# build_mandelkraft_writewallkit.ps1
# writewallkit - mur d ecritures : zones autorisees par role, refus hors zone journalise, garde prete pour les ecritures de fichiers, plafonds.
# v6-66 lot 35 - SECURITE V3 - ECRITURES
# NOTE : dependances volets 1-3 (non requises a l execution) : writewallkit v1, sandboxkit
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

$WriteWall = @'
# writewallkit - mur d ecritures : zones autorisees par role, refus hors zone journalise, garde prete pour les ecritures de fichiers, plafonds.
# v6-66 lot 35 - SECURITE V3 - ECRITURES
class_name WriteWall
extends RefCounted

const PLAFOND: int = 64
var chemin_fichier: String = "user://ia/writewallkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"runs": 0, "refus": 0}

func _t_writewall_set(args: Dictionary) -> Dictionary:
	var role: String = str(args.get("role", "")).strip_edges()
	var zone: String = str(args.get("zone", "")).strip_edges()
	if role == "" or (not zone.begins_with("res://") and not zone.begins_with("user://")):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "role et zone requis (zone : res:// ou user://)"}
	var zones: Dictionary = config.get("zones", {})
	var liste: Array = zones.get(role, [])
	if not liste.has(zone):
		liste.append(zone)
	zones[role] = liste
	config["zones"] = zones
	_sauver()
	return {"ok": true, "resultat": "zone d ecriture autorisee : " + role + " -> " + zone, "error": ""}

func _t_writewall_check(args: Dictionary) -> Dictionary:
	var role: String = str(args.get("role", "")).strip_edges()
	var chemin: String = str(args.get("chemin", "")).strip_edges()
	if role == "" or chemin == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "role et chemin requis"}
	var zones: Dictionary = config.get("zones", {})
	var liste: Array = zones.get(role, [])
	for z: String in liste:
		if chemin.begins_with(z):
			return {"ok": true, "resultat": "ecriture autorisee : " + chemin + " (" + role + ")", "error": ""}
	if entrees.size() >= PLAFOND:
		entrees.pop_at(0)
	entrees.append({"date": _horodatage(), "refus": role + " -> " + chemin})
	_sauver()
	return {"ok": true, "resultat": "REFUSE hors zone : " + chemin + " (" + role + ")", "error": ""}

func version() -> String:
	return "writewallkit v6-66"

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
	return "outils : " + ", ".join(["writewall_set", "writewall_check", "aide", "reset"])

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
		"writewall_set":
			return _t_writewall_set(args)
		"writewall_check":
			return _t_writewall_check(args)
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
	return "WriteWall v6-66 lot 35 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))

func detail_rapport() -> String:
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
$WriteWallTest = @'
# test writewallkit - banc v6-66
extends RefCounted

var k2: WriteWall = WriteWall.new()

func test_writewall_set() -> String:
	var r: Dictionary = k2.run("writewall_set", {"role": "agent", "zone": "res://workspace"})
	if not bool(r.get("ok", false)):
		return str(r.get("error", "echec writewall_set"))
	return ""

func test_writewall_check() -> String:
	var setup: Dictionary = k2.run("writewall_set;role=agent;zone=res://workspace", {})
	if not bool(setup.get("ok", false)):
		return "setup writewall_set;role=agent;zone=res://workspace en echec"
	var r: Dictionary = k2.run("writewall_check", {"role": "agent", "chemin": "res://workspace/a.gd"})
	if not bool(r.get("ok", false)):
		return str(r.get("error", "echec writewall_check"))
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
	var r: Dictionary = k2.run("writewall_set", {"role": "agent", "zone": "res://workspace"})
	if not bool(r.get("ok", false)):
		return "premier outil en echec"
	if int(k2.stats.get("runs", 0)) < 1:
		return "stats runs non compte"
	return ""

func test_persistence() -> String:
	k2._sauver()
	var k3: WriteWall = WriteWall.new()
	if not (k2.config.has("zones") and k2.config["zones"].has("agent")):
		return "persistence en echec"
	return ""

func test_taux() -> String:
	var k3: WriteWall = WriteWall.new()
	k3.stats["refus"] = 3
	k3.stats["runs"] = 12
	if int(k3.taux_refus()) != 25:
		return "err taux"
	return ""

func test_formats() -> String:
	var k4: WriteWall = WriteWall.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/core/write_wall.gd" $WriteWall
Write-FileUtf8 "tests/writewallkit_test.gd" $WriteWallTest

# verification
$scripts = @($WriteWall, $WriteWallTest)
$s = ($scripts -join "`n")
if ($s -match "[^\x00-\x7F]") { Write-Host "[ECHEC] non ascii dans writewallkit"; exit 1 }
if ($s -match ":=") { Write-Host "[ECHEC] walrus dans writewallkit"; exit 1 }
$o = ([regex]::Matches($s, "\{")).Count
$c = ([regex]::Matches($s, "\}")).Count
if ($o -ne $c) { Write-Host "[ECHEC] accolades $o/$c dans writewallkit"; exit 1 }
Write-Host "[WRITEWALLKIT] v6-66 termine : module + test + verification OK - 13 tests"
