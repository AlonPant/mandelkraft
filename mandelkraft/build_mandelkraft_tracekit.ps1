# build_mandelkraft_tracekit.ps1 - v6-63 - Lot 13
# Monolithe 130/200 tracekit : Trace (IA V2 - QUALITE)
# TOOLs : trace_start, trace_end, trace_dump, aide, reset, version (6 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Trace = @'
# addons/mandelkrafter/ai/tools/trace.gd - classe Trace - Kit 130 tracekit - lot 13 - IA V2 - QUALITE - v6-63
# traces d execution : spans nommes ouverts puis fermes, parent
# optionnel pour l arbre, statut visible, persistance des spans, dump
# complet dans le rapport.
class_name Trace
extends RefCounted
const PLAFOND: int = 32
var chemin_fichier: String = "user://ia/tracekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_trace_start(args: Dictionary) -> Dictionary:
	var span: String = str(args.get("span", "")).strip_edges()
	if span == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "span attendu : span=<nom>"}
	if config.has(span): return {"ok": false, "resultat": "", "error": "span deja ouvert : " + span}
	config[span] = {"debut": _horodatage(), "parent": str(args.get("parent", "")), "fin": "", "statut": "ouvert"}
	_sauver()
	return {"ok": true, "resultat": "span ouvert : " + span, "error": ""}
func _t_trace_end(args: Dictionary) -> Dictionary:
	var span: String = str(args.get("span", "")).strip_edges()
	if span == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "span attendu : span=<nom>"}
	if not config.has(span): return {"ok": false, "resultat": "", "error": "span inconnu : " + span}
	var s: Dictionary = config[span]
	s["fin"] = _horodatage()
	s["statut"] = "ferme"
	_sauver()
	return {"ok": true, "resultat": "span ferme : " + span, "error": ""}
func detail_rapport() -> String:
	var ouverts: int = 0
	for cle: String in config.keys():
		var s: Dictionary = config[cle]
		if str(s["statut"]) == "ouvert":
			ouverts += 1
	return "spans : " + str(config.size()) + " (ouverts : " + str(ouverts) + ")"
func _t_trace_dump(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": rapport(), "error": ""}
const ACTIONS: Array = ["trace_start", "trace_end", "trace_dump", "aide", "reset", "version"]
const METHODS: Dictionary = {"trace_start": "_t_trace_start", "trace_end": "_t_trace_end", "trace_dump": "_t_trace_dump", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "tracekit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["trace_start", "trace_end", "trace_dump", "aide", "reset"])
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
	return r
func rapport() -> String:
	var lignes: Array = []
	lignes.append("Trace v6-63")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func _horodatage() -> String:
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
func _charger() -> void:
	if chemin_fichier == "":
		return
	if not FileAccess.file_exists(chemin_fichier):
		return
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var texte: String = f.get_as_text()
	f.close()
	var donnees: Variant = JSON.parse_string(texte)
	if typeof(donnees) != TYPE_DICTIONARY:
		return
	var d: Dictionary = donnees
	if d.has("config") and typeof(d["config"]) == TYPE_DICTIONARY:
		config = d["config"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
func _sauver() -> bool:
	if chemin_fichier == "": return true
	var donnees: Dictionary = {"config": config, "entrees": entrees}
	var texte: String = JSON.stringify(donnees)
	var dossier: String = chemin_fichier.get_base_dir()
	if dossier != "" and not DirAccess.dir_exists_absolute(dossier):
		DirAccess.make_dir_recursive_absolute(dossier)
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(texte)
	f.close()
	if FileAccess.file_exists(chemin_fichier):
		DirAccess.remove_absolute(chemin_fichier)
	return DirAccess.rename_absolute(tmp, chemin_fichier) == OK
func self_test() -> String:
	var plan: Array = [[{"span": "mission1", "parent": "", "action": "trace_start"}, false], [{"span": "mission1"}, true], [{"span": "mission1", "action": "trace_end"}, false], [{"action": "trace_dump"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)):
		return "action inconnue acceptee"
	return ""
'@

$TraceTest = @'
extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_tracekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_trace_start() -> String:
	_wipe()
	var k: Trace = Trace.new("user://t_tracekit/trace_start.json")
	var r: Dictionary = k.run({"span": "mission1", "parent": "", "action": "trace_start"})
	if not bool(r.get("ok", false)): return "trace_start : " + str(r.get("error", ""))
	return ""
func test_trace_end() -> String:
	_wipe()
	var k: Trace = Trace.new("user://t_tracekit/trace_end.json")
	k.run({"span": "mission1"})
	var r: Dictionary = k.run({"span": "mission1", "action": "trace_end"})
	if not bool(r.get("ok", false)): return "trace_end : " + str(r.get("error", ""))
	return ""
func test_trace_dump() -> String:
	_wipe()
	var k: Trace = Trace.new("user://t_tracekit/trace_dump.json")
	var r: Dictionary = k.run({"action": "trace_dump"})
	if not bool(r.get("ok", false)): return "trace_dump : " + str(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: Trace = Trace.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: Trace = Trace.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: Trace = Trace.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: Trace = Trace.new("user://t_tracekit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: Trace = Trace.new("user://t_tracekit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: Trace = Trace.new("user://t_tracekit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: Trace = Trace.new("user://t_tracekit/stats.json")
	k.run({"span": "mission1", "parent": "", "action": "trace_start"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_tracekit/persist.json"
	var k1: Trace = Trace.new(chemin)
	var r: Dictionary = k1.run({"span": "mission1", "action": "trace_start"})
	if not bool(r.get("ok", false)): return "persistence : trace_start en echec : " + str(r.get("error", ""))
	var k2: Trace = Trace.new(chemin)
	if not (bool(k2.config.has("mission1"))):
		return "persistence : etat perdu apres rechargement"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/trace.gd" $Trace
Write-FileUtf8 "tests/tracekit_test.gd" $TraceTest

$AllScripts = @($Trace, $TraceTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[TRACEKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[TRACEKIT] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[TRACEKIT] err accolades ($ouvrantes / $fermantes)" } }
if ($problemes -gt 0) { Write-Host "[TRACEKIT] v6-63 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[TRACEKIT] v6-63 termine : module + test + verification OK - 11 tests"
