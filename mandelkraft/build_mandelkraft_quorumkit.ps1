# build_mandelkraft_quorumkit.ps1 - v6-63 - Lot 14
# Monolithe 134/200 quorumkit : Quorum (IA V2 - MULTI-AGENTS)
# TOOLs : quorum_open, quorum_vote, quorum_result, aide, reset, version (6 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Quorum = @'
# addons/mandelkrafter/ai/core/quorum.gd - classe Quorum - Kit 134 quorumkit - lot 14 - IA V2 - MULTI-AGENTS - v6-63
# quorum de decision : sujets ouverts avec voix requises, votes pour et
# contre avec auto-ouverture a une voix, decompte et verdict,
# persistance.
class_name Quorum
extends RefCounted
const PLAFOND: int = 32
var chemin_fichier: String = "user://ia/quorumkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
func _t_quorum_open(args: Dictionary) -> Dictionary:
	var sujet: String = str(args.get("sujet", "")).strip_edges()
	if sujet == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "sujet attendu : sujet=<nom>"}
	var requis: int = clampi(int(args.get("requis", 2)), 1, 8)
	config[sujet] = {"requis": requis, "pour": 0, "contre": 0, "date": _horodatage()}
	_sauver()
	return {"ok": true, "resultat": "quorum ouvert : " + sujet + " (" + str(requis) + " voix requises)", "error": ""}
func _t_quorum_vote(args: Dictionary) -> Dictionary:
	var sujet: String = str(args.get("sujet", "")).strip_edges()
	var agent: String = str(args.get("agent", "")).strip_edges()
	if sujet == "" or agent == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "args attendus : sujet=<nom>;agent=<nom>;pour=1|0"}
	if not config.has(sujet):
		config[sujet] = {"requis": 1, "pour": 0, "contre": 0, "date": _horodatage()}
	var v: Dictionary = config[sujet]
	if int(args.get("pour", 1)) == 1:
		v["pour"] = int(v["pour"]) + 1
	else:
		v["contre"] = int(v["contre"]) + 1
	_sauver()
	return {"ok": true, "resultat": "vote enregistre : " + agent, "error": ""}
func _t_quorum_result(args: Dictionary) -> Dictionary:
	var sujet: String = str(args.get("sujet", "")).strip_edges()
	if sujet == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "sujet attendu : sujet=<nom>"}
	if not config.has(sujet): return {"ok": false, "resultat": "", "error": "quorum inexistant : " + sujet}
	var v: Dictionary = config[sujet]
	var verdict: String = "rejete"
	if int(v["pour"]) >= int(v["requis"]):
		verdict = "adopte"
	return {"ok": true, "resultat": sujet + " : " + verdict + " (pour " + str(int(v["pour"])) + ", contre " + str(int(v["contre"])) + ", requis " + str(int(v["requis"])) + ")", "error": ""}
func detail_rapport() -> String:
	return "quorums : " + str(config.size())
const ACTIONS: Array = ["quorum_open", "quorum_vote", "quorum_result", "aide", "reset", "version"]
const METHODS: Dictionary = {"quorum_open": "_t_quorum_open", "quorum_vote": "_t_quorum_vote", "quorum_result": "_t_quorum_result", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "quorumkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["quorum_open", "quorum_vote", "quorum_result", "aide", "reset"])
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
	lignes.append("Quorum v6-63")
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
	if f == null: return false
	f.store_string(texte)
	f.close()
	if FileAccess.file_exists(chemin_fichier):
		DirAccess.remove_absolute(chemin_fichier)
	return DirAccess.rename_absolute(tmp, chemin_fichier) == OK
func self_test() -> String:
	var plan: Array = [[{"sujet": "patch", "requis": "2", "action": "quorum_open"}, false], [{"sujet": "patch", "requis": "2"}, true], [{"sujet": "patch", "agent": "a", "pour": "1", "action": "quorum_vote"}, false], [{"sujet": "patch", "requis": "2"}, true], [{"sujet": "patch", "action": "quorum_result"}, false]]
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

$QuorumTest = @'
extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_quorumkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_quorum_open() -> String:
	_wipe()
	var k: Quorum = Quorum.new("user://t_quorumkit/quorum_open.json")
	var r: Dictionary = k.run({"sujet": "patch", "requis": "2", "action": "quorum_open"})
	if not bool(r.get("ok", false)): return "quorum_open : " + str(r.get("error", ""))
	return ""
func test_quorum_vote() -> String:
	_wipe()
	var k: Quorum = Quorum.new("user://t_quorumkit/quorum_vote.json")
	k.run({"sujet": "patch", "requis": "2"})
	var r: Dictionary = k.run({"sujet": "patch", "agent": "a", "pour": "1", "action": "quorum_vote"})
	if not bool(r.get("ok", false)): return "quorum_vote : " + str(r.get("error", ""))
	return ""
func test_quorum_result() -> String:
	_wipe()
	var k: Quorum = Quorum.new("user://t_quorumkit/quorum_result.json")
	k.run({"sujet": "patch", "requis": "2"})
	var r: Dictionary = k.run({"sujet": "patch", "action": "quorum_result"})
	if not bool(r.get("ok", false)): return "quorum_result : " + str(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: Quorum = Quorum.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: Quorum = Quorum.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: Quorum = Quorum.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: Quorum = Quorum.new("user://t_quorumkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: Quorum = Quorum.new("user://t_quorumkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: Quorum = Quorum.new("user://t_quorumkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: Quorum = Quorum.new("user://t_quorumkit/stats.json")
	k.run({"sujet": "patch", "requis": "2", "action": "quorum_open"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_quorumkit/persist.json"
	var k1: Quorum = Quorum.new(chemin)
	var r: Dictionary = k1.run({"sujet": "patch", "agent": "a", "pour": "1", "action": "quorum_vote"})
	if not bool(r.get("ok", false)): return "persistence : quorum_vote en echec : " + str(r.get("error", ""))
	var k2: Quorum = Quorum.new(chemin)
	if not (bool(k2.config.has("patch"))):
		return "persistence : etat perdu apres rechargement"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/quorum.gd" $Quorum
Write-FileUtf8 "tests/quorumkit_test.gd" $QuorumTest

$AllScripts = @($Quorum, $QuorumTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[QUORUMKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[QUORUMKIT] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[QUORUMKIT] err accolades ($ouvrantes / $fermantes)" } }
if ($problemes -gt 0) { Write-Host "[QUORUMKIT] v6-63 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[QUORUMKIT] v6-63 termine : module + test + verification OK - 11 tests"
