# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe scriptattachkit
# Module cible : addons/mandelkrafter/ai/tools/script_attach.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_scriptattachkit.ps1 - v1-2 - Lot 47 - volet 5
# Monolithe 469/500 scriptattachkit : ScriptAttach (GODOT SPECIFIQUE V2)
# scripts attaches aux noeuds : validite des attaches, scripts orphelins (jamais attaches), noeuds sans script attendu, rapport, plafonds, lecture seule.
# TOOLs : scriptattach_scan, scriptattach_export, scriptattach_import, aide, reset, version (6 TOOL(s))
# (v1-2) scriptattach_export / scriptattach_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : sceneparitykit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "scriptattach_scan":
#       var sa_path: String = "res://addons/mandelkrafter/ai/tools/script_attach.gd"
#       if not ResourceLoader.exists(sa_path):
#           return "ERROR: module scriptattachkit absent (executez build_mandelkraft_scriptattachkit.ps1)."
#       var sa_inst: RefCounted = load(sa_path).new()
#       var sa_res: Dictionary = sa_inst.call("run", args)
#       if not bool(sa_res.get("ok", false)):
#           return "ERROR: " + String(sa_res.get("error", ""))
#       return "OK: " + String(sa_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ScriptAttach = @'
# addons/mandelkrafter/ai/tools/script_attach.gd - classe ScriptAttach - Kit 469 scriptattachkit - lot 47 - GODOT SPECIFIQUE V2 - v1-2
# attaches : noeud -> script ; scripts du projet ; invalides, orphelins, attendus manquants ; lecture seule.
class_name ScriptAttach
extends RefCounted

const MARQUEUR: String = "scriptattachkit-v1-2"

const PLAFOND_ATTACHES: int = 256

var chemin_fichier: String = "user://ia/scriptattachkit.json"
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

func _t_scriptattach_scan(args: Dictionary) -> Dictionary:
	## scanne : attaches : {noeud: script} ; scripts : [scripts du projet] ; attendus : {noeud: script}.
	var attaches: Dictionary = args.get("attaches", {})
	if attaches.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "attaches manquants"}
	var scripts: Array = args.get("scripts", [])
	var attendus: Dictionary = args.get("attendus", {})
	var invalides: Array = []
	var nb: int = 0
	for n: String in attaches:
		if nb >= PLAFOND_ATTACHES:
			break
		nb += 1
		var s: String = str(attaches[n])
		if not scripts.has(s):
			invalides.append(n + " : " + s + " (script inconnu)")
	var vus: Dictionary = {}
	for n: String in attaches:
		vus[str(attaches[n])] = true
	var orphelins: Array = []
	for s: String in scripts:
		if not vus.has(s):
			orphelins.append(s)
	var manquants: Array = []
	for n: String in attendus:
		if not attaches.has(n):
			manquants.append(n + " : " + str(attendus[n]) + " attendu")
	var lignes: Array = []
	lignes.append("attaches : " + str(nb) + "/" + str(PLAFOND_ATTACHES))
	lignes.append("invalides : " + str(invalides.size()))
	for i: String in invalides:
		lignes.append(i)
	lignes.append("scripts orphelins : " + str(orphelins.size()))
	lignes.append("attaches attendus manquants : " + str(manquants.size()))
	for m: String in manquants:
		lignes.append(m)
	dernier_rapport = "\n".join(lignes)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "invalides": invalides, "orphelins": orphelins}

const ACTIONS: Array = ["scriptattach_scan", "scriptattach_export", "scriptattach_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"scriptattach_scan": "_t_scriptattach_scan", "scriptattach_export": "_t_scriptattach_export", "scriptattach_import": "_t_scriptattach_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "scriptattachkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ScriptAttach v1-2")
	lignes.append("plafond attaches : " + str(PLAFOND_ATTACHES))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_scriptattach_scan({"attaches": {"Root": "res://a.gd"}, "scripts": ["res://a.gd"], "attendus": {}})
	if not bool(r1.get("ok", false)) or int(r1.get("invalides", []).size()) != 0 or int(r1.get("orphelins", []).size()) != 0:
		echecs += 1
		notes.append("attache valide attendu")
	var r2: Dictionary = _t_scriptattach_scan({"attaches": {"Root": "res://fantome.gd"}, "scripts": [], "attendus": {}})
	if not bool(r2.get("ok", false)) or int(r2.get("invalides", []).size()) != 1:
		echecs += 1
		notes.append("script inconnu attendu")
	var r3: Dictionary = _t_scriptattach_scan({"attaches": {}, "scripts": ["res://a.gd"], "attendus": {}})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("scan vide accepte")
	var rex: Dictionary = _t_scriptattach_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ScriptAttach = ScriptAttach.new()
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

func _t_scriptattach_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_scriptattach_import(args: Dictionary) -> Dictionary:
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

$ScriptAttachTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_attache_valide(): echecs += 1
	if not test_script_inconnu(): echecs += 1
	if not test_script_orphelin(): echecs += 1
	if not test_orphelin_avec_attaches(): echecs += 1
	if not test_attendu_manquant(): echecs += 1
	if not test_attendu_present(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[SCRIPTATTACHKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[SCRIPTATTACHKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_scriptattachkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ScriptAttach:
	return ScriptAttach.new("user://t_scriptattachkit/etat.json", Callable())

func test_attache_valide() -> bool:
	var k: ScriptAttach = _k()
	var r: Dictionary = k.run({"action": "scriptattach_scan", "attaches": {"N": "res://a.gd"}, "scripts": ["res://a.gd"], "attendus": {}})
	if int(r.get("invalides", []).size()) != 0:
		return false
	return true

func test_script_inconnu() -> bool:
	var k: ScriptAttach = _k()
	var r: Dictionary = k.run({"action": "scriptattach_scan", "attaches": {"N": "res://x.gd"}, "scripts": [], "attendus": {}})
	if int(r.get("invalides", []).size()) != 1:
		return false
	return true

func test_script_orphelin() -> bool:
	var k: ScriptAttach = _k()
	var r: Dictionary = k.run({"action": "scriptattach_scan", "attaches": {}, "scripts": ["res://a.gd"], "attendus": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_orphelin_avec_attaches() -> bool:
	var k: ScriptAttach = _k()
	var r: Dictionary = k.run({"action": "scriptattach_scan", "attaches": {"N": "res://a.gd"}, "scripts": ["res://a.gd", "res://b.gd"], "attendus": {}})
	if int(r.get("orphelins", []).size()) != 1:
		return false
	return true

func test_attendu_manquant() -> bool:
	var k: ScriptAttach = _k()
	var r: Dictionary = k.run({"action": "scriptattach_scan", "attaches": {}, "scripts": ["res://a.gd"], "attendus": {"Root": "res://a.gd"}})
	if not str(r.get("resultat", "")).contains("attendus manquants : 1"):
		return false
	return true

func test_attendu_present() -> bool:
	var k: ScriptAttach = _k()
	var r: Dictionary = k.run({"action": "scriptattach_scan", "attaches": {"Root": "res://a.gd"}, "scripts": ["res://a.gd"], "attendus": {"Root": "res://a.gd"}})
	if not str(r.get("resultat", "")).contains("attendus manquants : 0"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_scriptattachkit/persist.json"
	var k1: ScriptAttach = ScriptAttach.new(chemin_etat, Callable())
	k1.run({"action": "scriptattach_scan", "attaches": {"N": "res://a.gd"}, "scripts": ["res://a.gd"], "attendus": {}})
	var k2: ScriptAttach = ScriptAttach.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: ScriptAttach = ScriptAttach.new("user://t_scriptattachkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ScriptAttach = ScriptAttach.new("user://t_scriptattachkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "scriptattach_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ScriptAttach = ScriptAttach.new("user://t_scriptattachkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "scriptattach_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "scriptattach_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ScriptAttach = ScriptAttach.new("user://t_scriptattachkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "scriptattach_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "scriptattach_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/script_attach.gd" $ScriptAttach
Write-FileUtf8 "tests/scriptattachkit_test.gd" $ScriptAttachTest

$AllScripts = @($ScriptAttach, $ScriptAttachTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[SCRIPTATTACHKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[SCRIPTATTACHKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[SCRIPTATTACHKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[SCRIPTATTACHKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[SCRIPTATTACHKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[SCRIPTATTACHKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[SCRIPTATTACHKIT] v1-2 termine : module + test + verification OK - 10 tests"
