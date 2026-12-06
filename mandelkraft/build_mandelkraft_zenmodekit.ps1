# Monolithe 166/200 zenmodekit (INTERFACE)
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; mkdir -Force $TargetDir | Out-Null
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)
function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }
$ZenMode = @'
class_name ZenMode
extends RefCounted
const PLAFOND: int = 32
var chemin_fichier: String = "user://ia/zenmodekit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_zen_toggle(args: Dictionary) -> Dictionary:
	var panneau: String = str(args.get("panneau", "")).strip_edges()
	if panneau == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "panneau attendu : panneau=<nom>"}
	if bool(config.get(panneau, false)):
		config[panneau] = false
		_sauver()
		return {"ok": true, "resultat": "panneau restaure : " + panneau, "error": ""}
	config[panneau] = true
	_sauver()
	return {"ok": true, "resultat": "panneau masque : " + panneau, "error": ""}
func _t_zen_restore(args: Dictionary) -> Dictionary:
	var n: int = 0
	for cle: String in config.keys():
		if bool(config[cle]):
			config[cle] = false
			n += 1
	_sauver()
	return {"ok": true, "resultat": str(n) + " panneau(x) restaure(s)", "error": ""}
func detail_rapport() -> String:
	var masques: Array = []
	for cle: String in config.keys():
		if bool(config[cle]):
			masques.append(cle)
	return "panneaux masques : " + str(masques.size()) + (" (" + ", ".join(masques) + ")" if not masques.is_empty() else "")
const ACTIONS: Array = ["zen_toggle", "zen_restore", "aide", "reset", "version", "capacites"]
const METHODS: Dictionary = {"zen_toggle": "_t_zen_toggle", "zen_restore": "_t_zen_restore", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version", "capacites": "_t_capacites"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func _t_capacites(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": capacites(), "error": ""}
func version() -> String:
	return "zenmodekit v6-65"
func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0)))
func aide() -> String:
	return "outils : " + ", ".join(["zen_toggle", "zen_restore", "aide", "reset"])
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
	lignes.append("ZenMode v6-65")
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
	var plan: Array = [[{"panneau": "console", "action": "zen_toggle"}, false], [{"action": "zen_restore"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""
'@
$ZenModeTest = @'
extends RefCounted
static func _wipe() -> void:
	var d: String = "user://t_zenmodekit"
	if not DirAccess.dir_exists_absolute(d): return
	for f: String in DirAccess.get_files_at(d):
		DirAccess.remove_absolute(d + "/" + f)
	DirAccess.remove_absolute(d)
func test_zen_toggle() -> String:
	_wipe()
	var k: ZenMode = ZenMode.new("user://t_zenmodekit/t.json")
	var r: Dictionary = k.run({"panneau": "console", "action": "zen_toggle"})
	if not bool(r.get("ok", false)): return "zen_toggle : " + str(r.get("error", ""))
	return ""
func test_zen_restore() -> String:
	_wipe()
	var k: ZenMode = ZenMode.new("user://t_zenmodekit/t.json")
	var r: Dictionary = k.run({"action": "zen_restore"})
	if not bool(r.get("ok", false)): return "zen_restore : " + str(r.get("error", ""))
	return ""
func test_capacites() -> String:
	var k: ZenMode = ZenMode.new()
	var r: Dictionary = k.run({"action": "capacites"})
	if not bool(r.get("ok", false)): return "capacites : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond"): return "err plafond"
	if not str(r.get("resultat", "")).contains("refus"): return "err refus"
	return ""
func test_version() -> String:
	var k: ZenMode = ZenMode.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: ZenMode = ZenMode.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: ZenMode = ZenMode.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: ZenMode = ZenMode.new("user://t_zenmodekit/t.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: ZenMode = ZenMode.new("user://t_zenmodekit/t.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: ZenMode = ZenMode.new("user://t_zenmodekit/t.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: ZenMode = ZenMode.new("user://t_zenmodekit/t.json")
	k.run({"panneau": "console", "action": "zen_toggle"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_zenmodekit/t.json"
	var k1: ZenMode = ZenMode.new(chemin)
	var r: Dictionary = k1.run({"panneau": "console", "action": "zen_toggle"})
	if not bool(r.get("ok", false)): return "persistence : zen_toggle en echec : " + str(r.get("error", ""))
	var k2: ZenMode = ZenMode.new(chemin)
	if not (bool(k2.config["console"]) == true):
		return "persistence : etat perdu apres rechargement"
	return ""
'@
Write-FileUtf8 "addons/mandelkrafter/ai/ui/zen_mode.gd" $ZenMode
Write-FileUtf8 "tests/zenmodekit_test.gd" $ZenModeTest
$AllScripts = @($ZenMode, $ZenModeTest); $problemes = 0
foreach ($s in $AllScripts) { $s = [regex]::Replace($s, '"[^"\r\n]*"', ''); foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "err walrus" }; $o = ([regex]::Matches($s, '\{')).Count; $f = ([regex]::Matches($s, '\}')).Count; if ($o -ne $f) { $problemes++; Write-Host "err accolades" } }
if ($problemes -gt 0) { Write-Host "v6-65 : $problemes problemes"; exit 1 }
Write-Host "[ZENMODEKIT] v6-65 termine : verification OK - 11 tests"
