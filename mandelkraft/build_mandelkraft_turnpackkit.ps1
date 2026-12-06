# build_mandelkraft_turnpackkit.ps1 - v6-63 - Lot 13
# Monolithe 128/200 turnpackkit : TurnPack (IA V2 - QUALITE)
# TOOLs : turnpack_build, turnpack_diff, aide, reset, version (5 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$TurnPack = @'
# addons/mandelkrafter/ai/core/turn_pack.gd - classe TurnPack - Kit 128 turnpackkit - lot 13 - IA V2 - QUALITE - v6-63
# construction deterministe des packs de tour : sections systeme,
# contexte, outils et consigne dans un ordre stable, empreinte du pack,
# comparaison de deux empreintes pour le KV-cache.
class_name TurnPack
extends RefCounted
const PLAFOND: int = 32
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
func _t_turnpack_build(args: Dictionary) -> Dictionary:
	var systeme: String = str(args.get("systeme", "")).strip_edges()
	var contexte: String = str(args.get("contexte", "")).strip_edges()
	var consigne: String = str(args.get("consigne", "")).strip_edges()
	if systeme == "" or consigne == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "args attendus : systeme=<texte>;contexte=<texte>;consigne=<texte>"}
	var sections: Array = ["SYSTEME", "CONTEXTE", "OUTILS", "CONSIGNE"]
	var valeurs: Dictionary = {"SYSTEME": systeme, "CONTEXTE": contexte, "OUTILS": "(catalogue stable)", "CONSIGNE": consigne}
	var parties: Array = []
	for section: String in sections:
		parties.append("[" + section + "]")
		parties.append(str(valeurs[section]))
	var pack: String = "\n".join(parties)
	return {"ok": true, "resultat": "pack " + str(pack.length()) + " car, empreinte " + str(pack.hash()) + " (ordre stable, KV-cache stable)", "error": ""}
func _t_turnpack_diff(args: Dictionary) -> Dictionary:
	var a: String = str(args.get("empreinte_a", "")).strip_edges()
	var b: String = str(args.get("empreinte_b", "")).strip_edges()
	if a == "" or b == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "args attendus : empreinte_a=<hash>;empreinte_b=<hash>"}
	if a == b: return {"ok": true, "resultat": "packs identiques : KV-cache conservable", "error": ""}
	return {"ok": true, "resultat": "variation detectee : KV-cache a reconstituer", "error": ""}
func detail_rapport() -> String:
	return "construction deterministe des packs de tour"
const ACTIONS: Array = ["turnpack_build", "turnpack_diff", "aide", "reset", "version"]
const METHODS: Dictionary = {"turnpack_build": "_t_turnpack_build", "turnpack_diff": "_t_turnpack_diff", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "turnpackkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["turnpack_build", "turnpack_diff", "aide", "reset"])
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
		_journaliser(action)
	else:
		_journaliser("refus " + action)
	return r
func rapport() -> String:
	var lignes: Array = []
	lignes.append("TurnPack v6-63")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func _horodatage() -> String:
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"systeme": "s", "contexte": "c", "consigne": "f", "action": "turnpack_build"}, false], [{"empreinte_a": "aa", "empreinte_b": "aa", "action": "turnpack_diff"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""

'@

$TurnPackTest = @'
extends RefCounted
func test_turnpack_build() -> String:
	var k: TurnPack = TurnPack.new()
	var r: Dictionary = k.run({"systeme": "s", "contexte": "c", "consigne": "f", "action": "turnpack_build"})
	if not bool(r.get("ok", false)): return "turnpack_build : " + str(r.get("error", ""))
	return ""
func test_turnpack_diff() -> String:
	var k: TurnPack = TurnPack.new()
	var r: Dictionary = k.run({"empreinte_a": "aa", "empreinte_b": "aa", "action": "turnpack_diff"})
	if not bool(r.get("ok", false)): return "turnpack_diff : " + str(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: TurnPack = TurnPack.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: TurnPack = TurnPack.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: TurnPack = TurnPack.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	var k: TurnPack = TurnPack.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: TurnPack = TurnPack.new()
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	var k: TurnPack = TurnPack.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	var k: TurnPack = TurnPack.new()
	k.run({"systeme": "s", "contexte": "c", "consigne": "f", "action": "turnpack_build"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_determinisme() -> String:
	var k1: TurnPack = TurnPack.new()
	var r1: Dictionary = k1.run({"systeme": "s", "contexte": "c", "consigne": "f", "action": "turnpack_build"})
	var k2: TurnPack = TurnPack.new()
	var r2: Dictionary = k2.run({"systeme": "s", "contexte": "c", "consigne": "f", "action": "turnpack_build"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/turn_pack.gd" $TurnPack
Write-FileUtf8 "tests/turnpackkit_test.gd" $TurnPackTest

$AllScripts = @($TurnPack, $TurnPackTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[TURNPACKKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[TURNPACKKIT] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[TURNPACKKIT] err accolades ($ouvrantes / $fermantes)" } }
if ($problemes -gt 0) { Write-Host "[TURNPACKKIT] v6-63 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[TURNPACKKIT] v6-63 termine : module + test + verification OK - 10 tests"
