# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe scenemetricskit
# Module cible : addons/mandelkrafter/ai/tools/scene_metrics.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_scenemetricskit.ps1 - v1-2 - Lot 47 - volet 5
# Monolithe 465/500 scenemetricskit : SceneMetrics (GODOT SPECIFIQUE V2)
# metriques statiques des scenes : noeuds, ressources embarquees, taille, profondeur, rapport par scene, plafonds, lecture seule.
# TOOLs : scenemetrics_report, scenemetrics_export, scenemetrics_import, aide, reset, version (6 TOOL(s))
# (v1-2) scenemetrics_export / scenemetrics_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : analysekit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "scenemetrics_report":
#       var sm_path: String = "res://addons/mandelkrafter/ai/tools/scene_metrics.gd"
#       if not ResourceLoader.exists(sm_path):
#           return "ERROR: module scenemetricskit absent (executez build_mandelkraft_scenemetricskit.ps1)."
#       var sm_inst: RefCounted = load(sm_path).new()
#       var sm_res: Dictionary = sm_inst.call("run", args)
#       if not bool(sm_res.get("ok", false)):
#           return "ERROR: " + String(sm_res.get("error", ""))
#       return "OK: " + String(sm_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$SceneMetrics = @'
# addons/mandelkrafter/ai/tools/scene_metrics.gd - classe SceneMetrics - Kit 465 scenemetricskit - lot 47 - GODOT SPECIFIQUE V2 - v1-2
# metriques : noeuds, ressources embarquees, taille, profondeur ; seuils declares ; lecture seule.
class_name SceneMetrics
extends RefCounted

const MARQUEUR: String = "scenemetricskit-v1-2"

const SEUIL_NOEUDS: int = 100
const SEUIL_TAILLE: int = 200000
const PLAFOND_SCENES: int = 64

var chemin_fichier: String = "user://ia/scenemetricskit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var dernier_rapport: String = ""

func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()

func _horodatage() -> String:
	if horloge.is_valid():
		return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)

func _t_scenemetrics_report(args: Dictionary) -> Dictionary:
	## rapport par scene : scene -> {noeuds: n, ressources: n, taille: o, profondeur: n}.
	var scenes: Dictionary = args.get("scenes", {})
	if scenes.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "scenes manquantes"}
	var depassements: Array = []
	var lignes: Array = []
	var nb: int = 0
	for s: String in scenes:
		if nb >= PLAFOND_SCENES:
			break
		nb += 1
		var d: Dictionary = scenes[s]
		var noeuds: int = int(d.get("noeuds", 0))
		var ressources: int = int(d.get("ressources", 0))
		var taille: int = int(d.get("taille", 0))
		var profondeur: int = int(d.get("profondeur", 0))
		lignes.append(s + " : " + str(noeuds) + " noeuds, " + str(ressources) + " ressources, " + str(taille) + " o, profondeur " + str(profondeur))
		if noeuds > SEUIL_NOEUDS:
			depassements.append(s + " : noeuds > " + str(SEUIL_NOEUDS))
		if taille > SEUIL_TAILLE:
			depassements.append(s + " : taille > " + str(SEUIL_TAILLE) + " o")
	var res: Array = []
	res.append("scenes : " + str(nb) + "/" + str(PLAFOND_SCENES))
	for l: String in lignes:
		res.append(l)
	res.append("depassements : " + str(depassements.size()))
	for d: String in depassements:
		res.append(d)
	dernier_rapport = "\n".join(res)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "depassements": depassements}

const ACTIONS: Array = ["scenemetrics_report", "scenemetrics_export", "scenemetrics_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"scenemetrics_report": "_t_scenemetrics_report", "scenemetrics_export": "_t_scenemetrics_export", "scenemetrics_import": "_t_scenemetrics_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

var journal: Array = []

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


func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "scenemetricskit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("SceneMetrics v1-2")
	lignes.append("seuils : " + str(SEUIL_NOEUDS) + " noeuds, " + str(SEUIL_TAILLE) + " o")
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_scenemetrics_report({"scenes": {"a.tscn": {"noeuds": 10, "ressources": 2, "taille": 1000, "profondeur": 3}}})
	if not bool(r1.get("ok", false)) or int(r1.get("depassements", []).size()) != 0:
		echecs += 1
		notes.append("scene sous les seuils attendue")
	var r2: Dictionary = _t_scenemetrics_report({"scenes": {"a.tscn": {"noeuds": 500, "ressources": 2, "taille": 900000, "profondeur": 3}}})
	if not bool(r2.get("ok", false)) or int(r2.get("depassements", []).size()) != 2:
		echecs += 1
		notes.append("2 depassements attendus")
	var r3: Dictionary = _t_scenemetrics_report({"scenes": {}})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("rapport vide accepte")
	var rex: Dictionary = _t_scenemetrics_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: SceneMetrics = SceneMetrics.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "dernier_rapport": dernier_rapport, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_scenemetrics_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_scenemetrics_import(args: Dictionary) -> Dictionary:
	## restaure un instantane : refuse le json invalide et le marqueur etranger.
	var texte: String = str(args.get("instantane", ""))
	if texte == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane manquant"}
	var donnees: Variant = JSON.parse_string(texte)
	if typeof(donnees) != TYPE_DICTIONARY:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane invalide : json attendu"}
	if not charger_dico(donnees):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "instantane refuse : marqueur etranger ou types invalides"}
	_sauver()
	return {"ok": true, "resultat": "instantane importe", "error": ""}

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
	charger_dico(d)

func _sauver() -> bool:
	if chemin_fichier == "":
		return true
	var donnees: Dictionary = vers_dico()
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

'@

$SceneMetricsTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_sous_seuils(): echecs += 1
	if not test_noeuds_seuil(): echecs += 1
	if not test_taille_seuil(): echecs += 1
	if not test_rapport_par_scene(): echecs += 1
	if not test_rapport_vide(): echecs += 1
	if not test_plafond(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[SCENEMETRICSKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[SCENEMETRICSKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_scenemetricskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> SceneMetrics:
	return SceneMetrics.new("user://t_scenemetricskit/etat.json", Callable())

func test_sous_seuils() -> bool:
	var k: SceneMetrics = _k()
	var r: Dictionary = k.run({"action": "scenemetrics_report", "scenes": {"a": {"noeuds": 5, "ressources": 1, "taille": 100, "profondeur": 2}}})
	if int(r.get("depassements", []).size()) != 0:
		return false
	return true

func test_noeuds_seuil() -> bool:
	var k: SceneMetrics = _k()
	var r: Dictionary = k.run({"action": "scenemetrics_report", "scenes": {"a": {"noeuds": 200, "ressources": 1, "taille": 100, "profondeur": 2}}})
	if int(r.get("depassements", []).size()) != 1:
		return false
	return true

func test_taille_seuil() -> bool:
	var k: SceneMetrics = _k()
	var r: Dictionary = k.run({"action": "scenemetrics_report", "scenes": {"a": {"noeuds": 1, "ressources": 1, "taille": 999999, "profondeur": 2}}})
	if int(r.get("depassements", []).size()) != 1:
		return false
	return true

func test_rapport_par_scene() -> bool:
	var k: SceneMetrics = _k()
	var r: Dictionary = k.run({"action": "scenemetrics_report", "scenes": {"a": {"noeuds": 1, "ressources": 0, "taille": 10, "profondeur": 1}, "b": {"noeuds": 2, "ressources": 0, "taille": 20, "profondeur": 1}}})
	if not str(r.get("resultat", "")).contains("scenes : 2/"):
		return false
	return true

func test_rapport_vide() -> bool:
	var k: SceneMetrics = _k()
	var r: Dictionary = k.run({"action": "scenemetrics_report", "scenes": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_plafond() -> bool:
	var k: SceneMetrics = _k()
	var scenes: Dictionary = {}
	for i: int in range(100):
		scenes["s" + str(i)] = {"noeuds": 1, "ressources": 0, "taille": 1, "profondeur": 1}
	var r: Dictionary = k.run({"action": "scenemetrics_report", "scenes": scenes})
	if not str(r.get("resultat", "")).contains("scenes : " + str(SceneMetrics.PLAFOND_SCENES) + "/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_scenemetricskit/persist.json"
	var k1: SceneMetrics = SceneMetrics.new(chemin_etat, Callable())
	k1.run({"action": "scenemetrics_report", "scenes": {"a": {"noeuds": 1, "ressources": 0, "taille": 1, "profondeur": 1}}})
	var k2: SceneMetrics = SceneMetrics.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: SceneMetrics = SceneMetrics.new("user://t_scenemetricskit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: SceneMetrics = SceneMetrics.new("user://t_scenemetricskit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "scenemetrics_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: SceneMetrics = SceneMetrics.new("user://t_scenemetricskit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "scenemetrics_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "scenemetrics_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: SceneMetrics = SceneMetrics.new("user://t_scenemetricskit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "scenemetrics_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "scenemetrics_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/scene_metrics.gd" $SceneMetrics
Write-FileUtf8 "tests/scenemetricskit_test.gd" $SceneMetricsTest

$AllScripts = @($SceneMetrics, $SceneMetricsTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[SCENEMETRICSKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[SCENEMETRICSKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[SCENEMETRICSKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[SCENEMETRICSKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[SCENEMETRICSKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[SCENEMETRICSKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[SCENEMETRICSKIT] v1-2 termine : module + test + verification OK - 10 tests"
