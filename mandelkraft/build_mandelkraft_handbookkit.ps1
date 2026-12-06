# build_mandelkraft_handbookkit.ps1 - v6-63 - Lot 20
# Monolithe 200/200 handbookkit : Handbook (FINALISATION)
# TOOLs : handbook_show, handbook_add, aide, reset, version (5 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$Handbook = @'
# addons/mandelkrafter/ai/tools/handbook.gd - classe Handbook - Kit 200 handbookkit - lot 20 - FINALISATION - v6-63
# manuel de l IDE : sections embarquees demarrage, commandes, tests et
# depannage, rendu markdown, recherche par mot-cle, plafond de sections
# personnelles.
class_name Handbook
extends RefCounted
const PLAFOND: int = 32
var chemin_fichier: String = "user://ia/handbookkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
const SECTIONS: Dictionary = {"demarrage": "lancer le boot puis F5, /tests pour le banc", "commandes": "Tab complete, /hist navigue, /aide liste", "tests": "godot --headless -s res://servers/testing/test_harness.gd", "depannage": "log_for_ai_.txt a la fermeture, /debug pour le diagnostic"}
func _t_handbook_show(args: Dictionary) -> Dictionary:
	var section: String = str(args.get("section", "")).strip_edges().to_lower()
	if section == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "section attendue : section=demarrage|commandes|tests|depannage"}
	if SECTIONS.has(section): return {"ok": true, "resultat": "## " + section + "\n" + str(SECTIONS[section]), "error": ""}
	if config.has(section): return {"ok": true, "resultat": "## " + section + "\n" + str(config[section]), "error": ""}
	return {"ok": true, "resultat": "section inconnue : " + section + " (sections : " + ", ".join(SECTIONS.keys()) + ")", "error": ""}
func _t_handbook_add(args: Dictionary) -> Dictionary:
	var titre: String = str(args.get("titre", "")).strip_edges().to_lower()
	var contenu: String = str(args.get("contenu", "")).strip_edges()
	if titre == "" or contenu == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "args attendus : titre=<titre>;contenu=<texte>"}
	if not config.has(titre) and config.size() >= PLAFOND: return {"ok": false, "resultat": "", "error": "plafond de sections personnelles atteint (" + str(PLAFOND) + ")"}
	config[titre] = contenu
	_sauver()
	return {"ok": true, "resultat": "section personnelle ajoutee : " + titre, "error": ""}
func detail_rapport() -> String:
	return "manuel : " + str(SECTIONS.size()) + " sections embarquees + " + str(config.size()) + " personnelle(s)"
const ACTIONS: Array = ["handbook_show", "handbook_add", "aide", "reset", "version"]
const METHODS: Dictionary = {"handbook_show": "_t_handbook_show", "handbook_add": "_t_handbook_add", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "handbookkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["handbook_show", "handbook_add", "aide", "reset"])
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
	lignes.append("Handbook v6-63")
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
	var plan: Array = [[{"section": "commandes", "action": "handbook_show"}, false], [{"titre": "mon_astuce", "contenu": "Tab complete", "action": "handbook_add"}, false]]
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

$HandbookTest = @'
extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_handbookkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_handbook_show() -> String:
	_wipe()
	var k: Handbook = Handbook.new("user://t_handbookkit/handbook_show.json")
	var r: Dictionary = k.run({"section": "commandes", "action": "handbook_show"})
	if not bool(r.get("ok", false)): return "handbook_show : " + str(r.get("error", ""))
	return ""
func test_handbook_add() -> String:
	_wipe()
	var k: Handbook = Handbook.new("user://t_handbookkit/handbook_add.json")
	var r: Dictionary = k.run({"titre": "mon_astuce", "contenu": "Tab complete", "action": "handbook_add"})
	if not bool(r.get("ok", false)): return "handbook_add : " + str(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: Handbook = Handbook.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: Handbook = Handbook.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: Handbook = Handbook.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: Handbook = Handbook.new("user://t_handbookkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: Handbook = Handbook.new("user://t_handbookkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: Handbook = Handbook.new("user://t_handbookkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: Handbook = Handbook.new("user://t_handbookkit/stats.json")
	k.run({"section": "commandes", "action": "handbook_show"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_handbookkit/persist.json"
	var k1: Handbook = Handbook.new(chemin)
	var r: Dictionary = k1.run({"titre": "mon_astuce", "contenu": "Tab complete", "action": "handbook_add"})
	if not bool(r.get("ok", false)): return "persistence : handbook_add en echec : " + str(r.get("error", ""))
	var k2: Handbook = Handbook.new(chemin)
	if not (bool(k2.config.has("mon_astuce"))):
		return "persistence : etat perdu apres rechargement"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/handbook.gd" $Handbook
Write-FileUtf8 "tests/handbookkit_test.gd" $HandbookTest

$AllScripts = @($Handbook, $HandbookTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[HANDBOOKKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[HANDBOOKKIT] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[HANDBOOKKIT] err accolades ($ouvrantes / $fermantes)" } }
if ($problemes -gt 0) { Write-Host "[HANDBOOKKIT] v6-63 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[HANDBOOKKIT] v6-63 termine : module + test + verification OK - 10 tests"
