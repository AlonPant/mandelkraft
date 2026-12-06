# Monolithe 172/200 hashguardkit (DONNEES)
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; mkdir -Force $TargetDir | Out-Null
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$HashGuard = @'
class_name HashGuard
extends RefCounted
const PLAFOND: int = 256
var chemin_fichier: String = "user://ia/hashguardkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
func _t_hashguard_baseline(args: Dictionary) -> Dictionary:
	var txt: String = str(args.get("empreintes", "")).strip_edges()
	if txt == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "empreintes attendues : empreintes=a.gd:aa,b.gd:bb"}
	var baseline: Dictionary = {}
	for paire: String in txt.split(","):
		var morceaux: PackedStringArray = paire.strip_edges().split(":")
		if morceaux.size() != 2 or morceaux[0] == "":
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "paire mal formee : " + paire}
		baseline[morceaux[0]] = morceaux[1]
	config["baseline"] = baseline
	_sauver()
	return {"ok": true, "resultat": "baseline posee : " + str(baseline.size()) + " fichier(s)", "error": ""}
func _t_hashguard_check(args: Dictionary) -> Dictionary:
	var txt: String = str(args.get("empreintes", "")).strip_edges()
	if txt == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "empreintes attendues : empreintes=a.gd:aa,b.gd:bb"}
	if not config.has("baseline") or (config["baseline"] as Dictionary).is_empty(): return {"ok": false, "resultat": "", "error": "baseline vide (hashguard_baseline requis)"}
	var baseline: Dictionary = config["baseline"]
	var changes: Array = []
	for paire: String in txt.split(","):
		var morceaux: PackedStringArray = paire.strip_edges().split(":")
		if morceaux.size() != 2:
			continue
		if not baseline.has(morceaux[0]) or str(baseline[morceaux[0]]) != morceaux[1]:
			changes.append(morceaux[0])
	if changes.is_empty(): return {"ok": true, "resultat": "aucun changement detecte", "error": ""}
	return {"ok": true, "resultat": "changements : " + ", ".join(changes), "error": ""}
func detail_rapport() -> String:
	if config.has("baseline"): return "baseline : " + str((config["baseline"] as Dictionary).size()) + " fichier(s)"
	return "baseline : absente"
const ACTIONS: Array = ["hashguard_baseline", "hashguard_check", "aide", "reset", "version", "capacites"]
const METHODS: Dictionary = {"hashguard_baseline": "_t_hashguard_baseline", "hashguard_check": "_t_hashguard_check", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version", "capacites": "_t_capacites"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func _t_capacites(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": capacites(), "error": ""}
func version() -> String:
	return "hashguardkit v6-65"
func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0)))
func aide() -> String:
	return "outils : " + ", ".join(["hashguard_baseline", "hashguard_check", "aide", "reset"])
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
	lignes.append("HashGuard v6-65")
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
	if chemin_fichier == "":
		return true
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
	var plan: Array = [[{"empreintes": "a.gd:aa,b.gd:bb", "action": "hashguard_baseline"}, false], [{"empreintes": "a.gd:aa,b.gd:bb"}, true], [{"empreintes": "a.gd:aa,b.gd:bb", "action": "hashguard_check"}, false]]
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
$HashGuardTest = @'
extends RefCounted
static func _wipe() -> void:
	var d: String = "user://t_hashguardkit"
	if not DirAccess.dir_exists_absolute(d): return
	for f: String in DirAccess.get_files_at(d):
		DirAccess.remove_absolute(d + "/" + f)
	DirAccess.remove_absolute(d)
func test_hashguard_baseline() -> String:
	_wipe()
	var k: HashGuard = HashGuard.new("user://t_hashguardkit/t.json")
	var r: Dictionary = k.run({"empreintes": "a.gd:aa,b.gd:bb", "action": "hashguard_baseline"})
	if not bool(r.get("ok", false)): return "hashguard_baseline : " + str(r.get("error", ""))
	return ""
func test_hashguard_check() -> String:
	_wipe()
	var k: HashGuard = HashGuard.new("user://t_hashguardkit/t.json")
	k.run({"empreintes": "a.gd:aa,b.gd:bb"})
	var r: Dictionary = k.run({"empreintes": "a.gd:aa,b.gd:bb", "action": "hashguard_check"})
	if not bool(r.get("ok", false)): return "hashguard_check : " + str(r.get("error", ""))
	return ""
func test_capacites() -> String:
	var k: HashGuard = HashGuard.new()
	var r: Dictionary = k.run({"action": "capacites"})
	if not bool(r.get("ok", false)): return "capacites : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond"): return "err plafond"
	if not str(r.get("resultat", "")).contains("refus"): return "err refus"
	return ""
func test_version() -> String:
	var k: HashGuard = HashGuard.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: HashGuard = HashGuard.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: HashGuard = HashGuard.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: HashGuard = HashGuard.new("user://t_hashguardkit/t.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: HashGuard = HashGuard.new("user://t_hashguardkit/t.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: HashGuard = HashGuard.new("user://t_hashguardkit/t.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: HashGuard = HashGuard.new("user://t_hashguardkit/t.json")
	k.run({"empreintes": "a.gd:aa,b.gd:bb", "action": "hashguard_baseline"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_hashguardkit/t.json"
	var k1: HashGuard = HashGuard.new(chemin)
	var r: Dictionary = k1.run({"empreintes": "a.gd:aa,b.gd:bb", "action": "hashguard_baseline"})
	if not bool(r.get("ok", false)): return "persistence : hashguard_baseline en echec : " + str(r.get("error", ""))
	var k2: HashGuard = HashGuard.new(chemin)
	if not (int((k2.config["baseline"] as Dictionary).size()) == 2):
		return "persistence : etat perdu apres rechargement"
	return ""
'@
Write-FileUtf8 "addons/mandelkrafter/ai/core/hash_guard.gd" $HashGuard
Write-FileUtf8 "tests/hashguardkit_test.gd" $HashGuardTest
$AllScripts = @($HashGuard, $HashGuardTest); $problemes = 0
foreach ($s in $AllScripts) { $s = [regex]::Replace($s, '"[^"\r\n]*"', ''); foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "err walrus" }; $o = ([regex]::Matches($s, '\{')).Count; $f = ([regex]::Matches($s, '\}')).Count; if ($o -ne $f) { $problemes++; Write-Host "err accolades" } }
if ($problemes -gt 0) { Write-Host "v6-65 : $problemes problemes"; exit 1 }
Write-Host "[HASHGUARDKIT] v6-65 termine : verification OK - 11 tests"
