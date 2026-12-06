# build_mandelkraft_uitipskit.ps1 - v6-63 - Lot 17
# Monolithe 168/200 uitipskit : UiTips (INTERFACE)
# TOOLs : uitips_next, uitips_set, aide, reset, version (5 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$UiTips = @'
# addons/mandelkrafter/ai/ui/ui_tips.gd - classe UiTips - Kit 168 uitipskit - lot 17 - INTERFACE - v6-63
# astuces d interface : base embarquee d astuces, delai d affichage
# reglable, astuce suivante cyclique, persistance du delai.
class_name UiTips
extends RefCounted
const PLAFOND: int = 64
var chemin_fichier: String = "user://ia/uitipskit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
const BASE: Array = ["Tab complete les commandes", "/perf regle le mode de ressources", "/store lit l etat global", "/hist navigue dans l historique", "/tests lance le banc"]
var indice: int = 0
func _t_uitips_next(args: Dictionary) -> Dictionary:
	if BASE.is_empty(): return {"ok": true, "resultat": "(aucune astuce)", "error": ""}
	var astuce: String = str(BASE[indice % BASE.size()])
	indice += 1
	return {"ok": true, "resultat": "astuce : " + astuce + " (delai " + str(int(config.get("delai_s", 10))) + " s)", "error": ""}
func _t_uitips_set(args: Dictionary) -> Dictionary:
	var delai: int = clampi(int(args.get("delai_s", 10)), 1, 120)
	config["delai_s"] = delai
	_sauver()
	return {"ok": true, "resultat": "delai d affichage : " + str(delai) + " s", "error": ""}
func detail_rapport() -> String:
	return "astuces embarquees : " + str(BASE.size()) + ", delai " + str(int(config.get("delai_s", 10))) + " s"
const ACTIONS: Array = ["uitips_next", "uitips_set", "aide", "reset", "version"]
const METHODS: Dictionary = {"uitips_next": "_t_uitips_next", "uitips_set": "_t_uitips_set", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "uitipskit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["uitips_next", "uitips_set", "aide", "reset"])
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
	lignes.append("UiTips v6-63")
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
	var plan: Array = [[{"action": "uitips_next"}, false], [{"delai_s": "8", "action": "uitips_set"}, false]]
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

$UiTipsTest = @'
extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_uitipskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_uitips_next() -> String:
	_wipe()
	var k: UiTips = UiTips.new("user://t_uitipskit/uitips_next.json")
	var r: Dictionary = k.run({"action": "uitips_next"})
	if not bool(r.get("ok", false)): return "uitips_next : " + str(r.get("error", ""))
	return ""
func test_uitips_set() -> String:
	_wipe()
	var k: UiTips = UiTips.new("user://t_uitipskit/uitips_set.json")
	var r: Dictionary = k.run({"delai_s": "8", "action": "uitips_set"})
	if not bool(r.get("ok", false)): return "uitips_set : " + str(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: UiTips = UiTips.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: UiTips = UiTips.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: UiTips = UiTips.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: UiTips = UiTips.new("user://t_uitipskit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: UiTips = UiTips.new("user://t_uitipskit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: UiTips = UiTips.new("user://t_uitipskit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: UiTips = UiTips.new("user://t_uitipskit/stats.json")
	k.run({"action": "uitips_next"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_uitipskit/persist.json"
	var k1: UiTips = UiTips.new(chemin)
	var r: Dictionary = k1.run({"delai_s": "8", "action": "uitips_set"})
	if not bool(r.get("ok", false)): return "persistence : uitips_set en echec : " + str(r.get("error", ""))
	var k2: UiTips = UiTips.new(chemin)
	if not (int(k2.config["delai_s"]) == 8):
		return "persistence : etat perdu apres rechargement"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/ui/ui_tips.gd" $UiTips
Write-FileUtf8 "tests/uitipskit_test.gd" $UiTipsTest

$AllScripts = @($UiTips, $UiTipsTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[UITIPSKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[UITIPSKIT] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[UITIPSKIT] err accolades ($ouvrantes / $fermantes)" } }
if ($problemes -gt 0) { Write-Host "[UITIPSKIT] v6-63 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[UITIPSKIT] v6-63 termine : module + test + verification OK - 10 tests"
