# build_mandelkraft_selfrepairkit.ps1 - v6-63 - Lot 12
# Monolithe 118/200 selfrepairkit : SelfRepair (AUTONOMIE V2 - REPARATION)
# TOOLs : selfrepair_scan, selfrepair_fix, aide, reset, version (5 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$SelfRepair = @'
# addons/mandelkrafter/ai/core/self_repair.gd - classe SelfRepair - Kit 118 selfrepairkit - lot 12 - AUTONOMIE V2 - REPARATION - v6-63
# auto-reparation : baseline d empreintes de fichiers, detection des
# corruptions, plan de regeneration fichier vers monolithe, journal
# plafonne, jamais de suppression.
class_name SelfRepair
extends RefCounted
const PLAFOND: int = 64
var chemin_fichier: String = "user://ia/selfrepairkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var baseline: Dictionary = {}
var correspondances: Dictionary = {"project.godot": "base", "main.gd": "ui"}
func declarer_empreinte(fichier: String, empreinte: String) -> void:
	baseline[fichier] = empreinte
func _t_selfrepair_scan(args: Dictionary) -> Dictionary:
	var liste: String = str(args.get("empreintes", "")).strip_edges()
	if liste == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "empreintes attendues : fichier:hash,fichier2:hash2"}
	var corrompus: Array = []
	for paire: String in liste.split(","):
		var morceaux: PackedStringArray = paire.strip_edges().split(":")
		if morceaux.size() != 2:
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "paire mal formee : " + paire}
		var fichier: String = morceaux[0]
		if baseline.has(fichier) and str(baseline[fichier]) != morceaux[1]:
			corrompus.append(fichier)
		baseline[fichier] = morceaux[1]
	_sauver()
	if corrompus.is_empty(): return {"ok": true, "resultat": "aucune corruption detectee", "error": ""}
	return {"ok": true, "resultat": "corruption detectee : " + ", ".join(corrompus), "error": ""}
func _t_selfrepair_fix(args: Dictionary) -> Dictionary:
	var fichier: String = str(args.get("fichier", "")).strip_edges()
	var monolithe: String = str(args.get("monolithe", "")).strip_edges()
	if fichier == "" or monolithe == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "args attendus : fichier=<chemin>;monolithe=<nom>"}
	correspondances[fichier] = monolithe
	if entrees.size() >= PLAFOND:
		entrees.pop_at(0)
	entrees.append({"date": _horodatage(), "fichier": fichier, "monolithe": monolithe})
	_sauver()
	return {"ok": true, "resultat": "regeneration planifiee : " + fichier + " depuis " + monolithe, "error": ""}
func detail_rapport() -> String:
	return "baseline : " + str(baseline.size()) + " fichier(s) - correspondances : " + str(correspondances.size())
const ACTIONS: Array = ["selfrepair_scan", "selfrepair_fix", "aide", "reset", "version"]
const METHODS: Dictionary = {"selfrepair_scan": "_t_selfrepair_scan", "selfrepair_fix": "_t_selfrepair_fix", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "selfrepairkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["selfrepair_scan", "selfrepair_fix", "aide", "reset"])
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
	lignes.append("SelfRepair v6-63")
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
func _empreinte(txt: String) -> int:
	var total: int = 0
	var i: int = 0
	while i < txt.length():
		total = int((total * 31 + txt.unicode_at(i)) % 2147483647)
		i += 1
	return total
func self_test() -> String:
	var plan: Array = [[{"empreintes": "a.gd:aaa,b.gd:bbb", "action": "selfrepair_scan"}, false], [{"fichier": "a.gd", "monolithe": "base", "action": "selfrepair_fix"}, false]]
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

$SelfRepairTest = @'
extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_selfrepairkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_selfrepair_scan() -> String:
	_wipe()
	var k: SelfRepair = SelfRepair.new("user://t_selfrepairkit/selfrepair_scan.json")
	var r: Dictionary = k.run({"empreintes": "a.gd:aaa,b.gd:bbb", "action": "selfrepair_scan"})
	if not bool(r.get("ok", false)): return "selfrepair_scan : " + str(r.get("error", ""))
	return ""
func test_selfrepair_fix() -> String:
	_wipe()
	var k: SelfRepair = SelfRepair.new("user://t_selfrepairkit/selfrepair_fix.json")
	var r: Dictionary = k.run({"fichier": "a.gd", "monolithe": "base", "action": "selfrepair_fix"})
	if not bool(r.get("ok", false)): return "selfrepair_fix : " + str(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: SelfRepair = SelfRepair.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: SelfRepair = SelfRepair.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: SelfRepair = SelfRepair.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: SelfRepair = SelfRepair.new("user://t_selfrepairkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: SelfRepair = SelfRepair.new("user://t_selfrepairkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: SelfRepair = SelfRepair.new("user://t_selfrepairkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: SelfRepair = SelfRepair.new("user://t_selfrepairkit/stats.json")
	k.run({"empreintes": "a.gd:aaa,b.gd:bbb", "action": "selfrepair_scan"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_selfrepairkit/persist.json"
	var k1: SelfRepair = SelfRepair.new(chemin)
	var r: Dictionary = k1.run({"fichier": "a.gd", "monolithe": "base", "action": "selfrepair_fix"})
	if not bool(r.get("ok", false)): return "persistence : selfrepair_fix en echec : " + str(r.get("error", ""))
	var k2: SelfRepair = SelfRepair.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/self_repair.gd" $SelfRepair
Write-FileUtf8 "tests/selfrepairkit_test.gd" $SelfRepairTest

$AllScripts = @($SelfRepair, $SelfRepairTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[SELFREPAIRKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[SELFREPAIRKIT] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[SELFREPAIRKIT] err accolades ($ouvrantes / $fermantes)" } }
if ($problemes -gt 0) { Write-Host "[SELFREPAIRKIT] v6-63 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[SELFREPAIRKIT] v6-63 termine : module + test + verification OK - 10 tests"
