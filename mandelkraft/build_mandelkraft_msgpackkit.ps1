# build_mandelkraft_msgpackkit.ps1
# msgpackkit - sous-ensemble msgpack : entier 32 bits et chaine courte, paquet hexadecimal, decompactage avec verification, plafonds, aucun type exotique.
# v6-66 lot 36 - DONNEES V3 - MSGPACK
# NOTE : dependances volets 1-3 (non requises a l execution) : msgpackkit v1, binformatkit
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

$MsgPack = @'
# msgpackkit - sous-ensemble msgpack : entier 32 bits et chaine courte, paquet hexadecimal, decompactage avec verification, plafonds, aucun type exotique.
# v6-66 lot 36 - DONNEES V3 - MSGPACK
class_name MsgPack
extends RefCounted

const PLAFOND: int = 16
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"runs": 0, "refus": 0}

func _t_msgpack_pack(args: Dictionary) -> Dictionary:
	var valeur: String = String(args.get("valeur", "")).strip_edges()
	if valeur == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "valeur requise"}
	if valeur.length() > 255:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "valeur trop longue (255 max)"}
	var chiffres: bool = valeur.length() > 0
	for c: String in valeur:
		if c < "0" or c > "9":
			chiffres = false
	if chiffres:
		var n: int = valeur.to_int()
		var hexa: String = "%08x" % n
		return {"ok": true, "resultat": "paquet : 01" + hexa, "error": ""}
	var charge: PackedByteArray = valeur.to_utf8_buffer()
	if charge.size() > 31:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "chaine trop longue pour le sous-ensemble (31 max)"}
	var octets: PackedByteArray = PackedByteArray()
	octets.append(160 + charge.size())
	octets.append_array(charge)
	return {"ok": true, "resultat": "paquet : " + octets.hex_encode(), "error": ""}

func _t_msgpack_unpack(args: Dictionary) -> Dictionary:
	var paquet: String = String(args.get("paquet", "")).strip_edges()
	if paquet == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "paquet hex requis"}
	var octets: PackedByteArray = paquet.hex_decode()
	if octets.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "paquet vide ou hex invalide"}
	var t: int = octets[0]
	if t == 1:
		if octets.size() < 5:
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "entier tronque"}
		var n: int = octets[1] * 16777216 + octets[2] * 65536 + octets[3] * 256 + octets[4]
		return {"ok": true, "resultat": "valeur : " + str(n), "error": ""}
	if t >= 160 and t <= 191:
		var longueur: int = t - 160
		if octets.size() - 1 != longueur:
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "longueur incoherente"}
		return {"ok": true, "resultat": "valeur : " + octets.slice(1).get_string_from_utf8(), "error": ""}
	stats["refus"] = int(stats["refus"]) + 1
	return {"ok": false, "resultat": "", "error": "type non supporte dans le sous-ensemble : " + str(t)}

func version() -> String:
	return "msgpackkit v6-66"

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
	return "outils : " + ", ".join(["msgpack_pack", "msgpack_unpack", "aide", "reset"])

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
		"msgpack_pack":
			return _t_msgpack_pack(args)
		"msgpack_unpack":
			return _t_msgpack_unpack(args)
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
	return "MsgPack v6-66 lot 36 - runs : " + str(int(stats.get("runs", 0))) + ", refus : " + str(int(stats.get("refus", 0)))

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
$MsgPackTest = @'
# test msgpackkit - banc v6-66
extends RefCounted

var k2: MsgPack = MsgPack.new()

func test_msgpack_pack() -> String:
	var r: Dictionary = k2.run("msgpack_pack", {"valeur": "300"})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec msgpack_pack"))
	return ""

func test_msgpack_unpack() -> String:
	var r: Dictionary = k2.run("msgpack_unpack", {"paquet": "a7626f6e6a6f7572"})
	if not bool(r.get("ok", false)):
		return String(r.get("error", "echec msgpack_unpack"))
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
	var r: Dictionary = k2.run("msgpack_pack", {"valeur": "300"})
	if not bool(r.get("ok", false)):
		return "premier outil en echec"
	if int(k2.stats.get("runs", 0)) < 1:
		return "stats runs non compte"
	return ""

func test_determinisme() -> String:
	var r1: Dictionary = k2.run("msgpack_pack", {"valeur": "300"})
	var r2: Dictionary = k2.run("msgpack_pack", {"valeur": "300"})
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "resultat non deterministe"
	return ""

func test_taux() -> String:
	var k3: MsgPack = MsgPack.new()
	k3.stats["refus"] = 3
	k3.stats["runs"] = 12
	if int(k3.taux_refus()) != 25:
		return "err taux"
	return ""

func test_formats() -> String:
	var k4: MsgPack = MsgPack.new()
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

Write-FileUtf8 "addons/mandelkrafter/ai/tools/msgpack.gd" $MsgPack
Write-FileUtf8 "tests/msgpackkit_test.gd" $MsgPackTest

# verification
$scripts = @($MsgPack, $MsgPackTest)
$s = ($scripts -join "`n")
if ($s -match "[^\x00-\x7F]") { Write-Host "[ECHEC] non ascii dans msgpackkit"; exit 1 }
if ($s -match ":=") { Write-Host "[ECHEC] walrus dans msgpackkit"; exit 1 }
$o = ([regex]::Matches($s, "\{")).Count
$c = ([regex]::Matches($s, "\}")).Count
if ($o -ne $c) { Write-Host "[ECHEC] accolades $o/$c dans msgpackkit"; exit 1 }
Write-Host "[MSGPACKKIT] v6-66 termine : module + test + verification OK - 13 tests"
