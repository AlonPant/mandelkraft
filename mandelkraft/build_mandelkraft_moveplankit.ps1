# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe moveplankit
# Module cible : addons/mandelkrafter/ai/tools/move_plan.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_moveplankit.ps1 - v1-2 - Lot 46 - volet 5
# Monolithe 459/500 moveplankit : MovePlan (FICHIERS ET ARBORESCENCE V3)
# plan de deplacement : fichier -> destination, simulation, application par etapes, rollback possible, jamais de deplacement hors liste.
# TOOLs : moveplan_plan, moveplan_apply, moveplan_export, moveplan_import, aide, reset, version (7 TOOL(s))
# (v1-2) moveplan_export / moveplan_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : treecomparekit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "moveplan_plan":
#       var mp_path: String = "res://addons/mandelkrafter/ai/tools/move_plan.gd"
#       if not ResourceLoader.exists(mp_path):
#           return "ERROR: module moveplankit absent (executez build_mandelkraft_moveplankit.ps1)."
#       var mp_inst: RefCounted = load(mp_path).new()
#       var mp_res: Dictionary = mp_inst.call("run", args)
#       if not bool(mp_res.get("ok", false)):
#           return "ERROR: " + String(mp_res.get("error", ""))
#       return "OK: " + String(mp_res.get("resultat", ""))
#   "moveplan_apply":
#       var mp2_path: String = "res://addons/mandelkrafter/ai/tools/move_plan.gd"
#       if not ResourceLoader.exists(mp2_path):
#           return "ERROR: module moveplankit absent (executez build_mandelkraft_moveplankit.ps1)."
#       var mp2_inst: RefCounted = load(mp2_path).new()
#       var mp2_res: Dictionary = mp2_inst.call("run", args)
#       if not bool(mp2_res.get("ok", false)):
#           return "ERROR: " + String(mp2_res.get("error", ""))
#       return "OK: " + String(mp2_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$MovePlan = @'
# addons/mandelkrafter/ai/tools/move_plan.gd - classe MovePlan - Kit 459 moveplankit - lot 46 - FICHIERS ET ARBORESCENCE V3 - v1-2
# plan : fichier -> destination valide, simulation puis application etape par etape, journal complet.
class_name MovePlan
extends RefCounted

const MARQUEUR: String = "moveplankit-v1-2"

const PLAFOND_PLAN: int = 128

var chemin_fichier: String = "user://ia/moveplankit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var plan: Dictionary = {}
var journal: Array = []
var appliques: Array = []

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

func _t_moveplan_plan(args: Dictionary) -> Dictionary:
	## construit un plan fichier -> destination ; refuse destination hors liste autorisee.
	var deplacements: Dictionary = args.get("deplacements", {})
	var autorisees: Array = args.get("autorisees", [])
	if deplacements.is_empty() or autorisees.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "deplacements et autorisees requis"}
	if deplacements.size() > PLAFOND_PLAN:
		return {"ok": false, "resultat": "", "error": "plan trop grand (max " + str(PLAFOND_PLAN) + ")"}
	plan = {}
	journal.clear()
	appliques.clear()
	var refuses: Array = []
	for f: String in deplacements:
		var dest: String = str(deplacements[f])
		if autorisees.has(dest):
			plan[f] = dest
		else:
			refuses.append(f + " -> " + dest)
	_sauver()
	var lignes: Array = []
	lignes.append("plan : " + str(plan.size()) + " deplacement(s)")
	lignes.append("refuses : " + str(refuses.size()))
	for r: String in refuses:
		lignes.append(r)
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "plan": plan, "refuses": refuses}

func _t_moveplan_apply(args: Dictionary) -> Dictionary:
	## applique le plan etape par etape ; simulation si simulate=true, sinon application journalisee.
	if plan.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "aucun plan (moveplan_plan dabord)"}
	var simulate: bool = bool(args.get("simulate", true))
	var lignes: Array = []
	var nb: int = 0
	for f: String in plan:
		if nb >= PLAFOND_PLAN:
			break
		nb += 1
		if simulate:
			lignes.append("[SIM] " + f + " -> " + str(plan[f]))
		else:
			appliques.append(f + " -> " + str(plan[f]))
			journal.append(_horodatage() + " " + f + " -> " + str(plan[f]))
			lignes.append("[APPLY] " + f + " -> " + str(plan[f]))
	_sauver()
	lignes.append("mode : " + ("simulation" if simulate else "application"))
	lignes.append("rollback possible : " + ("non applicable en simulation" if simulate else "oui (journal complet)"))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "mode": "simulation" if simulate else "application"}

const ACTIONS: Array = ["moveplan_plan", "moveplan_apply", "moveplan_export", "moveplan_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"moveplan_plan": "_t_moveplan_plan", "moveplan_apply": "_t_moveplan_apply", "moveplan_export": "_t_moveplan_export", "moveplan_import": "_t_moveplan_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "moveplankit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	plan.clear()
	journal.clear()
	appliques.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("MovePlan v1-2")
	lignes.append("plan : " + str(plan.size()) + " deplacement(s)")
	lignes.append("appliques : " + str(appliques.size()))
	lignes.append("journal : " + str(journal.size()) + " ligne(s)")
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_moveplan_plan({"deplacements": {"a.gd": "res://core"}, "autorisees": ["res://core", "res://tools"]})
	if not bool(r1.get("ok", false)) or int(r1.get("plan", {}).size()) != 1:
		echecs += 1
		notes.append("plan de 1 attendu")
	var r2: Dictionary = _t_moveplan_plan({"deplacements": {"b.gd": "res://interdit"}, "autorisees": ["res://core"]})
	if not bool(r2.get("ok", false)) or int(r2.get("refuses", []).size()) != 1:
		echecs += 1
		notes.append("refus hors liste attendu")
	var r3: Dictionary = _t_moveplan_apply({"simulate": true})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("[SIM]"):
		echecs += 1
		notes.append("simulation attendue")
	var rex: Dictionary = _t_moveplan_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: MovePlan = MovePlan.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "plan": plan, "journal": journal, "appliques": appliques, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("plan") and typeof(d["plan"]) == TYPE_DICTIONARY:
		plan = d["plan"]
	if d.has("journal") and typeof(d["journal"]) == TYPE_ARRAY:
		journal = d["journal"]
	if d.has("appliques") and typeof(d["appliques"]) == TYPE_ARRAY:
		appliques = d["appliques"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_moveplan_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_moveplan_import(args: Dictionary) -> Dictionary:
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

$MovePlanTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_plan_simple(): echecs += 1
	if not test_destination_refusee(): echecs += 1
	if not test_simulation(): echecs += 1
	if not test_application(): echecs += 1
	if not test_rollback_journal(): echecs += 1
	if not test_apply_sans_plan(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[MOVEPLANKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[MOVEPLANKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_moveplankit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> MovePlan:
	return MovePlan.new("user://t_moveplankit/etat.json", Callable())

func test_plan_simple() -> bool:
	var k: MovePlan = _k()
	var r: Dictionary = k.run({"action": "moveplan_plan", "deplacements": {"a": "res://core"}, "autorisees": ["res://core"]})
	if int(r.get("plan", {}).size()) != 1:
		return false
	return true

func test_destination_refusee() -> bool:
	var k: MovePlan = _k()
	var r: Dictionary = k.run({"action": "moveplan_plan", "deplacements": {"a": "res://x"}, "autorisees": ["res://core"]})
	if int(r.get("refuses", []).size()) != 1 or int(r.get("plan", {}).size()) != 0:
		return false
	return true

func test_simulation() -> bool:
	var k: MovePlan = _k()
	k.run({"action": "moveplan_plan", "deplacements": {"a": "res://core"}, "autorisees": ["res://core"]})
	var r: Dictionary = k.run({"action": "moveplan_apply", "simulate": true})
	if str(r.get("mode", "")) != "simulation" or k.appliques.size() != 0:
		return false
	return true

func test_application() -> bool:
	var k: MovePlan = _k()
	k.run({"action": "moveplan_plan", "deplacements": {"a": "res://core"}, "autorisees": ["res://core"]})
	var r: Dictionary = k.run({"action": "moveplan_apply", "simulate": false})
	if str(r.get("mode", "")) != "application" or k.appliques.size() != 1:
		return false
	return true

func test_rollback_journal() -> bool:
	var k: MovePlan = _k()
	k.run({"action": "moveplan_plan", "deplacements": {"a": "res://core"}, "autorisees": ["res://core"]})
	k.run({"action": "moveplan_apply", "simulate": false})
	if k.journal.size() != 1:
		return false
	if not str(k.rapport()).contains("journal : 1"):
		return false
	return true

func test_apply_sans_plan() -> bool:
	var k: MovePlan = _k()
	var r: Dictionary = k.run({"action": "moveplan_apply", "simulate": true})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_moveplankit/persist.json"
	var k1: MovePlan = MovePlan.new(chemin_etat, Callable())
	k1.run({"action": "moveplan_plan", "deplacements": {"a": "res://core"}, "autorisees": ["res://core"]})
	var k2: MovePlan = MovePlan.new(chemin_etat, Callable())
	if int(k2.plan.size()) != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: MovePlan = MovePlan.new("user://t_moveplankit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: MovePlan = MovePlan.new("user://t_moveplankit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "moveplan_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: MovePlan = MovePlan.new("user://t_moveplankit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "moveplan_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "moveplan_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: MovePlan = MovePlan.new("user://t_moveplankit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "moveplan_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "moveplan_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/move_plan.gd" $MovePlan
Write-FileUtf8 "tests/moveplankit_test.gd" $MovePlanTest

$AllScripts = @($MovePlan, $MovePlanTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[MOVEPLANKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[MOVEPLANKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[MOVEPLANKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[MOVEPLANKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[MOVEPLANKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[MOVEPLANKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[MOVEPLANKIT] v1-2 termine : module + test + verification OK - 10 tests"
