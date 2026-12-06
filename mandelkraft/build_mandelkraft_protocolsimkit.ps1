# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe protocolsimkit
# Module cible : addons/mandelkrafter/ai/tools/protocol_sim.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_protocolsimkit.ps1 - v1-2 - Lot 44 - volet 5
# Monolithe 436/500 protocolsimkit : ProtocolSim (PROTOCOLE ET OUTILS V2)
# simulateur de session complete : client factice qui joue le protocole de bout en bout (connexion, TOOLs, verdicts, arret), scenarios declares, rapport de conformite.
# TOOLs : protocolsim_run, protocolsim_export, protocolsim_import, aide, reset, version (6 TOOL(s))
# (v1-2) protocolsim_export / protocolsim_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : netmockkit, evalsuitekit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "protocolsim_run":
#       var ps_path: String = "res://addons/mandelkrafter/ai/tools/protocol_sim.gd"
#       if not ResourceLoader.exists(ps_path):
#           return "ERROR: module protocolsimkit absent (executez build_mandelkraft_protocolsimkit.ps1)."
#       var ps_inst: RefCounted = load(ps_path).new()
#       var ps_res: Dictionary = ps_inst.call("run", args)
#       if not bool(ps_res.get("ok", false)):
#           return "ERROR: " + String(ps_res.get("error", ""))
#       return "OK: " + String(ps_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$ProtocolSim = @'
# addons/mandelkrafter/ai/tools/protocol_sim.gd - classe ProtocolSim - Kit 436 protocolsimkit - lot 44 - PROTOCOLE ET OUTILS V2 - v1-2
# simulation de session : scenarios declares, etapes joue, conformite du protocole.
class_name ProtocolSim
extends RefCounted

const MARQUEUR: String = "protocolsimkit-v1-2"

const PLAFOND_SCENARIOS: int = 32
const ETAPES_VALIDES: Array = ["connexion", "tool", "verdict", "arret"]

var chemin_fichier: String = "user://ia/protocolsimkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var scenarios: Dictionary = {}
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

func _t_protocolsim_run(args: Dictionary) -> Dictionary:
	## joue un scenario declare : liste d etapes (type + nom), verifie la conformite du protocole.
	var nom: String = str(args.get("scenario", "")).strip_edges()
	if nom == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "scenario manquant"}
	var etapes: Array = scenarios.get(nom, [])
	if etapes.is_empty() and args.has("etapes"):
		etapes = args.get("etapes", [])
		if scenarios.size() >= PLAFOND_SCENARIOS:
			return {"ok": false, "resultat": "", "error": "plafond scenarios atteint"}
		scenarios[nom] = etapes
		_sauver()
	if etapes.is_empty():
		return {"ok": false, "resultat": "", "error": "scenario inconnu et sans etapes : " + nom}
	if not bool(_connexion_premiere(etapes)):
		return {"ok": false, "resultat": "", "error": "conformite : la session doit commencer par connexion"}
	if not bool(_arret_dernier(etapes)):
		return {"ok": false, "resultat": "", "error": "conformite : la session doit finir par arret"}
	var lignes: Array = []
	var conforme: bool = true
	for i: int in range(etapes.size()):
		var etape: Dictionary = etapes[i]
		var type: String = str(etape.get("type", ""))
		var valide: bool = ETAPES_VALIDES.has(type)
		if not valide:
			conforme = false
		lignes.append(str(i + 1) + ". " + type + " " + str(etape.get("nom", "")) + " : " + ("ok" if valide else "type inconnu"))
	var verdict: String = "conforme" if conforme else "non conforme"
	dernier_rapport = "session " + nom + " : " + verdict + " (" + str(etapes.size()) + " etapes)"
	lignes.append(verdict)
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "conforme": conforme}

func _connexion_premiere(etapes: Array) -> bool:
	if etapes.is_empty():
		return false
	return str(etapes[0].get("type", "")) == "connexion"

func _arret_dernier(etapes: Array) -> bool:
	if etapes.is_empty():
		return false
	return str(etapes[etapes.size() - 1].get("type", "")) == "arret"

const ACTIONS: Array = ["protocolsim_run", "protocolsim_export", "protocolsim_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"protocolsim_run": "_t_protocolsim_run", "protocolsim_export": "_t_protocolsim_export", "protocolsim_import": "_t_protocolsim_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "protocolsimkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	scenarios.clear()
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("ProtocolSim v1-2")
	lignes.append("scenarios : " + str(scenarios.size()) + "/" + str(PLAFOND_SCENARIOS))
	lignes.append("dernier rapport : " + dernier_rapport)
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_protocolsim_run({"scenario": "base", "etapes": [{"type": "connexion", "nom": "c1"}, {"type": "tool", "nom": "aide"}, {"type": "verdict", "nom": "v1"}, {"type": "arret", "nom": "a1"}]})
	if not bool(r1.get("ok", false)) or not bool(r1.get("conforme", false)):
		echecs += 1
		notes.append("scenario conforme attendu")
	var r2: Dictionary = _t_protocolsim_run({"scenario": "mauvais", "etapes": [{"type": "tool", "nom": "aide"}]})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("session sans connexion acceptee")
	var r3: Dictionary = _t_protocolsim_run({"scenario": ""})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("scenario vide accepte")
	var rex: Dictionary = _t_protocolsim_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: ProtocolSim = ProtocolSim.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "scenarios": scenarios, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("scenarios") and typeof(d["scenarios"]) == TYPE_DICTIONARY:
		scenarios = d["scenarios"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_protocolsim_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_protocolsim_import(args: Dictionary) -> Dictionary:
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

$ProtocolSimTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_session_conforme(): echecs += 1
	if not test_sans_connexion(): echecs += 1
	if not test_sans_arret(): echecs += 1
	if not test_type_inconnu(): echecs += 1
	if not test_scenario_reutilise(): echecs += 1
	if not test_scenario_inconnu(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[PROTOCOLSIMKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[PROTOCOLSIMKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_protocolsimkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ProtocolSim:
	return ProtocolSim.new("user://t_protocolsimkit/etat.json", Callable())

func test_session_conforme() -> bool:
	var k: ProtocolSim = _k()
	var r: Dictionary = k.run({"action": "protocolsim_run", "scenario": "s", "etapes": [{"type": "connexion", "nom": "c"}, {"type": "tool", "nom": "aide"}, {"type": "verdict", "nom": "v"}, {"type": "arret", "nom": "a"}]})
	if not bool(r.get("conforme", false)):
		return false
	return true

func test_sans_connexion() -> bool:
	var k: ProtocolSim = _k()
	var r: Dictionary = k.run({"action": "protocolsim_run", "scenario": "s", "etapes": [{"type": "tool", "nom": "aide"}, {"type": "arret", "nom": "a"}]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_sans_arret() -> bool:
	var k: ProtocolSim = _k()
	var r: Dictionary = k.run({"action": "protocolsim_run", "scenario": "s", "etapes": [{"type": "connexion", "nom": "c"}, {"type": "tool", "nom": "aide"}]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_type_inconnu() -> bool:
	var k: ProtocolSim = _k()
	var r: Dictionary = k.run({"action": "protocolsim_run", "scenario": "s", "etapes": [{"type": "connexion", "nom": "c"}, {"type": "musique", "nom": "x"}, {"type": "arret", "nom": "a"}]})
	if not bool(r.get("ok", false)) or bool(r.get("conforme", true)):
		return false
	return true

func test_scenario_reutilise() -> bool:
	var k: ProtocolSim = _k()
	k.run({"action": "protocolsim_run", "scenario": "s", "etapes": [{"type": "connexion", "nom": "c"}, {"type": "arret", "nom": "a"}]})
	var r: Dictionary = k.run({"action": "protocolsim_run", "scenario": "s"})
	if not bool(r.get("ok", false)) or not bool(r.get("conforme", false)):
		return false
	return true

func test_scenario_inconnu() -> bool:
	var k: ProtocolSim = _k()
	var r: Dictionary = k.run({"action": "protocolsim_run", "scenario": "fantome"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_protocolsimkit/persist.json"
	var k1: ProtocolSim = ProtocolSim.new(chemin_etat, Callable())
	k1.run({"action": "protocolsim_run", "scenario": "p", "etapes": [{"type": "connexion", "nom": "c"}, {"type": "arret", "nom": "a"}]})
	var k2: ProtocolSim = ProtocolSim.new(chemin_etat, Callable())
	if not k2.scenarios.has("p"):
		return false
	return true

func test_self_test() -> bool:
	var k: ProtocolSim = ProtocolSim.new("user://t_protocolsimkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ProtocolSim = ProtocolSim.new("user://t_protocolsimkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "protocolsim_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ProtocolSim = ProtocolSim.new("user://t_protocolsimkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "protocolsim_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "protocolsim_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ProtocolSim = ProtocolSim.new("user://t_protocolsimkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "protocolsim_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "protocolsim_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/tools/protocol_sim.gd" $ProtocolSim
Write-FileUtf8 "tests/protocolsimkit_test.gd" $ProtocolSimTest

$AllScripts = @($ProtocolSim, $ProtocolSimTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[PROTOCOLSIMKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[PROTOCOLSIMKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[PROTOCOLSIMKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[PROTOCOLSIMKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[PROTOCOLSIMKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[PROTOCOLSIMKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[PROTOCOLSIMKIT] v1-2 termine : module + test + verification OK - 10 tests"
