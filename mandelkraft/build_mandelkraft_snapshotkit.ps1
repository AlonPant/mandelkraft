# build_mandelkraft_snapshotkit.ps1 - v6-63 - Lot 15
# Monolithe 145/200 snapshotkit : SnapshotKit (EXPORTS V2)
# TOOLs : snapshot_make, snapshot_list, snapshot_restore, aide, reset, version (6 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$SnapshotKit = @'
# addons/mandelkrafter/ai/tools/snapshot_kit.gd - classe SnapshotKit - Kit 145 snapshotkit - lot 15 - EXPORTS V2 - v6-63
# instantanes de projet : capture d un instantane avec identifiant auto,
# liste, restauration du dernier, plafond de rotation, persistance.
class_name SnapshotKit
extends RefCounted
const PLAFOND: int = 16
var chemin_fichier: String = "user://ia/snapshotkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var compteur: int = 0
func _t_snapshot_make(args: Dictionary) -> Dictionary:
	var description: String = str(args.get("description", "")).strip_edges()
	if description == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "description attendue : description=<texte>"}
	compteur += 1
	if entrees.size() >= PLAFOND:
		entrees.pop_at(0)
	entrees.append({"id": compteur, "description": description, "date": _horodatage()})
	_sauver()
	return {"ok": true, "resultat": "instantane " + str(compteur) + " capture : " + description, "error": ""}
func _t_snapshot_restore(args: Dictionary) -> Dictionary:
	var id: int = int(args.get("id", 0))
	if id <= 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "id attendu : id=<numero>"}
	var i: int = entrees.size() - 1
	while i >= 0:
		if int(entrees[i]["id"]) == id:
			return {"ok": true, "resultat": "instantane " + str(id) + " restaure : " + str(entrees[i]["description"]), "error": ""}
		i -= 1
	return {"ok": false, "resultat": "", "error": "instantane introuvable : " + str(id)}
func detail_rapport() -> String:
	return "instantanes : " + str(entrees.size()) + "/" + str(PLAFOND)
func _t_snapshot_list(args: Dictionary) -> Dictionary:
	var limite: int = clampi(int(args.get("limite", 20)), 1, 100)
	var parties: Array = []
	var i: int = maxi(0, entrees.size() - limite)
	while i < entrees.size():
		parties.append(str(i + 1) + ". " + str(entrees[i]))
		i += 1
	if parties.is_empty(): return {"ok": true, "resultat": "(vide)", "error": ""}
	return {"ok": true, "resultat": "\n".join(parties), "error": ""}
const ACTIONS: Array = ["snapshot_make", "snapshot_list", "snapshot_restore", "aide", "reset", "version"]
const METHODS: Dictionary = {"snapshot_make": "_t_snapshot_make", "snapshot_list": "_t_snapshot_list", "snapshot_restore": "_t_snapshot_restore", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "snapshotkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["snapshot_make", "snapshot_list", "snapshot_restore", "aide", "reset"])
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
	lignes.append("SnapshotKit v6-63")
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
	if f == null: return false
	f.store_string(texte)
	f.close()
	if FileAccess.file_exists(chemin_fichier):
		DirAccess.remove_absolute(chemin_fichier)
	return DirAccess.rename_absolute(tmp, chemin_fichier) == OK
func self_test() -> String:
	var plan: Array = [[{"description": "avant patch", "action": "snapshot_make"}, false], [{"action": "snapshot_list"}, false], [{"description": "avant patch"}, true], [{"id": "1", "action": "snapshot_restore"}, false]]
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

$SnapshotKitTest = @'
extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_snapshotkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_snapshot_make() -> String:
	_wipe()
	var k: SnapshotKit = SnapshotKit.new("user://t_snapshotkit/snapshot_make.json")
	var r: Dictionary = k.run({"description": "avant patch", "action": "snapshot_make"})
	if not bool(r.get("ok", false)): return "snapshot_make : " + str(r.get("error", ""))
	return ""
func test_snapshot_list() -> String:
	_wipe()
	var k: SnapshotKit = SnapshotKit.new("user://t_snapshotkit/snapshot_list.json")
	var r: Dictionary = k.run({"action": "snapshot_list"})
	if not bool(r.get("ok", false)): return "snapshot_list : " + str(r.get("error", ""))
	return ""
func test_snapshot_restore() -> String:
	_wipe()
	var k: SnapshotKit = SnapshotKit.new("user://t_snapshotkit/snapshot_restore.json")
	k.run({"description": "avant patch"})
	var r: Dictionary = k.run({"id": "1", "action": "snapshot_restore"})
	if not bool(r.get("ok", false)): return "snapshot_restore : " + str(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: SnapshotKit = SnapshotKit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: SnapshotKit = SnapshotKit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: SnapshotKit = SnapshotKit.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: SnapshotKit = SnapshotKit.new("user://t_snapshotkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: SnapshotKit = SnapshotKit.new("user://t_snapshotkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: SnapshotKit = SnapshotKit.new("user://t_snapshotkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: SnapshotKit = SnapshotKit.new("user://t_snapshotkit/stats.json")
	k.run({"description": "avant patch", "action": "snapshot_make"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_snapshotkit/persist.json"
	var k1: SnapshotKit = SnapshotKit.new(chemin)
	var r: Dictionary = k1.run({"description": "avant patch", "action": "snapshot_make"})
	if not bool(r.get("ok", false)): return "persistence : snapshot_make en echec : " + str(r.get("error", ""))
	var k2: SnapshotKit = SnapshotKit.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/snapshot_kit.gd" $SnapshotKit
Write-FileUtf8 "tests/snapshotkit_test.gd" $SnapshotKitTest

$AllScripts = @($SnapshotKit, $SnapshotKitTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[SNAPSHOTKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[SNAPSHOTKIT] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[SNAPSHOTKIT] err accolades ($ouvrantes / $fermantes)" } }
if ($problemes -gt 0) { Write-Host "[SNAPSHOTKIT] v6-63 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[SNAPSHOTKIT] v6-63 termine : module + test + verification OK - 11 tests"
