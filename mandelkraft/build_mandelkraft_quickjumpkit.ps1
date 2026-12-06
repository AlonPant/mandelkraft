# Monolithe 163/200 quickjumpkit (INTERFACE)
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; mkdir -Force $TargetDir | Out-Null
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$QuickJump = @'
class_name QuickJump
extends RefCounted
const PLAFOND: int = 4000
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var index: Array = []
func indexer(chemins: Array) -> void:
	index.clear()
	for c: String in chemins:
		if index.size() >= PLAFOND:
			break
		index.append(c)
func _t_quickjump_find(args: Dictionary) -> Dictionary:
	var fragment: String = str(args.get("fragment", "")).strip_edges().to_lower()
	if fragment == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "fragment attendu : fragment=<texte>"}
	var resultats: Array = []
	for chemin: String in index:
		var score: int = 0
		var consecutif: int = 0
		var i: int = 0
		while i < fragment.length():
			var pos: int = chemin.to_lower().find(fragment[i], maxi(0, i - consecutif))
			if pos >= 0:
				consecutif += 1
				score += 10 + 6 * consecutif
			else:
				consecutif = 0
			i += 1
		if score > 0:
			resultats.append([score, chemin])
	resultats.sort_custom(Callable(self, "_par_score_decroissant"))
	var top: Array = []
	var i2: int = 0
	while i2 < resultats.size() and i2 < 20:
		top.append(str(resultats[i2][1]) + " (" + str(int(resultats[i2][0])) + ")")
		i2 += 1
	if top.is_empty(): return {"ok": true, "resultat": "(aucun chemin pour ce fragment)", "error": ""}
	return {"ok": true, "resultat": "\n".join(top), "error": ""}
func _par_score_decroissant(a: Array, b: Array) -> bool:
	return int(a[0]) > int(b[0])
func detail_rapport() -> String:
	return "index d ouverture rapide : " + str(index.size()) + " chemin(s)"
const ACTIONS: Array = ["quickjump_find", "aide", "reset", "version", "capacites"]
const METHODS: Dictionary = {"quickjump_find": "_t_quickjump_find", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version", "capacites": "_t_capacites"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func _t_capacites(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": capacites(), "error": ""}
func version() -> String:
	return "quickjumpkit v6-65"
func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0)))
func aide() -> String:
	return "outils : " + ", ".join(["quickjump_find", "aide", "reset"])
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
	lignes.append("QuickJump v6-65")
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
	var plan: Array = [[{"fragment": "agent", "action": "quickjump_find"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""
'@
$QuickJumpTest = @'
extends RefCounted
func test_quickjump_find() -> String:
	var k: QuickJump = QuickJump.new()
	var r: Dictionary = k.run({"fragment": "agent", "action": "quickjump_find"})
	if not bool(r.get("ok", false)): return "quickjump_find : " + str(r.get("error", ""))
	return ""
func test_capacites() -> String:
	var k: QuickJump = QuickJump.new()
	var r: Dictionary = k.run({"action": "capacites"})
	if not bool(r.get("ok", false)): return "capacites : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond"): return "err plafond"
	if not str(r.get("resultat", "")).contains("refus"): return "err refus"
	return ""
func test_version() -> String:
	var k: QuickJump = QuickJump.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: QuickJump = QuickJump.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: QuickJump = QuickJump.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	var k: QuickJump = QuickJump.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: QuickJump = QuickJump.new()
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	var k: QuickJump = QuickJump.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	var k: QuickJump = QuickJump.new()
	k.run({"fragment": "agent", "action": "quickjump_find"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_determinisme() -> String:
	var k1: QuickJump = QuickJump.new()
	var r1: Dictionary = k1.run({"fragment": "agent", "action": "quickjump_find"})
	var k2: QuickJump = QuickJump.new()
	var r2: Dictionary = k2.run({"fragment": "agent", "action": "quickjump_find"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
'@
Write-FileUtf8 "addons/mandelkrafter/ai/tools/quick_jump.gd" $QuickJump
Write-FileUtf8 "tests/quickjumpkit_test.gd" $QuickJumpTest
$AllScripts = @($QuickJump, $QuickJumpTest); $problemes = 0
foreach ($s in $AllScripts) { $s = [regex]::Replace($s, '"[^"\r\n]*"', ''); foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "err walrus" }; $o = ([regex]::Matches($s, '\{')).Count; $f = ([regex]::Matches($s, '\}')).Count; if ($o -ne $f) { $problemes++; Write-Host "err accolades" } }
if ($problemes -gt 0) { Write-Host "v6-65 : $problemes problemes"; exit 1 }
Write-Host "[QUICKJUMPKIT] v6-65 termine : verification OK - 10 tests"
