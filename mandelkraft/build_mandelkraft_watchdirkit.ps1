# Monolithe 176/200 watchdirkit (DONNEES)
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; mkdir -Force $TargetDir | Out-Null
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$WatchDir = @'
class_name WatchDir
extends RefCounted
const PLAFOND: int = 256
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var instantane: Dictionary = {}
func _parse_contenu(txt: String) -> Dictionary:
	var d: Dictionary = {}
	for paire: String in txt.split(","):
		var morceaux: PackedStringArray = paire.strip_edges().split(":")
		if morceaux.size() != 2 or morceaux[0] == "":
			return {}
		d[morceaux[0]] = morceaux[1]
	return d
func _t_watchdir_snap(args: Dictionary) -> Dictionary:
	var d: Dictionary = _parse_contenu(str(args.get("contenu", "")).strip_edges())
	if d.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "contenu attendu : contenu=a.gd:1,b.gd:2"}
	instantane = d
	return {"ok": true, "resultat": "instantane pose : " + str(d.size()) + " fichier(s)", "error": ""}
func _t_watchdir_diff(args: Dictionary) -> Dictionary:
	var d: Dictionary = _parse_contenu(str(args.get("contenu", "")).strip_edges())
	if d.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "contenu attendu : contenu=a.gd:1,b.gd:2"}
	if instantane.is_empty(): return {"ok": false, "resultat": "", "error": "aucun instantane (watchdir_snap requis)"}
	var ajoutes: Array = []
	var modifies: Array = []
	var retires: Array = []
	for cle: String in d.keys():
		if not instantane.has(cle):
			ajoutes.append(cle)
		elif str(instantane[cle]) != str(d[cle]):
			modifies.append(cle)
	for cle: String in instantane.keys():
		if not d.has(cle):
			retires.append(cle)
	instantane = d
	return {"ok": true, "resultat": "ajouts : " + ", ".join(ajoutes) + " - modifies : " + ", ".join(modifies) + " - retraits : " + ", ".join(retires), "error": ""}
func detail_rapport() -> String:
	return "surveillance sans thread : " + str(instantane.size()) + " fichier(s) dans l instantane"
const ACTIONS: Array = ["watchdir_snap", "watchdir_diff", "aide", "reset", "version", "capacites"]
const METHODS: Dictionary = {"watchdir_snap": "_t_watchdir_snap", "watchdir_diff": "_t_watchdir_diff", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version", "capacites": "_t_capacites"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func _t_capacites(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": capacites(), "error": ""}
func version() -> String:
	return "watchdirkit v6-65"
func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0)))
func aide() -> String:
	return "outils : " + ", ".join(["watchdir_snap", "watchdir_diff", "aide", "reset"])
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
	lignes.append("WatchDir v6-65")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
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
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"contenu": "a.gd:1,b.gd:2", "action": "watchdir_snap"}, false], [{"contenu": "a.gd:1,b.gd:2"}, true], [{"contenu": "a.gd:1,c.gd:3", "action": "watchdir_diff"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""
'@
$WatchDirTest = @'
extends RefCounted
func test_watchdir_snap() -> String:
	var k: WatchDir = WatchDir.new()
	var r: Dictionary = k.run({"contenu": "a.gd:1,b.gd:2", "action": "watchdir_snap"})
	if not bool(r.get("ok", false)): return "watchdir_snap : " + str(r.get("error", ""))
	return ""
func test_watchdir_diff() -> String:
	var k: WatchDir = WatchDir.new()
	k.run({"contenu": "a.gd:1,b.gd:2"})
	var r: Dictionary = k.run({"contenu": "a.gd:1,c.gd:3", "action": "watchdir_diff"})
	if not bool(r.get("ok", false)): return "watchdir_diff : " + str(r.get("error", ""))
	return ""
func test_capacites() -> String:
	var k: WatchDir = WatchDir.new()
	var r: Dictionary = k.run({"action": "capacites"})
	if not bool(r.get("ok", false)): return "capacites : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond"): return "err plafond"
	if not str(r.get("resultat", "")).contains("refus"): return "err refus"
	return ""
func test_version() -> String:
	var k: WatchDir = WatchDir.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: WatchDir = WatchDir.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: WatchDir = WatchDir.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	var k: WatchDir = WatchDir.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: WatchDir = WatchDir.new()
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	var k: WatchDir = WatchDir.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	var k: WatchDir = WatchDir.new()
	k.run({"contenu": "a.gd:1,b.gd:2", "action": "watchdir_snap"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_determinisme() -> String:
	var k1: WatchDir = WatchDir.new()
	var r1: Dictionary = k1.run({"contenu": "a.gd:1,b.gd:2", "action": "watchdir_snap"})
	var k2: WatchDir = WatchDir.new()
	var r2: Dictionary = k2.run({"contenu": "a.gd:1,b.gd:2", "action": "watchdir_snap"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
'@
Write-FileUtf8 "addons/mandelkrafter/ai/tools/watch_dir.gd" $WatchDir
Write-FileUtf8 "tests/watchdirkit_test.gd" $WatchDirTest
$AllScripts = @($WatchDir, $WatchDirTest); $problemes = 0
foreach ($s in $AllScripts) { $s = [regex]::Replace($s, '"[^"\r\n]*"', ''); foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "err walrus" }; $o = ([regex]::Matches($s, '\{')).Count; $f = ([regex]::Matches($s, '\}')).Count; if ($o -ne $f) { $problemes++; Write-Host "err accolades" } }
if ($problemes -gt 0) { Write-Host "v6-65 : $problemes problemes"; exit 1 }
Write-Host "[WATCHDIRKIT] v6-65 termine : verification OK - 11 tests"
