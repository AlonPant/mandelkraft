# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe sceneparitykit
# Module cible : addons/mandelkrafter/ai/tools/scene_parity.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_sceneparitykit.ps1 - v1-2 - Lot 47 - volet 5
# Monolithe 461/500 sceneparitykit : SceneParity (GODOT SPECIFIQUE V2)
# coherence scene-script : noeuds references par les scripts existent, signaux connectes valides, chemins de noeuds corrects, rapport par scene, plafonds, lecture seule.
# TOOLs : sceneparity_check, sceneparity_export, sceneparity_import, aide, reset, version (6 TOOL(s))
# (v1-2) sceneparity_export / sceneparity_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : scenekit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "sceneparity_check":
#       var spt_path: String = "res://addons/mandelkrafter/ai/tools/scene_parity.gd"
#       if not ResourceLoader.exists(spt_path):
#           return "ERROR: module sceneparitykit absent (executez build_mandelkraft_sceneparitykit.ps1)."
#       var spt_inst: RefCounted = load(spt_path).new()
#       var spt_res: Dictionary = spt_inst.call("run", args)
#       if not bool(spt_res.get("ok", false)):
#           return "ERROR: " + String(spt_res.get("error", ""))
#       return "OK: " + String(spt_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$SceneParity = @'
# addons/mandelkrafter/ai/tools/scene_parity.gd - classe SceneParity - Kit 461 sceneparitykit - lot 47 - GODOT SPECIFIQUE V2 - v1-2
# parite : noeuds declares par scene, references de scripts, connexions de signaux, lecture seule.
class_name SceneParity
extends RefCounted

const MARQUEUR: String = "sceneparitykit-v1-2"

const PLAFOND_SCENES: int = 64

var chemin_fichier: String = "user://ia/sceneparitykit.json"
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

func _t_sceneparity_check(args: Dictionary) -> Dictionary:
	## verifie la coherence scene-script : scene -> {noeuds: [], references: [], connexions: []}.
	var scenes: Dictionary = args.get("scenes", {})
	if scenes.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "scenes manquantes"}
	var alertes: Array = []
	var lignes: Array = []
	var nb: int = 0
	for s: String in scenes:
		if nb >= PLAFOND_SCENES:
			break
		nb += 1
		var d: Dictionary = scenes[s]
		var noeuds: Array = d.get("noeuds", [])
		var references: Array = d.get("references", [])
		var connexions: Array = d.get("connexions", [])
		for r: String in references:
			if not noeuds.has(r):
				alertes.append(s + " : noeud reference absent : " + r)
		for c: String in connexions:
			var cible: String = c.split(":")[0]
			if not noeuds.has(cible):
				alertes.append(s + " : connexion vers noeud absent : " + c)
		lignes.append(s + " : " + str(noeuds.size()) + " noeuds, " + str(references.size()) + " references, " + str(connexions.size()) + " connexions")
	var res: Array = []
	res.append("scenes : " + str(nb) + "/" + str(PLAFOND_SCENES))
	for l: String in lignes:
		res.append(l)
	res.append("alertes : " + str(alertes.size()))
	for a: String in alertes:
		res.append(a)
	dernier_rapport = "\n".join(res)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "alertes": alertes}

const ACTIONS: Array = ["sceneparity_check", "sceneparity_export", "sceneparity_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"sceneparity_check": "_t_sceneparity_check", "sceneparity_export": "_t_sceneparity_export", "sceneparity_import": "_t_sceneparity_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "sceneparitykit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("SceneParity v1-2")
	lignes.append("plafond scenes : " + str(PLAFOND_SCENES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_sceneparity_check({"scenes": {"main.tscn": {"noeuds": ["Root", "Root/UI"], "references": ["Root/UI"], "connexions": ["Root:UI:pressed"]}}})
	if not bool(r1.get("ok", false)) or int(r1.get("alertes", []).size()) != 0:
		echecs += 1
		notes.append("scene coherente attendue")
	var r2: Dictionary = _t_sceneparity_check({"scenes": {"a.tscn": {"noeuds": ["Root"], "references": ["Root/Fantome"], "connexions": []}}})
	if not bool(r2.get("ok", false)) or int(r2.get("alertes", []).size()) != 1:
		echecs += 1
		notes.append("noeud absent attendu")
	var r3: Dictionary = _t_sceneparity_check({"scenes": {}})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("check vide accepte")
	var rex: Dictionary = _t_sceneparity_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: SceneParity = SceneParity.new()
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

func _t_sceneparity_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_sceneparity_import(args: Dictionary) -> Dictionary:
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

$SceneParityTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_scene_coherente(): echecs += 1
	if not test_noeud_absent(): echecs += 1
	if not test_connexion_invalide(): echecs += 1
	if not test_rapport_par_scene(): echecs += 1
	if not test_check_vide(): echecs += 1
	if not test_plafond(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[SCENEPARITYKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[SCENEPARITYKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_sceneparitykit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> SceneParity:
	return SceneParity.new("user://t_sceneparitykit/etat.json", Callable())

func test_scene_coherente() -> bool:
	var k: SceneParity = _k()
	var r: Dictionary = k.run({"action": "sceneparity_check", "scenes": {"a.tscn": {"noeuds": ["Root"], "references": ["Root"], "connexions": []}}})
	if int(r.get("alertes", []).size()) != 0:
		return false
	return true

func test_noeud_absent() -> bool:
	var k: SceneParity = _k()
	var r: Dictionary = k.run({"action": "sceneparity_check", "scenes": {"a.tscn": {"noeuds": ["Root"], "references": ["Root/X"], "connexions": []}}})
	if int(r.get("alertes", []).size()) != 1:
		return false
	return true

func test_connexion_invalide() -> bool:
	var k: SceneParity = _k()
	var r: Dictionary = k.run({"action": "sceneparity_check", "scenes": {"a.tscn": {"noeuds": ["Root"], "references": [], "connexions": ["Root/X:pressed"]}}})
	if int(r.get("alertes", []).size()) != 1:
		return false
	return true

func test_rapport_par_scene() -> bool:
	var k: SceneParity = _k()
	var r: Dictionary = k.run({"action": "sceneparity_check", "scenes": {"a.tscn": {"noeuds": ["Root"], "references": [], "connexions": []}, "b.tscn": {"noeuds": ["R"], "references": [], "connexions": []}}})
	if not str(r.get("resultat", "")).contains("scenes : 2/"):
		return false
	return true

func test_check_vide() -> bool:
	var k: SceneParity = _k()
	var r: Dictionary = k.run({"action": "sceneparity_check", "scenes": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_plafond() -> bool:
	var k: SceneParity = _k()
	var scenes: Dictionary = {}
	for i: int in range(100):
		scenes["s" + str(i) + ".tscn"] = {"noeuds": ["R"], "references": [], "connexions": []}
	var r: Dictionary = k.run({"action": "sceneparity_check", "scenes": scenes})
	if not str(r.get("resultat", "")).contains("scenes : " + str(SceneParity.PLAFOND_SCENES) + "/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_sceneparitykit/persist.json"
	var k1: SceneParity = SceneParity.new(chemin_etat, Callable())
	k1.run({"action": "sceneparity_check", "scenes": {"a.tscn": {"noeuds": ["R"], "references": [], "connexions": []}}})
	var k2: SceneParity = SceneParity.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: SceneParity = SceneParity.new("user://t_sceneparitykit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: SceneParity = SceneParity.new("user://t_sceneparitykit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "sceneparity_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: SceneParity = SceneParity.new("user://t_sceneparitykit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "sceneparity_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "sceneparity_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: SceneParity = SceneParity.new("user://t_sceneparitykit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "sceneparity_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "sceneparity_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/scene_parity.gd" $SceneParity
Write-FileUtf8 "tests/sceneparitykit_test.gd" $SceneParityTest

$AllScripts = @($SceneParity, $SceneParityTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[SCENEPARITYKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[SCENEPARITYKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[SCENEPARITYKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[SCENEPARITYKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[SCENEPARITYKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[SCENEPARITYKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[SCENEPARITYKIT] v1-2 termine : module + test + verification OK - 10 tests"
