# build_mandelkraft_promptabkit.ps1 - v6-63 - Lot 13
# Monolithe 122/200 promptabkit : PromptAB (IA V2 - QUALITE)
# TOOLs : promptab_run, promptab_result, aide, reset, version (5 TOOL(s))

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Force -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$PromptAB = @'
# addons/mandelkrafter/ai/tools/prompt_ab.gd - classe PromptAB - Kit 122 promptabkit - lot 13 - IA V2 - QUALITE - v6-63
# comparaison A/B de prompts : variantes evaluees avec scores, vainqueur
# par meilleur score, journal horodate des evaluations plafonne,
# persistance.
class_name PromptAB
extends RefCounted
const PLAFOND: int = 64
var chemin_fichier: String = "user://ia/promptabkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var variantes: Dictionary = {}
func _t_promptab_run(args: Dictionary) -> Dictionary:
	var liste: String = str(args.get("variantes", "")).strip_edges()
	var scores_txt: String = str(args.get("scores", "")).strip_edges()
	if liste == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "args attendus : variantes=A,B;scores=70,80"}
	var noms: PackedStringArray = liste.split(",")
	var valeurs: PackedStringArray = scores_txt.split(",")
	if valeurs.size() != noms.size():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "autant de scores que de variantes attendu"}
	var i: int = 0
	while i < noms.size():
		variantes[noms[i]] = int(valeurs[i])
		if entrees.size() >= PLAFOND:
			entrees.pop_at(0)
		entrees.append({"date": _horodatage(), "variante": noms[i], "score": int(valeurs[i])})
		i += 1
	_sauver()
	return {"ok": true, "resultat": str(noms.size()) + " variante(s) evaluee(s)", "error": ""}
func _t_promptab_result(args: Dictionary) -> Dictionary:
	var meilleur: String = ""
	var meilleur_score: int = -1
	for cle: String in variantes.keys():
		if int(variantes[cle]) > meilleur_score:
			meilleur_score = int(variantes[cle])
			meilleur = cle
	if meilleur == "": return {"ok": true, "resultat": "(aucune variante evaluee)", "error": ""}
	return {"ok": true, "resultat": "vainqueur : " + meilleur + " (" + str(meilleur_score) + ")", "error": ""}
func detail_rapport() -> String:
	return "variantes : " + str(variantes.size())
const ACTIONS: Array = ["promptab_run", "promptab_result", "aide", "reset", "version"]
const METHODS: Dictionary = {"promptab_run": "_t_promptab_run", "promptab_result": "_t_promptab_result", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "promptabkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["promptab_run", "promptab_result", "aide", "reset"])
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
	lignes.append("PromptAB v6-63")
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
	var plan: Array = [[{"variantes": "A,B", "scores": "70,80", "action": "promptab_run"}, false], [{"action": "promptab_result"}, false]]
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

$PromptABTest = @'
extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_promptabkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_promptab_run() -> String:
	_wipe()
	var k: PromptAB = PromptAB.new("user://t_promptabkit/promptab_run.json")
	var r: Dictionary = k.run({"variantes": "A,B", "scores": "70,80", "action": "promptab_run"})
	if not bool(r.get("ok", false)): return "promptab_run : " + str(r.get("error", ""))
	return ""
func test_promptab_result() -> String:
	_wipe()
	var k: PromptAB = PromptAB.new("user://t_promptabkit/promptab_result.json")
	var r: Dictionary = k.run({"action": "promptab_result"})
	if not bool(r.get("ok", false)): return "promptab_result : " + str(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: PromptAB = PromptAB.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: PromptAB = PromptAB.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: PromptAB = PromptAB.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + str(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: PromptAB = PromptAB.new("user://t_promptabkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: PromptAB = PromptAB.new("user://t_promptabkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: PromptAB = PromptAB.new("user://t_promptabkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: PromptAB = PromptAB.new("user://t_promptabkit/stats.json")
	k.run({"variantes": "A,B", "scores": "70,80", "action": "promptab_run"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_promptabkit/persist.json"
	var k1: PromptAB = PromptAB.new(chemin)
	var r: Dictionary = k1.run({"variantes": "A,B", "scores": "70,80", "action": "promptab_run"})
	if not bool(r.get("ok", false)): return "persistence : promptab_run en echec : " + str(r.get("error", ""))
	var k2: PromptAB = PromptAB.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/prompt_ab.gd" $PromptAB
Write-FileUtf8 "tests/promptabkit_test.gd" $PromptABTest

$AllScripts = @($PromptAB, $PromptABTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[PROMPTABKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[PROMPTABKIT] err walrus" }; $ouvrantes = ([regex]::Matches($s, '\{')).Count; $fermantes = ([regex]::Matches($s, '\}')).Count; if ($ouvrantes -ne $fermantes) { $problemes++; Write-Host "[PROMPTABKIT] err accolades ($ouvrantes / $fermantes)" } }
if ($problemes -gt 0) { Write-Host "[PROMPTABKIT] v6-63 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[PROMPTABKIT] v6-63 termine : module + test + verification OK - 10 tests"
