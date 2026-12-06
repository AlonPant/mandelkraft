# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe autoloadorderkit
# Module cible : addons/mandelkrafter/ai/tools/autoload_order.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_autoloadorderkit.ps1 - v1-2 - Lot 47 - volet 5
# Monolithe 464/500 autoloadorderkit : AutoloadOrder (GODOT SPECIFIQUE V2)
# ordre des autoloads : dependances declarees entre autoloads, ordre reel, incoherences detectees, rapport, lecture seule.
# TOOLs : autoloadorder_check, autoloadorder_export, autoloadorder_import, aide, reset, version (6 TOOL(s))
# (v1-2) autoloadorder_export / autoloadorder_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : tomlkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "autoloadorder_check":
#       var ao_path: String = "res://addons/mandelkrafter/ai/tools/autoload_order.gd"
#       if not ResourceLoader.exists(ao_path):
#           return "ERROR: module autoloadorderkit absent (executez build_mandelkraft_autoloadorderkit.ps1)."
#       var ao_inst: RefCounted = load(ao_path).new()
#       var ao_res: Dictionary = ao_inst.call("run", args)
#       if not bool(ao_res.get("ok", false)):
#           return "ERROR: " + String(ao_res.get("error", ""))
#       return "OK: " + String(ao_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$AutoloadOrder = @'
# addons/mandelkrafter/ai/tools/autoload_order.gd - classe AutoloadOrder - Kit 464 autoloadorderkit - lot 47 - GODOT SPECIFIQUE V2 - v1-2
# autoloads : ordre reel declare, dependances declarees, incoherences (dep charge apres son dependent), lecture seule.
class_name AutoloadOrder
extends RefCounted

const MARQUEUR: String = "autoloadorderkit-v1-2"

const PLAFOND_AUTOLOADS: int = 64

var chemin_fichier: String = "user://ia/autoloadorderkit.json"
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

func _t_autoloadorder_check(args: Dictionary) -> Dictionary:
	## verifie l ordre : ordre : [autoloads dans l ordre reel] ; dependances : {autoload: [dont il depend]}.
	var ordre: Array = args.get("ordre", [])
	var dependances: Dictionary = args.get("dependances", {})
	if ordre.is_empty() or dependances.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "ordre et dependances requis"}
	var position: Dictionary = {}
	var i: int = 0
	for a: String in ordre:
		position[a] = i
		i += 1
	var incoherences: Array = []
	for a: String in dependances:
		if not position.has(a):
			continue
		for dep: String in dependances[a]:
			if not position.has(dep):
				incoherences.append(a + " depend de " + dep + " qui n est pas un autoload")
			elif int(position[dep]) > int(position[a]):
				incoherences.append(a + " charge avant sa dependance " + dep)
	var lignes: Array = []
	lignes.append("autoloads : " + str(ordre.size()) + "/" + str(PLAFOND_AUTOLOADS))
	lignes.append("ordre : " + ", ".join(ordre))
	lignes.append("incoherences : " + str(incoherences.size()))
	for inc: String in incoherences:
		lignes.append(inc)
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "incoherences": incoherences}

const ACTIONS: Array = ["autoloadorder_check", "autoloadorder_export", "autoloadorder_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"autoloadorder_check": "_t_autoloadorder_check", "autoloadorder_export": "_t_autoloadorder_export", "autoloadorder_import": "_t_autoloadorder_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "autoloadorderkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("AutoloadOrder v1-2")
	lignes.append("plafond autoloads : " + str(PLAFOND_AUTOLOADS))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_autoloadorder_check({"ordre": ["dep", "app"], "dependances": {"app": ["dep"]}})
	if not bool(r1.get("ok", false)) or int(r1.get("incoherences", []).size()) != 0:
		echecs += 1
		notes.append("ordre coherent attendu")
	var r2: Dictionary = _t_autoloadorder_check({"ordre": ["app", "dep"], "dependances": {"app": ["dep"]}})
	if not bool(r2.get("ok", false)) or int(r2.get("incoherences", []).size()) != 1:
		echecs += 1
		notes.append("incoherence attendue")
	var r3: Dictionary = _t_autoloadorder_check({"ordre": [], "dependances": {}})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("check vide accepte")
	var rex: Dictionary = _t_autoloadorder_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: AutoloadOrder = AutoloadOrder.new()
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

func _t_autoloadorder_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_autoloadorder_import(args: Dictionary) -> Dictionary:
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

$AutoloadOrderTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_ordre_coherent(): echecs += 1
	if not test_ordre_incoherent(): echecs += 1
	if not test_dependance_absente(): echecs += 1
	if not test_sans_dependances(): echecs += 1
	if not test_check_vide(): echecs += 1
	if not test_ordre_affiche(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AUTOLOADORDERKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AUTOLOADORDERKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_autoloadorderkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AutoloadOrder:
	return AutoloadOrder.new("user://t_autoloadorderkit/etat.json", Callable())

func test_ordre_coherent() -> bool:
	var k: AutoloadOrder = _k()
	var r: Dictionary = k.run({"action": "autoloadorder_check", "ordre": ["a", "b"], "dependances": {"b": ["a"]}})
	if int(r.get("incoherences", []).size()) != 0:
		return false
	return true

func test_ordre_incoherent() -> bool:
	var k: AutoloadOrder = _k()
	var r: Dictionary = k.run({"action": "autoloadorder_check", "ordre": ["b", "a"], "dependances": {"b": ["a"]}})
	if int(r.get("incoherences", []).size()) != 1:
		return false
	return true

func test_dependance_absente() -> bool:
	var k: AutoloadOrder = _k()
	var r: Dictionary = k.run({"action": "autoloadorder_check", "ordre": ["a"], "dependances": {"a": ["fantome"]}})
	if not str(r.get("resultat", "")).contains("n est pas un autoload"):
		return false
	return true

func test_sans_dependances() -> bool:
	var k: AutoloadOrder = _k()
	var r: Dictionary = k.run({"action": "autoloadorder_check", "ordre": ["a", "b"], "dependances": {"a": [], "b": []}})
	if int(r.get("incoherences", []).size()) != 0:
		return false
	return true

func test_check_vide() -> bool:
	var k: AutoloadOrder = _k()
	var r: Dictionary = k.run({"action": "autoloadorder_check", "ordre": [], "dependances": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_ordre_affiche() -> bool:
	var k: AutoloadOrder = _k()
	var r: Dictionary = k.run({"action": "autoloadorder_check", "ordre": ["a", "b"], "dependances": {"b": ["a"]}})
	if not str(r.get("resultat", "")).contains("ordre : a, b"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_autoloadorderkit/persist.json"
	var k1: AutoloadOrder = AutoloadOrder.new(chemin_etat, Callable())
	k1.run({"action": "autoloadorder_check", "ordre": ["a"], "dependances": {"a": []}})
	var k2: AutoloadOrder = AutoloadOrder.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: AutoloadOrder = AutoloadOrder.new("user://t_autoloadorderkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AutoloadOrder = AutoloadOrder.new("user://t_autoloadorderkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "autoloadorder_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: AutoloadOrder = AutoloadOrder.new("user://t_autoloadorderkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "autoloadorder_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "autoloadorder_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AutoloadOrder = AutoloadOrder.new("user://t_autoloadorderkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "autoloadorder_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "autoloadorder_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/autoload_order.gd" $AutoloadOrder
Write-FileUtf8 "tests/autoloadorderkit_test.gd" $AutoloadOrderTest

$AllScripts = @($AutoloadOrder, $AutoloadOrderTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[AUTOLOADORDERKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[AUTOLOADORDERKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[AUTOLOADORDERKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[AUTOLOADORDERKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[AUTOLOADORDERKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[AUTOLOADORDERKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[AUTOLOADORDERKIT] v1-2 termine : module + test + verification OK - 10 tests"
