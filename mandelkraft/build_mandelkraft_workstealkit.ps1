# Monolithe 133/200 workstealkit (IA V2 - MULTI-AGENTS)
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; mkdir -Force $TargetDir | Out-Null
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$WorkSteal = @'
class_name WorkSteal
extends RefCounted
const PLAFOND: int = 32
var chemin_fichier: String = "user://ia/workstealkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var files: Dictionary = {}
func declarer_file(worker: String, longueur: int) -> void:
	files[worker] = longueur
func equilibrer() -> Dictionary:
	var seuil: int = int(config.get("seuil", 3))
	var vides: Array = []
	var charges: Array = []
	for cle: String in files.keys():
		if int(files[cle]) == 0:
			vides.append(cle)
		elif int(files[cle]) > seuil:
			charges.append([int(files[cle]), cle])
	charges.sort_custom(Callable(self, "_par_longueur_decroissante"))
	var vols: int = 0
	var i: int = 0
	while i < charges.size() and vols < vides.size():
		var donneur: String = str(charges[i][1])
		var preneur: String = vides[vols]
		files[donneur] = int(files[donneur]) - 1
		files[preneur] = int(files.get(preneur, 0)) + 1
		vols += 1
		i += 1
	return {"vols": vols}
func _par_longueur_decroissante(a: Array, b: Array) -> bool:
	return int(a[0]) > int(b[0])
func _t_worksteal_set(args: Dictionary) -> Dictionary:
	var seuil: int = clampi(int(args.get("seuil", 3)), 1, 64)
	config["seuil"] = seuil
	_sauver()
	var r: Dictionary = equilibrer()
	return {"ok": true, "resultat": "seuil " + str(seuil) + " - vols declenches : " + str(int(r["vols"])), "error": ""}
func detail_rapport() -> String:
	return "workers : " + str(files.size()) + " - seuil de vol : " + str(int(config.get("seuil", 3)))
func _t_worksteal_stats(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": rapport(), "error": ""}
const ACTIONS: Array = ["worksteal_stats", "worksteal_set", "aide", "reset", "version", "capacites"]
const METHODS: Dictionary = {"worksteal_stats": "_t_worksteal_stats", "worksteal_set": "_t_worksteal_set", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version", "capacites": "_t_capacites"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func _t_capacites(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": capacites(), "error": ""}
func version() -> String:
	return "workstealkit v6-65"
func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0)))
func aide() -> String:
	return "outils : " + ", ".join(["worksteal_stats", "worksteal_set", "aide", "reset"])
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
	lignes.append("WorkSteal v6-65")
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
	var plan: Array = [[{"action": "worksteal_stats"}, false], [{"seuil": "3", "action": "worksteal_set"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""

'@
$WorkStealTest = @'
extends RefCounted
static func _wipe() -> void:
	var d: String = "user://t_workstealkit"
	if not DirAccess.dir_exists_absolute(d): return
	for f: String in DirAccess.get_files_at(d):
		DirAccess.remove_absolute(d + "/" + f)
	DirAccess.remove_absolute(d)
func test_worksteal_stats() -> String:
	_wipe()
	var k: WorkSteal = WorkSteal.new("user://t_workstealkit/t.json")
	var r: Dictionary = k.run({"action": "worksteal_stats"})
	if not bool(r.get("ok", false)): return "worksteal_stats : " + str(r.get("error", ""))
	return ""
func test_worksteal_set() -> String:
	_wipe()
	var k: WorkSteal = WorkSteal.new("user://t_workstealkit/t.json")
	var r: Dictionary = k.run({"seuil": "3", "action": "worksteal_set"})
	if not bool(r.get("ok", false)): return "worksteal_set : " + str(r.get("error", ""))
	return ""
func test_capacites() -> String:
	var k: WorkSteal = WorkSteal.new()
	var r: Dictionary = k.run({"action": "capacites"})
	if not bool(r.get("ok", false)): return "capacites : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond"): return "err plafond"
	if not str(r.get("resultat", "")).contains("refus"): return "err refus"
	return ""
func test_version() -> String:
	var k: WorkSteal = WorkSteal.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: WorkSteal = WorkSteal.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: WorkSteal = WorkSteal.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: WorkSteal = WorkSteal.new("user://t_workstealkit/t.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: WorkSteal = WorkSteal.new("user://t_workstealkit/t.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: WorkSteal = WorkSteal.new("user://t_workstealkit/t.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: WorkSteal = WorkSteal.new("user://t_workstealkit/t.json")
	k.run({"action": "worksteal_stats"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_workstealkit/t.json"
	var k1: WorkSteal = WorkSteal.new(chemin)
	var r: Dictionary = k1.run({"seuil": "3", "action": "worksteal_set"})
	if not bool(r.get("ok", false)): return "persistence : worksteal_set en echec : " + str(r.get("error", ""))
	var k2: WorkSteal = WorkSteal.new(chemin)
	if not (int(k2.config["seuil"]) == 3):
		return "persistence : etat perdu apres rechargement"
	return ""
'@
Write-FileUtf8 "addons/mandelkrafter/ai/core/work_steal.gd" $WorkSteal
Write-FileUtf8 "tests/workstealkit_test.gd" $WorkStealTest
$AllScripts = @($WorkSteal, $WorkStealTest); $problemes = 0
foreach ($s in $AllScripts) { $s = [regex]::Replace($s, '"[^"\r\n]*"', ''); foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "err walrus" }; $o = ([regex]::Matches($s, '\{')).Count; $f = ([regex]::Matches($s, '\}')).Count; if ($o -ne $f) { $problemes++; Write-Host "err accolades" } }
if ($problemes -gt 0) { Write-Host "v6-65 : $problemes problemes"; exit 1 }
Write-Host "[WORKSTEALKIT] v6-65 termine : verification OK - 11 tests"
