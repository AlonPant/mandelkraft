# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe projectsettingskit
# Module cible : addons/mandelkrafter/ai/tools/project_settings_audit.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_projectsettingskit.ps1 - v1-2 - Lot 47 - volet 5
# Monolithe 467/500 projectsettingskit : ProjectSettings (GODOT SPECIFIQUE V2)
# audit de project.godot : cles inconnues, valeurs par defaut inutiles, sections orphelines, rapport, lecture seule.
# TOOLs : projectsettings_audit, projectsettings_export, projectsettings_import, aide, reset, version (6 TOOL(s))
# (v1-2) projectsettings_export / projectsettings_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : tomlkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "projectsettings_audit":
#       var pj_path: String = "res://addons/mandelkrafter/ai/tools/project_settings_audit.gd"
#       if not ResourceLoader.exists(pj_path):
#           return "ERROR: module projectsettingskit absent (executez build_mandelkraft_projectsettingskit.ps1)."
#       var pj_inst: RefCounted = load(pj_path).new()
#       var pj_res: Dictionary = pj_inst.call("run", args)
#       if not bool(pj_res.get("ok", false)):
#           return "ERROR: " + String(pj_res.get("error", ""))
#       return "OK: " + String(pj_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ProjectSettings = @'
# addons/mandelkrafter/ai/tools/project_settings_audit.gd - classe ProjectSettingsKit - Kit 467 projectsettingskit - lot 47 - GODOT SPECIFIQUE V2 - v1-2
# audit : cles declarees, cles connues, valeurs par defaut, sections ; inconnues, inutiles, orphelines ; lecture seule.
class_name ProjectSettingsKit
extends RefCounted

const MARQUEUR: String = "projectsettingskit-v1-2"

const PLAFOND_CLES: int = 256

var chemin_fichier: String = "user://ia/projectsettingskit.json"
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

func _t_projectsettings_audit(args: Dictionary) -> Dictionary:
	## audite : cles : {cle: valeur} ; connues : [cles] ; defauts : {cle: valeur}.
	var cles: Dictionary = args.get("cles", {})
	if cles.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "cles manquantes"}
	var connues: Array = args.get("connues", [])
	var defauts: Dictionary = args.get("defauts", {})
	var inconnues: Array = []
	var inutiles: Array = []
	var nb: int = 0
	for c: String in cles:
		if nb >= PLAFOND_CLES:
			break
		nb += 1
		if not connues.has(c):
			inconnues.append(c)
		elif defauts.has(c) and str(defauts[c]) == str(cles[c]):
			inutiles.append(c)
	var sections: Dictionary = {}
	for c: String in cles:
		if c.contains("/"):
			var sec: String = c.split("/")[0]
			sections[sec] = true
	var orphelines: Array = []
	for sec: String in sections:
		var connue: bool = false
		for c: String in cles:
			if c.begins_with(sec + "/") and connues.has(c):
				connue = true
				break
		if not connue:
			orphelines.append(sec)
	var lignes: Array = []
	lignes.append("cles : " + str(nb) + "/" + str(PLAFOND_CLES))
	lignes.append("inconnues : " + str(inconnues.size()))
	for i: String in inconnues:
		lignes.append(i)
	lignes.append("valeurs par defaut inutiles : " + str(inutiles.size()))
	lignes.append("sections orphelines : " + str(orphelines.size()))
	for o: String in orphelines:
		lignes.append(o)
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "inconnues": inconnues, "orphelines": orphelines}

const ACTIONS: Array = ["projectsettings_audit", "projectsettings_export", "projectsettings_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"projectsettings_audit": "_t_projectsettings_audit", "projectsettings_export": "_t_projectsettings_export", "projectsettings_import": "_t_projectsettings_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "projectsettingskit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ProjectSettingsKit v1-2")
	lignes.append("plafond cles : " + str(PLAFOND_CLES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
	else:
		stats["refus"] = int(stats["refus"]) + 1
	return r

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = run({"action": "projectsettings_audit", "cles": {"application/run/main_scene": "res://main.tscn"}, "connues": ["application/run/main_scene"], "defauts": {}})
	if not bool(r1.get("ok", false)) or int(r1.get("inconnues", []).size()) != 0:
		echecs += 1
		notes.append("cle connue attendue")
	var r2: Dictionary = run({"action": "projectsettings_audit", "cles": {"inconnue/x": "1"}, "connues": [], "defauts": {}})
	if not bool(r2.get("ok", false)) or int(r2.get("inconnues", []).size()) != 1:
		echecs += 1
		notes.append("cle inconnue attendue")
	var r3: Dictionary = run({"action": "projectsettings_audit", "cles": {"a/b": "defaut"}, "connues": ["a/b"], "defauts": {"a/b": "defaut"}})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("defaut inutiles : 1"):
		echecs += 1
		notes.append("valeur par defaut inutile attendue")
	var rex: Dictionary = run({"action": "projectsettings_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ProjectSettingsKit = ProjectSettingsKit.new()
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

func _t_projectsettings_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_projectsettings_import(args: Dictionary) -> Dictionary:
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

$ProjectSettingsTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_cle_connue(): echecs += 1
	if not test_cle_inconnue(): echecs += 1
	if not test_defaut_inutile(): echecs += 1
	if not test_section_orpheline(): echecs += 1
	if not test_section_vivante(): echecs += 1
	if not test_audit_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[PROJECTSETTINGSKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[PROJECTSETTINGSKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_projectsettingskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ProjectSettings:
	return ProjectSettings.new("user://t_projectsettingskit/etat.json", Callable())

func test_cle_connue() -> bool:
	var k: ProjectSettings = _k()
	var r: Dictionary = k.run({"action": "projectsettings_audit", "cles": {"a/b": "1"}, "connues": ["a/b"], "defauts": {}})
	if int(r.get("inconnues", []).size()) != 0:
		return false
	return true

func test_cle_inconnue() -> bool:
	var k: ProjectSettings = _k()
	var r: Dictionary = k.run({"action": "projectsettings_audit", "cles": {"x/y": "1"}, "connues": [], "defauts": {}})
	if int(r.get("inconnues", []).size()) != 1:
		return false
	return true

func test_defaut_inutile() -> bool:
	var k: ProjectSettings = _k()
	var r: Dictionary = k.run({"action": "projectsettings_audit", "cles": {"a/b": "v"}, "connues": ["a/b"], "defauts": {"a/b": "v"}})
	if not str(r.get("resultat", "")).contains("defaut inutiles : 1"):
		return false
	return true

func test_section_orpheline() -> bool:
	var k: ProjectSettings = _k()
	var r: Dictionary = k.run({"action": "projectsettings_audit", "cles": {"zone/cle": "1"}, "connues": [], "defauts": {}})
	if int(r.get("orphelines", []).size()) != 1:
		return false
	return true

func test_section_vivante() -> bool:
	var k: ProjectSettings = _k()
	var r: Dictionary = k.run({"action": "projectsettings_audit", "cles": {"zone/cle": "1"}, "connues": ["zone/cle"], "defauts": {}})
	if int(r.get("orphelines", []).size()) != 0:
		return false
	return true

func test_audit_vide() -> bool:
	var k: ProjectSettings = _k()
	var r: Dictionary = k.run({"action": "projectsettings_audit", "cles": {}, "connues": [], "defauts": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_projectsettingskit/persist.json"
	var k1: ProjectSettings = ProjectSettings.new(chemin_etat, Callable())
	k1.run({"action": "projectsettings_audit", "cles": {"a/b": "1"}, "connues": [], "defauts": {}})
	var k2: ProjectSettings = ProjectSettings.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: ProjectSettings = ProjectSettings.new("user://t_projectsettingskit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ProjectSettings = ProjectSettings.new("user://t_projectsettingskit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "projectsettings_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ProjectSettings = ProjectSettings.new("user://t_projectsettingskit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "projectsettings_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "projectsettings_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ProjectSettings = ProjectSettings.new("user://t_projectsettingskit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "projectsettings_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "projectsettings_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/project_settings_audit.gd" $ProjectSettings
Write-FileUtf8 "tests/projectsettingskit_test.gd" $ProjectSettingsTest

$AllScripts = @($ProjectSettings, $ProjectSettingsTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[PROJECTSETTINGSKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[PROJECTSETTINGSKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[PROJECTSETTINGSKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[PROJECTSETTINGSKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[PROJECTSETTINGSKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[PROJECTSETTINGSKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[PROJECTSETTINGSKIT] v1-2 termine : module + test + verification OK - 10 tests"
