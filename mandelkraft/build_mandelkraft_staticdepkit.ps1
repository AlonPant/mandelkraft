# Monolithe 183/200 staticdepkit (QUALITE ET SECURITE)
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; mkdir -Force $TargetDir | Out-Null
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$StaticDep = @'
class_name StaticDep
extends RefCounted
const PLAFOND: int = 256
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_staticdep_check(args: Dictionary) -> Dictionary:
	var txt: String = str(args.get("deps", "")).strip_edges()
	if txt == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "deps attendues : deps=a.gd:b.gd,c.gd b.gd:d.gd"}
	var graphe: Dictionary = {}
	var orphelines: Array = []
	for paire: String in txt.split(" "):
		if paire.strip_edges() == "":
			continue
		var morceaux: PackedStringArray = paire.strip_edges().split(":")
		if morceaux.size() != 2 or morceaux[0] == "":
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "paire mal formee : " + paire}
		graphe[morceaux[0]] = []
		for d: String in morceaux[1].split(","):
			var dep: String = d.strip_edges()
			if dep != "":
				(graphe[morceaux[0]] as Array).append(dep)
	for fichier: String in graphe.keys():
		for dep: String in graphe[fichier]:
			if not graphe.has(dep):
				orphelines.append(fichier + " -> " + dep)
	var cycles: Array = []
	for depart: String in graphe.keys():
		var visites: Dictionary = {}
		var courant: String = depart
		var profondeur: int = 0
		while profondeur < 16 and (graphe.get(courant, []) as Array).size() > 0:
			if visites.has(courant):
				break
			visites[courant] = true
			courant = str((graphe[courant] as Array)[0])
			if courant == depart:
				cycles.append(depart)
				break
			profondeur += 1
	var lignes_r: Array = []
	lignes_r.append("fichiers : " + str(graphe.size()))
	if not orphelines.is_empty():
		lignes_r.append("orphelines : " + ", ".join(orphelines))
	if not cycles.is_empty():
		lignes_r.append("CYCLES : " + ", ".join(cycles))
	if orphelines.is_empty() and cycles.is_empty():
		lignes_r.append("graphe sain")
	return {"ok": true, "resultat": " ; ".join(lignes_r), "error": ""}
func detail_rapport() -> String:
	return "dependances statiques : cycles et orphelines"
const ACTIONS: Array = ["staticdep_check", "aide", "reset", "version", "capacites"]
const METHODS: Dictionary = {"staticdep_check": "_t_staticdep_check", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version", "capacites": "_t_capacites"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func _t_capacites(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": capacites(), "error": ""}
func version() -> String:
	return "staticdepkit v6-65"
func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0)))
func aide() -> String:
	return "outils : " + ", ".join(["staticdep_check", "aide", "reset"])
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
	lignes.append("StaticDep v6-65")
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
	var plan: Array = [[{"deps": "a.gd:b.gd,c.gd b.gd:d.gd", "action": "staticdep_check"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""
'@
$StaticDepTest = @'
extends RefCounted
func test_staticdep_check() -> String:
	var k: StaticDep = StaticDep.new()
	var r: Dictionary = k.run({"deps": "a.gd:b.gd,c.gd b.gd:d.gd", "action": "staticdep_check"})
	if not bool(r.get("ok", false)): return "staticdep_check : " + str(r.get("error", ""))
	return ""
func test_capacites() -> String:
	var k: StaticDep = StaticDep.new()
	var r: Dictionary = k.run({"action": "capacites"})
	if not bool(r.get("ok", false)): return "capacites : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond"): return "err plafond"
	if not str(r.get("resultat", "")).contains("refus"): return "err refus"
	return ""
func test_version() -> String:
	var k: StaticDep = StaticDep.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: StaticDep = StaticDep.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: StaticDep = StaticDep.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	var k: StaticDep = StaticDep.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: StaticDep = StaticDep.new()
	var t: String = k.rapport()
	if t.strip_edges() == "": return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	var k: StaticDep = StaticDep.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	var k: StaticDep = StaticDep.new()
	k.run({"deps": "a.gd:b.gd,c.gd b.gd:d.gd", "action": "staticdep_check"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_determinisme() -> String:
	var k1: StaticDep = StaticDep.new()
	var r1: Dictionary = k1.run({"deps": "a.gd:b.gd,c.gd b.gd:d.gd", "action": "staticdep_check"})
	var k2: StaticDep = StaticDep.new()
	var r2: Dictionary = k2.run({"deps": "a.gd:b.gd,c.gd b.gd:d.gd", "action": "staticdep_check"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
'@
Write-FileUtf8 "addons/mandelkrafter/ai/tools/static_dep.gd" $StaticDep
Write-FileUtf8 "tests/staticdepkit_test.gd" $StaticDepTest
$AllScripts = @($StaticDep, $StaticDepTest); $problemes = 0
foreach ($s in $AllScripts) { $s = [regex]::Replace($s, '"[^"\r\n]*"', ''); foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "err walrus" }; $o = ([regex]::Matches($s, '\{')).Count; $f = ([regex]::Matches($s, '\}')).Count; if ($o -ne $f) { $problemes++; Write-Host "err accolades" } }
if ($problemes -gt 0) { Write-Host "v6-65 : $problemes problemes"; exit 1 }
Write-Host "[STATICDEPKIT] v6-65 termine : verification OK - 10 tests"
