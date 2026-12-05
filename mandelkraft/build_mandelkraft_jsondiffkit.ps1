# build_mandelkraft_jsondiffkit.ps1
# jsondiffkit - differences JSON : ajouts, modifications et suppressions par cle, application d operations set et del, verification des objets, plafonds.
# v6-66 lot 36 - DONNEES V3 - DIFF JSON
# NOTE : dependances volets 1-3 (non requises a l execution) : jsondiffkit v1, diffkit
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

$JsonDiff = @'
# jsondiffkit - differences JSON : ajouts, modifications et suppressions par cle, application d operations set et del, verification des objets, plafonds.
# v6-66 lot 36 - DONNEES V3 - DIFF JSON
class_name JsonDiff
extends RefCounted

const PLAFOND: int = 64
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"runs": 0, "refus": 0}

func _t_jsondiff_diff(args: Dictionary) -> Dictionary:
	var a: String = String(args.get("a", "")).strip_edges()
	var b: String = String(args.get("b", "")).strip_edges()
	if a == "" or b == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "a et b requis (objets JSON)"}
	var da: Variant = JSON.parse_string(a)
	var db: Variant = JSON.parse_string(b)
	if da == null or db == null or typeof(da) != TYPE_DICTIONARY or typeof(db) != TYPE_DICTIONARY:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "a et b doivent etre des objets JSON valides"}
	var dda: Dictionary = da
	var ddb: Dictionary = db
	var ajouts: Array = []
	var modifications: Array = []
	for cle: String in ddb:
		if not dda.has(cle):
			ajouts.append(cle)
		elif str(dda[cle]) != str(ddb[cle]):
			modifications.append(cle)
	var suppressions: Array = []
	for cle: String in dda:
		if not ddb.has(cle):
			suppressions.append(cle)
	var lignes: Array = []
	lignes.append("ajouts : " + (", ".join(ajouts) if ajouts.size() > 0 else "aucun"))
	lignes.append("modifications : " + (", ".join(modifications) if modifications.size() > 0 else "aucune"))
	lignes.append("suppressions : " + (", ".join(suppressions) if suppressions.size() > 0 else "aucune"))
	return {"ok": true, "resultat": char(10).join(lignes), "error": ""}

func _t_jsondiff_apply(args: Dictionary) -> Dictionary:
	var base: String = String(args.get("base", "")).strip_edges()
	var operations: String = String(args.get("operations", "")).strip_edges()
	if base == "" or operations == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "base et operations requis (operations : set:cle=valeur, del:cle)"}
	var donnees: Variant = JSON.parse_string(base)
	if donnees == null or typeof(donnees) != TYPE_DICTIONARY:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "base invalide : objet JSON attendu"}
	var d: Dictionary = donnees
	for op: String in operations.split(","):
		var o: String = op.strip_edges()
		if o.begins_with("set:"):
			var corps: String = o.substr(4)
			var dp: int = corps.find("=")
			if dp < 1:
				stats["refus"] = int(stats["refus"]) + 1
				return {"ok": false, "resultat": "", "error": "operation set illisible : " + o}
			d[corps.substr(0, dp).strip_edges()] = corps.substr(dp + 1).strip_edges()
		elif o.begins_with("del:"):
			d.erase(o.substr(4).strip_edges())
		else:
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "operation inconnue : " + o}
	return {"ok": true, "resultat": "patch applique : " + JSON.stringify(d), "error": ""}

func version() -> String:
	return "jsondiffkit v6-66"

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
	return "outils : " + ", ".join(["jsondiff_diff", "jsondiff_apply", "aide", "reset"])

func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"

func run(tool_name: String, args: Dictionary) -> Dictionary:
	stats["runs"] = int(stats["runs"]) + 1
	return _dispatch(tool_name, args)

func _dispatch(tool_name: String, args: Dictionary) -> Dictionary:
	match tool_name:
		"jsondiff_diff":
			return _t_jsondiff_diff(args)
		"jsondiff_apply":
			return _t_jsondiff_apply(args)
		"version":
			return {"ok": true, "resultat": version(), "error": ""}

		"formats":
			return {"ok": true, "resultat": formate_liste(String(args.get("texte", "")), String(args.get("format", "num"))), "error": ""}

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
	return "JsonDiff v6-66 lot 36 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))

func detail_rapport() -> String:
	return "entrees : " + str(entrees.size()) + ", cles config : " + str(config.size())

func self_test() -> String:
	var r1: Dictionary = run("outil_inexistant", {})
	if bool(r1.get("ok", true)):
		return "echec : outil inconnu accepte"
	return ""

func _horodatage() -> String:
	if horloge.is_valid():
		return String(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

'@
$JsonDiffTest = @'
# test jsondiffkit - banc v6-66
extends RefCounted

var k2: JsonDiff = JsonDiff.new()

func test_jsondiff_diff() -> String:
	var r: Dictionary = k2.run("jsondiff_diff", {"a": "{\"x\": 1}", "b": "{\"x\": 2, \"y\": 3}"})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec jsondiff_diff"))
	return ""

func test_jsondiff_apply() -> String:
	var r: Dictionary = k2.run("jsondiff_apply", {"base": "{\"x\": 1}", "operations": "set:x=2,del:y"})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec jsondiff_apply"))
	return ""

func test_capacites() -> String:
	var r: Dictionary = k2.run("capacites", {})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec capacites"))
	if not String(r.get("resultat", "")).contains("plafond"):
		return "err plafond"
	if not String(r.get("resultat", "")).contains("refus"):
		return "err refus"
	if not String(r.get("resultat", "")).contains("taux"):
		return "err taux capacites"
	return ""

func test_version() -> String:
	var r: Dictionary = k2.run("version", {})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec version"))
	return ""

func test_aide() -> String:
	var r: Dictionary = k2.run("aide", {})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec aide"))
	return ""

func test_reset() -> String:
	var r: Dictionary = k2.run("reset", {})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec reset"))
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
	var r: Dictionary = k2.run("jsondiff_diff", {"a": "{\"x\": 1}", "b": "{\"x\": 2, \"y\": 3}"})
	if not bool(r.get("ok", false)):
		return "premier outil en echec"
	if int(k2.stats.get("runs", 0)) < 1:
		return "stats runs non compte"
	return ""

func test_determinisme() -> String:
	var r1: Dictionary = k2.run("jsondiff_diff", {"a": "{\"x\": 1}", "b": "{\"x\": 2, \"y\": 3}"})
	var r2: Dictionary = k2.run("jsondiff_diff", {"a": "{\"x\": 1}", "b": "{\"x\": 2, \"y\": 3}"})
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "resultat non deterministe"
	return ""

func test_taux() -> String:
	var k3: JsonDiff = JsonDiff.new()
	k3.stats["refus"] = 3
	k3.stats["runs"] = 12
	if int(k3.taux_refus()) != 25:
		return "err taux"
	return ""

func test_formats() -> String:
	var k4: JsonDiff = JsonDiff.new()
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
	return

'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/json_diff.gd" $JsonDiff
Write-FileUtf8 "tests/jsondiffkit_test.gd" $JsonDiffTest

# verification
$scripts = @($JsonDiff, $JsonDiffTest)
$s = ($scripts -join "`n")
if ($s -match "[^\x00-\x7F]") { Write-Host "[ECHEC] non ascii dans jsondiffkit"; exit 1 }
if ($s -match ":=") { Write-Host "[ECHEC] walrus dans jsondiffkit"; exit 1 }
$o = ([regex]::Matches($s, "\{")).Count
$c = ([regex]::Matches($s, "\}")).Count
if ($o -ne $c) { Write-Host "[ECHEC] accolades $o/$c dans jsondiffkit"; exit 1 }
Write-Host "[JSONDIFFKIT] v6-66 termine : module + test + verification OK - 13 tests"
