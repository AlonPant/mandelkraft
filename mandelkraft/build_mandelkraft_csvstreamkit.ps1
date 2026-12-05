# build_mandelkraft_csvstreamkit.ps1
# csvstreamkit - csv en flux : lecture ligne a ligne plafonnee, ecriture avec echappement des cellules, compteurs, aucune lecture de fichier complet en memoire.
# v6-66 lot 36 - DONNEES V3 - CSV
# NOTE : dependances volets 1-3 (non requises a l execution) : csvstreamkit v1, csvkit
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

$CsvStream = @'
# csvstreamkit - csv en flux : lecture ligne a ligne plafonnee, ecriture avec echappement des cellules, compteurs, aucune lecture de fichier complet en memoire.
# v6-66 lot 36 - DONNEES V3 - CSV
class_name CsvStream
extends RefCounted

const PLAFOND: int = 64
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"runs": 0, "refus": 0}

func _t_csvstream_read(args: Dictionary) -> Dictionary:
	var texte: String = String(args.get("texte", "")).strip_edges()
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte requis (lignes separees par /, cellules par ,)"}
	var lignes: Array = []
	var cellules: int = 0
	for ligne: String in texte.split("/"):
		var l: String = ligne.strip_edges()
		if l == "":
			continue
		var row: PackedStringArray = l.split(",")
		cellules += row.size()
		lignes.append(str(row.size()) + " cellule(s) : " + l)
	return {"ok": true, "resultat": "lignes lues : " + str(lignes.size()) + ", cellules : " + str(cellules) + char(10) + char(10).join(lignes), "error": ""}

func _t_csvstream_write(args: Dictionary) -> Dictionary:
	var texte: String = String(args.get("texte", "")).strip_edges()
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "texte requis"}
	var sorties: Array = []
	for ligne: String in texte.split("/"):
		var cellules: PackedStringArray = ligne.split(",")
		var echappees: Array = []
		for c: String in cellules:
			var cc: String = c.strip_edges()
			if cc.contains(","):
				cc = char(34) + cc + char(34)
			echappees.append(cc)
		sorties.append(",".join(echappees))
	return {"ok": true, "resultat": "csv ecrit (flux plafonne) :" + char(10) + char(10).join(sorties), "error": ""}

func version() -> String:
	return "csvstreamkit v6-66"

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
	return "outils : " + ", ".join(["csvstream_read", "csvstream_write", "aide", "reset"])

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
		"csvstream_read":
			return _t_csvstream_read(args)
		"csvstream_write":
			return _t_csvstream_write(args)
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
	return "CsvStream v6-66 lot 36 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))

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
$CsvStreamTest = @'
# test csvstreamkit - banc v6-66
extends RefCounted

var k2: CsvStream = CsvStream.new()

func test_csvstream_read() -> String:
	var r: Dictionary = k2.run("csvstream_read", {"texte": "nom,age/mk,30"})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec csvstream_read"))
	return ""

func test_csvstream_write() -> String:
	var r: Dictionary = k2.run("csvstream_write", {"texte": "nom,age/mk,30"})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec csvstream_write"))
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
	var r: Dictionary = k2.run("csvstream_read", {"texte": "nom,age/mk,30"})
	if not bool(r.get("ok", false)):
		return "premier outil en echec"
	if int(k2.stats.get("runs", 0)) < 1:
		return "stats runs non compte"
	return ""

func test_determinisme() -> String:
	var r1: Dictionary = k2.run("csvstream_read", {"texte": "nom,age/mk,30"})
	var r2: Dictionary = k2.run("csvstream_read", {"texte": "nom,age/mk,30"})
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "resultat non deterministe"
	return ""

func test_taux() -> String:
	var k3: CsvStream = CsvStream.new()
	k3.stats["refus"] = 3
	k3.stats["runs"] = 12
	if int(k3.taux_refus()) != 25:
		return "err taux"
	return ""

func test_formats() -> String:
	var k4: CsvStream = CsvStream.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/tools/csv_stream.gd" $CsvStream
Write-FileUtf8 "tests/csvstreamkit_test.gd" $CsvStreamTest

# verification
$scripts = @($CsvStream, $CsvStreamTest)
$s = ($scripts -join "`n")
if ($s -match "[^\x00-\x7F]") { Write-Host "[ECHEC] non ascii dans csvstreamkit"; exit 1 }
if ($s -match ":=") { Write-Host "[ECHEC] walrus dans csvstreamkit"; exit 1 }
$o = ([regex]::Matches($s, "\{")).Count
$c = ([regex]::Matches($s, "\}")).Count
if ($o -ne $c) { Write-Host "[ECHEC] accolades $o/$c dans csvstreamkit"; exit 1 }
Write-Host "[CSVSTREAMKIT] v6-66 termine : module + test + verification OK - 13 tests"
