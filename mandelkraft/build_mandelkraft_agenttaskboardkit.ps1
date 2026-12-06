# -----------------------------------------------------------
# Mandelkrafter v1-2 - monolithe agenttaskboardkit
# Module cible : addons/mandelkrafter/ai/ui/agent_taskboard.gd
# Volet 5 - 10 tests headless - self_test renforce - ascii pur
# -----------------------------------------------------------
# build_mandelkraft_agenttaskboardkit.ps1 - v1-2 - Lot 48 - volet 5
# Monolithe 475/500 agenttaskboardkit : AgentTaskBoard (EXPERIENCE DES AGENTS V2)
# tableau des taches des agents : statuts visibles, affectations, progres, plafonds d affichage, complement de agentxraykit (etat interne) par la vue d ensemble.
# TOOLs : agenttaskboard_show, agenttaskboard_export, agenttaskboard_import, aide, reset, version (6 TOOL(s))
# (v1-2) agenttaskboard_export / agenttaskboard_import : dispatch identique aux TOOLs ci-dessus (run + Dictionary).
# NOTE : dependances volets 1-4 (non requises a l execution) : swarmkit.
# BRANCHE DISPATCH (agentcorekit, a coller dans _execute_tool avant "fin") :
#   "agenttaskboard_show":
#       var tb_path: String = "res://addons/mandelkrafter/ai/ui/agent_taskboard.gd"
#       if not ResourceLoader.exists(tb_path):
#           return "ERROR: module agenttaskboardkit absent (executez build_mandelkraft_agenttaskboardkit.ps1)."
#       var tb_inst: RefCounted = load(tb_path).new()
#       var tb_res: Dictionary = tb_inst.call("run", args)
#       if not bool(tb_res.get("ok", false)):
#           return "ERROR: " + String(tb_res.get("error", ""))
#       return "OK: " + String(tb_res.get("resultat", ""))
$ErrorActionPreference = "Stop"; Set-Location -LiteralPath $PSScriptRoot; [System.IO.Directory]::SetCurrentDirectory($PSScriptRoot)
$TargetDir = "mandelkraft"; if (-not (Test-Path -LiteralPath $TargetDir)) { New-Item -ItemType Directory -Path $TargetDir | Out-Null }
Set-Location -LiteralPath $TargetDir; [System.IO.Directory]::SetCurrentDirectory((Get-Location).Path)

function Write-FileUtf8 { param([string]$Path, [string]$Content); $full = Join-Path (Get-Location).Path $Path; if (Test-Path -LiteralPath $full) { return }; $dir = Split-Path $full -Parent; if (-not (Test-Path -LiteralPath $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }; $__DirE = Split-Path -Parent $full; if ($__DirE -and -not (Test-Path -LiteralPath $__DirE)) { New-Item -ItemType Directory -Force -Path $__DirE | Out-Null }; if ($Content -and -not $Content.EndsWith("`n")) { $Content = $Content + "`n" }; [System.IO.File]::WriteAllText($full, $Content, (New-Object System.Text.UTF8Encoding($false))) }

$AgentTaskBoard = @'
# addons/mandelkrafter/ai/ui/agent_taskboard.gd - classe AgentTaskBoard - Kit 475 agenttaskboardkit - lot 48 - EXPERIENCE DES AGENTS V2 - v1-2
# tableau : taches declarees (titre, agent, statut, progres), affichage plafonne, lecture seule.
class_name AgentTaskBoard
extends RefCounted

const MARQUEUR: String = "agenttaskboardkit-v1-2"

const PLAFOND_AFFICHAGE: int = 32

var chemin_fichier: String = "user://ia/agenttaskboardkit.json"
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

func _t_agenttaskboard_show(args: Dictionary) -> Dictionary:
	## affiche le tableau : taches : [{titre, agent, statut, progres}] ; statuts : a_faire, en_cours, fait.
	var taches: Array = args.get("taches", [])
	if taches.is_empty():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "taches manquantes"}
	var compteur: Dictionary = {"a_faire": 0, "en_cours": 0, "fait": 0, "inconnu": 0}
	var lignes: Array = []
	var nb: int = 0
	for t: Dictionary in taches:
		if nb >= PLAFOND_AFFICHAGE:
			break
		nb += 1
		var titre: String = str(t.get("titre", "?"))
		var agent: String = str(t.get("agent", "-"))
		var statut: String = str(t.get("statut", "inconnu"))
		var progres: int = int(t.get("progres", 0))
		if compteur.has(statut):
			compteur[statut] = int(compteur[statut]) + 1
		else:
			compteur["inconnu"] = int(compteur["inconnu"]) + 1
		lignes.append("[" + statut + "] " + titre + " (" + agent + ") : " + str(progres) + "%")
	var res: Array = []
	res.append("taches affichees : " + str(nb) + "/" + str(PLAFOND_AFFICHAGE))
	for l: String in lignes:
		res.append(l)
	res.append("a_faire : " + str(compteur["a_faire"]) + ", en_cours : " + str(compteur["en_cours"]) + ", fait : " + str(compteur["fait"]) + ", inconnu : " + str(compteur["inconnu"]))
	dernier_rapport = "\n".join(res)
	return {"ok": true, "resultat": dernier_rapport, "error": "", "compteur": compteur}

const ACTIONS: Array = ["agenttaskboard_show", "agenttaskboard_export", "agenttaskboard_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"agenttaskboard_show": "_t_agenttaskboard_show", "agenttaskboard_export": "_t_agenttaskboard_export", "agenttaskboard_import": "_t_agenttaskboard_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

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
	return "agenttaskboardkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	dernier_rapport = ""
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("AgentTaskBoard v1-2")
	lignes.append("plafond affichage : " + str(PLAFOND_AFFICHAGE))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func self_test() -> Dictionary:
	var echecs: int = 0
	var notes: PackedStringArray = PackedStringArray()
	var r1: Dictionary = _t_agenttaskboard_show({"taches": [{"titre": "t1", "agent": "a1", "statut": "en_cours", "progres": 50}]})
	if not bool(r1.get("ok", false)) or not str(r1.get("resultat", "")).contains("[en_cours] t1 (a1) : 50%"):
		echecs += 1
		notes.append("ligne de tache attendue")
	var r2: Dictionary = _t_agenttaskboard_show({"taches": []})
	if bool(r2.get("ok", true)):
		echecs += 1
		notes.append("tableau vide accepte")
	var r3: Dictionary = _t_agenttaskboard_show({"taches": [{"titre": "x", "statut": "bizarre"}]})
	if not bool(r3.get("ok", false)) or not str(r3.get("resultat", "")).contains("inconnu : 1"):
		echecs += 1
		notes.append("statut inconnu compte attendu")
	var rex: Dictionary = _t_agenttaskboard_export({})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: AgentTaskBoard = AgentTaskBoard.new()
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

func _t_agenttaskboard_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_agenttaskboard_import(args: Dictionary) -> Dictionary:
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

$AgentTaskBoardTest = @'
extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_affichage(): echecs += 1
	if not test_statuts_comptes(): echecs += 1
	if not test_statut_inconnu(): echecs += 1
	if not test_tableau_vide(): echecs += 1
	if not test_plafond(): echecs += 1
	if not test_progres(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTTASKBOARDKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTTASKBOARDKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agenttaskboardkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentTaskBoard:
	return AgentTaskBoard.new("user://t_agenttaskboardkit/etat.json", Callable())

func test_affichage() -> bool:
	var k: AgentTaskBoard = _k()
	var r: Dictionary = k.run({"action": "agenttaskboard_show", "taches": [{"titre": "t", "agent": "a", "statut": "a_faire", "progres": 0}]})
	if not str(r.get("resultat", "")).contains("[a_faire] t (a) : 0%"):
		return false
	return true

func test_statuts_comptes() -> bool:
	var k: AgentTaskBoard = _k()
	var r: Dictionary = k.run({"action": "agenttaskboard_show", "taches": [{"titre": "1", "statut": "fait"}, {"titre": "2", "statut": "fait"}, {"titre": "3", "statut": "en_cours"}]})
	var c: Dictionary = r.get("compteur", {})
	if int(c.get("fait", 0)) != 2 or int(c.get("en_cours", 0)) != 1:
		return false
	return true

func test_statut_inconnu() -> bool:
	var k: AgentTaskBoard = _k()
	var r: Dictionary = k.run({"action": "agenttaskboard_show", "taches": [{"titre": "x", "statut": "zzz"}]})
	if not str(r.get("resultat", "")).contains("inconnu : 1"):
		return false
	return true

func test_tableau_vide() -> bool:
	var k: AgentTaskBoard = _k()
	var r: Dictionary = k.run({"action": "agenttaskboard_show", "taches": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_plafond() -> bool:
	var k: AgentTaskBoard = _k()
	var taches: Array = []
	for i: int in range(50):
		taches.append({"titre": "t" + str(i), "statut": "a_faire"})
	var r: Dictionary = k.run({"action": "agenttaskboard_show", "taches": taches})
	if not str(r.get("resultat", "")).contains("taches affichees : " + str(AgentTaskBoard.PLAFOND_AFFICHAGE) + "/"):
		return false
	return true

func test_progres() -> bool:
	var k: AgentTaskBoard = _k()
	var r: Dictionary = k.run({"action": "agenttaskboard_show", "taches": [{"titre": "t", "statut": "en_cours", "progres": 75}]})
	if not str(r.get("resultat", "")).contains(": 75%"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agenttaskboardkit/persist.json"
	var k1: AgentTaskBoard = AgentTaskBoard.new(chemin_etat, Callable())
	k1.run({"action": "agenttaskboard_show", "taches": [{"titre": "t", "statut": "fait"}]})
	var k2: AgentTaskBoard = AgentTaskBoard.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: AgentTaskBoard = AgentTaskBoard.new("user://t_agenttaskboardkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentTaskBoard = AgentTaskBoard.new("user://t_agenttaskboardkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agenttaskboard_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: AgentTaskBoard = AgentTaskBoard.new("user://t_agenttaskboardkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agenttaskboard_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agenttaskboard_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentTaskBoard = AgentTaskBoard.new("user://t_agenttaskboardkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agenttaskboard_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agenttaskboard_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
'@

Write-FileUtf8 "addons/mandelkrafter/ai/ui/agent_taskboard.gd" $AgentTaskBoard
Write-FileUtf8 "tests/agenttaskboardkit_test.gd" $AgentTaskBoardTest

$AllScripts = @($AgentTaskBoard, $AgentTaskBoardTest); $problemes = 0
foreach ($s in $AllScripts) { foreach ($c in $s.ToCharArray()) { if ([int]$c -gt 127) { $problemes++; Write-Host "[AGENTTASKBOARDKIT] err ascii" } }; if ($s -match ':=') { $problemes++; Write-Host "[AGENTTASKBOARDKIT] err walrus" }; $oa = ([regex]::Matches($s, '\{')).Count; $fa = ([regex]::Matches($s, '\}')).Count; if ($oa -ne $fa) { $problemes++; Write-Host "[AGENTTASKBOARDKIT] err accolades ($oa / $fa)" }; $ob = ([regex]::Matches($s, '\(')).Count; $fb = ([regex]::Matches($s, '\)')).Count; if ($ob -ne $fb) { $problemes++; Write-Host "[AGENTTASKBOARDKIT] err parentheses ($ob / $fb)" }; $oc = ([regex]::Matches($s, '\[')).Count; $fc = ([regex]::Matches($s, '\]')).Count; if ($oc -ne $fc) { $problemes++; Write-Host "[AGENTTASKBOARDKIT] err crochets ($oc / $fc)" } }
if ($problemes -gt 0) { Write-Host "[AGENTTASKBOARDKIT] v1-2 : $problemes probleme(s), livraison refusee"; exit 1 }
Write-Host "[AGENTTASKBOARDKIT] v1-2 termine : module + test + verification OK - 10 tests"
