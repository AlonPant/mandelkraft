# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe inputcheckkit
# Module cible : addons/mandelkrafter/ai/tools/input_check.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_inputcheckkit.ps1 - v1-2 - Lot 47 - volet 5
# Monolithe 466/500 inputcheckkit : InputCheck (GODOT SPECIFIQUE V2)
# actions d entree : actions declarees vs utilisees, doublons de touches, orphelins, rapport, complement de keybindkit (gestion) par l audit, lecture seule.
# TOOLs : inputcheck_audit, inputcheck_export, inputcheck_import, aide, reset, version (6 TOOL(s))
# (v1-2) inputcheck_export / inputcheck_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : keybindkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "inputcheck_audit":
#       var ic_path: String = "res://addons/mandelkrafter/ai/tools/input_check.gd"
#       if not ResourceLoader.exists(ic_path):
#           return "ERROR: module inputcheckkit absent (executez build_mandelkraft_inputcheckkit.ps1)."
#       var ic_inst: RefCounted = load(ic_path).new()
#       var ic_res: Dictionary = ic_inst.call("run", args)
#       if not bool(ic_res.get("ok", false)):
#           return "ERROR: " + String(ic_res.get("error", ""))
#       return "OK: " + String(ic_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$InputCheck = @'
# addons/mandelkrafter/ai/tools/input_check.gd - classe InputCheck - Kit 466 inputcheckkit - lot 47 - GODOT SPECIFIQUE V2 - v1-2
# entrees : actions declarees, actions utilisees, touches par action, orphelins et doublons, lecture seule.
class_name InputCheck
extends RefCounted

const MARQUEUR: String = "inputcheckkit-v1-2"

const PLAFOND_ACTIONS: int = 128

var chemin_fichier: String = "user://ia/inputcheckkit.json"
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

func _t_inputcheck_audit(args: Dictionary) -> Dictionary:
	## audite : declarees : [actions] ; utilisees : [actions] ; touches : {action: touche}.
	var declarees: Array = args.get("declarees", [])
	if declarees.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "actions declarees manquantes"}
	var utilisees: Array = args.get("utilisees", [])
	var touches: Dictionary = args.get("touches", {})
	var orphelins: Array = []
	for a: String in declarees:
		if not utilisees.has(a):
			orphelins.append(a)
	var manquantes: Array = []
	for a: String in utilisees:
		if not declarees.has(a):
			manquantes.append(a)
	var par_touche: Dictionary = {}
	for a: String in touches:
		var t: String = str(touches[a])
		if not par_touche.has(t):
			par_touche[t] = []
		par_touche[t].append(a)
	var doublons: Array = []
	for t: String in par_touche:
		if par_touche[t].size() > 1:
			doublons.append(t + " : " + ", ".join(par_touche[t]))
	var lignes: Array = []
	lignes.append("actions declarees : " + str(declarees.size()) + "/" + str(PLAFOND_ACTIONS))
	lignes.append("orphelins (declarees jamais utilisees) : " + str(orphelins.size()))
	lignes.append("manquantes (utilisees non declarees) : " + str(manquantes.size()))
	lignes.append("doublons de touches : " + str(doublons.size()))
	for d: String in doublons:
		lignes.append(d)
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "orphelins": orphelins, "doublons": doublons}

const ACTIONS: Array = ["inputcheck_audit", "inputcheck_export", "inputcheck_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"inputcheck_audit": "_t_inputcheck_audit", "inputcheck_export": "_t_inputcheck_export", "inputcheck_import": "_t_inputcheck_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "inputcheckkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("InputCheck v1-2")
	lignes.append("plafond actions : " + str(PLAFOND_ACTIONS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_inputcheck_audit({"declarees": ["saut", "tir"], "utilisees": ["saut", "tir"], "touches": {"saut": "Espace", "tir": "Clic"}})
	if not bool(r1.get("ok", false)) or int(r1.get("orphelins", []).size()) != 0 or int(r1.get("doublons", []).size()) != 0:
		echecs += 1
		notes.append("audit sain attendu")
	var r2: Dictionary = _t_inputcheck_audit({"declarees": ["saut", "inutile"], "utilisees": ["saut"], "touches": {}})
	if not bool(r2.get("ok", false)) or int(r2.get("orphelins", []).size()) != 1:
		echecs += 1
		notes.append("orphelin attendu")
	var r3: Dictionary = _t_inputcheck_audit({"declarees": ["a", "b"], "utilisees": ["a", "b"], "touches": {"a": "X", "b": "X"}})
	if not bool(r3.get("ok", false)) or int(r3.get("doublons", []).size()) != 1:
		echecs += 1
		notes.append("doublon de touche attendu")
	var rex: Dictionary = _t_inputcheck_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: InputCheck = InputCheck.new()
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

func _t_inputcheck_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_inputcheck_import(args: Dictionary) -> Dictionary:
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

$InputCheckTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_audit_sain(): echecs += 1
	if not test_orphelin(): echecs += 1
	if not test_action_manquante(): echecs += 1
	if not test_doublon_touche(): echecs += 1
	if not test_pas_de_doublon(): echecs += 1
	if not test_audit_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[INPUTCHECKKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[INPUTCHECKKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_inputcheckkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> InputCheck:
	return InputCheck.new("user://t_inputcheckkit/etat.json", Callable())

func test_audit_sain() -> bool:
	var k: InputCheck = _k()
	var r: Dictionary = k.run({"action": "inputcheck_audit", "declarees": ["a"], "utilisees": ["a"], "touches": {"a": "X"}})
	if int(r.get("orphelins", []).size()) != 0 or int(r.get("doublons", []).size()) != 0:
		return false
	return true

func test_orphelin() -> bool:
	var k: InputCheck = _k()
	var r: Dictionary = k.run({"action": "inputcheck_audit", "declarees": ["a", "b"], "utilisees": ["a"], "touches": {}})
	if int(r.get("orphelins", []).size()) != 1:
		return false
	return true

func test_action_manquante() -> bool:
	var k: InputCheck = _k()
	var r: Dictionary = k.run({"action": "inputcheck_audit", "declarees": ["a"], "utilisees": ["a", "z"], "touches": {}})
	if not str(r.get("resultat", "")).contains("manquantes (utilisees non declarees) : 1"):
		return false
	return true

func test_doublon_touche() -> bool:
	var k: InputCheck = _k()
	var r: Dictionary = k.run({"action": "inputcheck_audit", "declarees": ["a", "b"], "utilisees": ["a", "b"], "touches": {"a": "X", "b": "X"}})
	if int(r.get("doublons", []).size()) != 1:
		return false
	return true

func test_pas_de_doublon() -> bool:
	var k: InputCheck = _k()
	var r: Dictionary = k.run({"action": "inputcheck_audit", "declarees": ["a", "b"], "utilisees": ["a", "b"], "touches": {"a": "X", "b": "Y"}})
	if int(r.get("doublons", []).size()) != 0:
		return false
	return true

func test_audit_vide() -> bool:
	var k: InputCheck = _k()
	var r: Dictionary = k.run({"action": "inputcheck_audit", "declarees": [], "utilisees": [], "touches": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_inputcheckkit/persist.json"
	var k1: InputCheck = InputCheck.new(chemin_etat, Callable())
	k1.run({"action": "inputcheck_audit", "declarees": ["a"], "utilisees": ["a"], "touches": {}})
	var k2: InputCheck = InputCheck.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: InputCheck = InputCheck.new("user://t_inputcheckkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: InputCheck = InputCheck.new("user://t_inputcheckkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "inputcheck_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: InputCheck = InputCheck.new("user://t_inputcheckkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "inputcheck_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "inputcheck_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: InputCheck = InputCheck.new("user://t_inputcheckkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "inputcheck_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "inputcheck_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/input_check.gd" $InputCheck
Write-FileUtf8 "tests/inputcheckkit_test.gd" $InputCheckTest

$AllScripts = @($InputCheck, $InputCheckTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[INPUTCHECKKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[INPUTCHECKKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[INPUTCHECKKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[INPUTCHECKKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[INPUTCHECKKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[INPUTCHECKKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[INPUTCHECKKIT] v1-2 termine : module + test + verification OK - 10 tests"
