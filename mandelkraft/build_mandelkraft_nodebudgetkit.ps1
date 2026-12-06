# build_mandelkraft_nodebudgetkit.ps1 - v6-63 - Lot 11
# Monolithe 108/200 nodebudgetkit : NodeBudget (MEMOIRE V2 - NOEUDS)
# TOOLs : nodebudget_status, nodebudget_set, aide, reset, version (5 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$NodeBudget = @'
# addons/mandelkrafter/ai/core/node_budget.gd - classe NodeBudget - Kit 108 nodebudgetkit - lot 11 - MEMOIRE V2 - NOEUDS - v6-63
# budget de noeuds par categorie : compteurs declares, plafond pour l
# arbre d interface, alerte de croissance anormale au-dela du plafond,
# rapport lisible.
class_name NodeBudget
extends RefCounted
const PLAFOND: int = 64
const PLAFOND_UI_DEFAUT: int = 500
var chemin_fichier: String = "user://ia/nodebudgetkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var compteurs: Dictionary = {}
func compter(categorie: String, n: int) -> void:
	compteurs[categorie] = int(compteurs.get(categorie, 0)) + n
func _t_nodebudget_status(args: Dictionary) -> Dictionary:
	var plafond_ui: int = int(config.get("plafond_ui", PLAFOND_UI_DEFAUT))
	var ui: int = int(compteurs.get("ui", 0))
	var alerte: String = "ok"
	if ui > plafond_ui:
		alerte = "CROISSANCE ANORMALE"
	var parties: Array = []
	for cle: String in compteurs.keys():
		parties.append(cle + " : " + str(int(compteurs[cle])))
	var texte: String = alerte + " - ui " + str(ui) + "/" + str(plafond_ui)
	if not parties.is_empty():
		texte += " - " + ", ".join(parties)
	return {"ok": true, "resultat": texte, "error": ""}
func detail_rapport() -> String:
	return "categories suivies : " + str(compteurs.size())
func _t_nodebudget_set(args: Dictionary) -> Dictionary:
	var valeur: int = clampi(int(args.get("plafond_ui", 500)), 100, 10000)
	config["plafond_ui"] = valeur
	_sauver()
	return {"ok": true, "resultat": "plafond_ui : " + str(valeur), "error": ""}
const ACTIONS: Array = ["nodebudget_status", "nodebudget_set", "aide", "reset", "version"]
const METHODS: Dictionary = {"nodebudget_status": "_t_nodebudget_status", "nodebudget_set": "_t_nodebudget_set", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "nodebudgetkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["nodebudget_status", "nodebudget_set", "aide", "reset"])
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
	lignes.append("NodeBudget v6-63")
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
	var plan: Array = [[{"action": "nodebudget_status"}, false], [{"plafond_ui": "500", "action": "nodebudget_set"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""

'@

$NodeBudgetTest = @'
extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_nodebudgetkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_nodebudget_status() -> String:
	_wipe()
	var k: NodeBudget = NodeBudget.new("user://t_nodebudgetkit/nodebudget_status.json")
	var r: Dictionary = k.run({"action": "nodebudget_status"})
	if not bool(r.get("ok", false)): return "nodebudget_status : " + str(r.get("error", ""))
	return ""
func test_nodebudget_set() -> String:
	_wipe()
	var k: NodeBudget = NodeBudget.new("user://t_nodebudgetkit/nodebudget_set.json")
	var r: Dictionary = k.run({"plafond_ui": "500", "action": "nodebudget_set"})
	if not bool(r.get("ok", false)): return "nodebudget_set : " + str(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: NodeBudget = NodeBudget.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: NodeBudget = NodeBudget.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: NodeBudget = NodeBudget.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: NodeBudget = NodeBudget.new("user://t_nodebudgetkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: NodeBudget = NodeBudget.new("user://t_nodebudgetkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: NodeBudget = NodeBudget.new("user://t_nodebudgetkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: NodeBudget = NodeBudget.new("user://t_nodebudgetkit/stats.json")
	k.run({"action": "nodebudget_status"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_nodebudgetkit/persist.json"
	var k1: NodeBudget = NodeBudget.new(chemin)
	k1.run({"plafond_ui": "500", "action": "nodebudget_set"})
	var k2: NodeBudget = NodeBudget.new(chemin)
	if k2.config.is_empty() and k2.entrees.is_empty():
		return "persistence : etat vide apres rechargement"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/core/node_budget.gd" $NodeBudget
Write-FileUtf8 "tests/nodebudgetkit_test.gd" $NodeBudgetTest

$AllScripts = @($NodeBudget, $NodeBudgetTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[NODEBUDGETKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[NODEBUDGETKIT] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[NODEBUDGETKIT] err accolades ($ouvrantes / $fermantes)" } }
if ($problemes -gt 0) { Write-Host "[NODEBUDGETKIT] v6-63 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[NODEBUDGETKIT] v6-63 termine : module + test + verification OK - 10 tests"
