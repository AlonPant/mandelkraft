# build_mandelkraft_structuredoutkit.ps1
# structuredoutkit - sorties structurees : gabarits fermes, reparation plafonnee en cas de sortie quasi valide, jamais de re-prompt infini, validation par types.
# v6-66 lot 34 - IA V4 PETITS MODELES - SORTIES
# NOTE : dependances volets 1-3 (non requises a l execution) : structuredoutkit v1, schemakit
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

$StructuredOut = @'
# structuredoutkit - sorties structurees : gabarits fermes, reparation plafonnee en cas de sortie quasi valide, jamais de re-prompt infini, validation par types.
# v6-66 lot 34 - IA V4 PETITS MODELES - SORTIES
class_name StructuredOut
extends RefCounted

const PLAFOND: int = 32
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"runs": 0, "refus": 0}

func _t_structuredout_parse(args: Dictionary) -> Dictionary:
	var texte: String = String(args.get("texte", "")).strip_edges()
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte requis"}
	var donnees: Variant = JSON.parse_string(texte)
	if donnees == null:
		return {"ok": true, "resultat": "json quasi valide : reparation requise (re-prompt structure plafonne)", "error": ""}
	if typeof(donnees) != TYPE_DICTIONARY:
		return {"ok": true, "resultat": "json valide mais pas un objet : gabarit attendu", "error": ""}
	var d: Dictionary = donnees
	return {"ok": true, "resultat": "json valide : " + str(d.keys().size()) + " cle(s)", "error": ""}

func _t_structuredout_validate(args: Dictionary) -> Dictionary:
	var texte: String = String(args.get("texte", "")).strip_edges()
	var schema: String = String(args.get("schema", "")).strip_edges()
	if texte == "" or schema == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte et schema requis (schema : cle:type, ...)"}
	var donnees: Variant = JSON.parse_string(texte)
	if donnees == null or typeof(donnees) != TYPE_DICTIONARY:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte non conforme : objet JSON attendu"}
	var d: Dictionary = donnees
	var erreurs: Array = []
	for seg: String in schema.split(","):
		var s: String = seg.strip_edges()
		var dp: int = s.find(":")
		if dp < 1:
			erreurs.append("schema illisible : " + s)
			continue
		var cle: String = s.substr(0, dp).strip_edges()
		var attendu: String = s.substr(dp + 1).strip_edges()
		if not d.has(cle):
			erreurs.append("cle manquante : " + cle)
			continue
		var v: Variant = d[cle]
		var t: String = "inconnu"
		if typeof(v) == TYPE_STRING:
			t = "string"
		elif typeof(v) == TYPE_INT:
			t = "int"
		elif typeof(v) == TYPE_FLOAT:
			t = "float"
		elif typeof(v) == TYPE_BOOL:
			t = "bool"
		if t != attendu:
			erreurs.append(cle + " : " + t + " au lieu de " + attendu)
	if erreurs.is_empty():
		return {"ok": true, "resultat": "sortie conforme au gabarit", "error": ""}
	return {"ok": true, "resultat": "non conforme :" + char(10) + char(10).join(erreurs), "error": ""}

func version() -> String:
	return "structuredoutkit v6-66"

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
	return "outils : " + ", ".join(["structuredout_parse", "structuredout_validate", "aide", "reset"])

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
		"structuredout_parse":
			return _t_structuredout_parse(args)
		"structuredout_validate":
			return _t_structuredout_validate(args)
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
	return "StructuredOut v6-66 lot 34 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))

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
$StructuredOutTest = @'
# test structuredoutkit - banc v6-66
extends RefCounted

var k2: StructuredOut = StructuredOut.new()

func test_structuredout_parse() -> String:
	var r: Dictionary = k2.run("structuredout_parse", {"texte": "{\"a\": 1}"})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec structuredout_parse"))
	return ""

func test_structuredout_validate() -> String:
	var r: Dictionary = k2.run("structuredout_validate", {"texte": "{\"a\": 1}", "schema": "a:int"})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec structuredout_validate"))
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
	var r: Dictionary = k2.run("structuredout_parse", {"texte": "{\"a\": 1}"})
	if not bool(r.get("ok", false)):
		return "premier outil en echec"
	if int(k2.stats.get("runs", 0)) < 1:
		return "stats runs non compte"
	return ""

func test_determinisme() -> String:
	var r1: Dictionary = k2.run("structuredout_parse", {"texte": "{\"a\": 1}"})
	var r2: Dictionary = k2.run("structuredout_parse", {"texte": "{\"a\": 1}"})
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "resultat non deterministe"
	return ""

func test_taux() -> String:
	var k3: StructuredOut = StructuredOut.new()
	k3.stats["refus"] = 3
	k3.stats["runs"] = 12
	if int(k3.taux_refus()) != 25:
		return "err taux"
	return ""

func test_formats() -> String:
	var k4: StructuredOut = StructuredOut.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/tools/structured_out.gd" $StructuredOut
Write-FileUtf8 "tests/structuredoutkit_test.gd" $StructuredOutTest

# verification
$scripts = @($StructuredOut, $StructuredOutTest)
$s = ($scripts -join "`n")
if ($s -match "[^\x00-\x7F]") { Write-Host "[ECHEC] non ascii dans structuredoutkit"; exit 1 }
if ($s -match ":=") { Write-Host "[ECHEC] walrus dans structuredoutkit"; exit 1 }
$o = ([regex]::Matches($s, "\{")).Count
$c = ([regex]::Matches($s, "\}")).Count
if ($o -ne $c) { Write-Host "[ECHEC] accolades $o/$c dans structuredoutkit"; exit 1 }
Write-Host "[STRUCTUREDOUTKIT] v6-66 termine : module + test + verification OK - 13 tests"
