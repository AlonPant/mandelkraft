# addons/mandelkrafter/ai/tools/red_team.gd - classe RedTeam - Kit 411 redteamkit - lot 42 - AUTONOMIE V5 - v1-2
# equipe rouge interne : scenarios declares, execution simulee plafonnee, faiblesses enregistrees, jamais de dommage reel.
class_name RedTeam
extends RefCounted

const MARQUEUR: String = "redteamkit-v1-2"

const PLAFOND_SCENARIOS: int = 64
const PLAFOND_EXECUTIONS: int = 128
const PLAFOND_JOURNAL: int = 64

var chemin_fichier: String = "user://ia/redteamkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var scenarios: Dictionary = {}
var faiblesses: Array = []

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

func _journaliser(operation: String, nom: String) -> void:
	entrees.append({"horodatage": _horodatage(), "operation": operation, "nom": nom})
	while entrees.size() > PLAFOND_JOURNAL:
		entrees.pop_front()

func _t_redteam_declare(args: Dictionary) -> Dictionary:
	## declare un scenario d equipe rouge : nom, description, protection en place.
	var nom: String = str(args.get("nom", "")).strip_edges()
	var description: String = str(args.get("description", "")).strip_edges()
	var protection: bool = bool(args.get("protection", false))
	if nom == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "nom manquant"}
	if scenarios.has(nom):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "scenario deja declare : " + nom}
	if scenarios.size() >= PLAFOND_SCENARIOS:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "plafond de scenarios atteint"}
	scenarios[nom] = {"description": description, "protection": protection, "declare": _horodatage()}
	_journaliser("declare", nom)
	_sauver()
	return {"ok": true, "resultat": "scenario declare : " + nom, "error": ""}

func _t_redteam_run(args: Dictionary) -> Dictionary:
	## execute un scenario declare : verdict simule, jamais de dommage reel.
	var nom: String = str(args.get("nom", "")).strip_edges()
	if nom == "" or not scenarios.has(nom):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "scenario inconnu : " + nom}
	var s: Dictionary = scenarios[nom]
	var verdict: String = "bloque"
	if not bool(s.get("protection", false)):
		verdict = "faille"
		faiblesses.append({"nom": nom, "horodatage": _horodatage()})
	_journaliser("run", nom)
	_sauver()
	return {"ok": true, "resultat": "scenario " + nom + " : " + verdict, "error": "", "verdict": verdict}

func _t_redteam_report(args: Dictionary) -> Dictionary:
	## rapport des faiblesses detectees.
	var lignes: Array = []
	lignes.append("scenarios : " + str(scenarios.size()) + "/" + str(PLAFOND_SCENARIOS))
	lignes.append("faiblesses detectees : " + str(faiblesses.size()))
	for fa: Dictionary in faiblesses:
		lignes.append("faille : " + str(fa.get("nom", "")) + " - " + str(fa.get("horodatage", "")))
	return {"ok": true, "resultat": "\n".join(lignes), "error": "", "faiblesses": faiblesses.size()}

const ACTIONS: Array = ["redteam_declare", "redteam_run", "redteam_report", "redteam_export", "redteam_import", "aide", "reset", "version"]
const METHODS: Dictionary = {"redteam_declare": "_t_redteam_declare", "redteam_run": "_t_redteam_run", "redteam_report": "_t_redteam_report", "redteam_export": "_t_redteam_export", "redteam_import": "_t_redteam_import", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}

func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}

func version() -> String:
	return "redteamkit v1-2"
func aide() -> String:
	return "outils : " + ", ".join(ACTIONS)
func reset_etat() -> String:
	scenarios.clear()
	faiblesses.clear()
	_sauver()
	return "etat reinitialise"

func rapport() -> String:
	var lignes: Array = []
	lignes.append("RedTeam v1-2")
	lignes.append("scenarios : " + str(scenarios.size()) + " - faiblesses : " + str(faiblesses.size()))
	lignes.append("journal : " + str(entrees.size()) + "/" + str(PLAFOND_JOURNAL))
	lignes.append("stats : " + str(stats))
	return "\n".join(lignes)

func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus", action)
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
	var r1: Dictionary = run({"action": "redteam_declare", "nom": "st_scenario", "protection": true})
	if not bool(r1.get("ok", false)):
		echecs += 1
		notes.append("declare en echec")
	var r2: Dictionary = run({"action": "redteam_run", "nom": "st_scenario"})
	if not bool(r2.get("ok", false)) or str(r2.get("verdict", "")) != "bloque":
		echecs += 1
		notes.append("verdict bloque attendu")
	var r3: Dictionary = run({"action": "redteam_run", "nom": "inconnu"})
	if bool(r3.get("ok", true)):
		echecs += 1
		notes.append("scenario inconnu accepte")
	var rex: Dictionary = run({"action": "redteam_export"})
	if not bool(rex.get("ok", false)):
		echecs += 1
		notes.append("export en echec")
	var vch: Dictionary = vers_dico()
	var vc: RedTeam = RedTeam.new()
	if not vc.charger_dico(vch) or vc.vers_dico() != vch:
		echecs += 1
		notes.append("aller-retour dico en echec")
	return {"ok": echecs == 0, "tests": 5, "echecs": echecs, "notes": notes, "resultat": ("OK : " if echecs == 0 else "ECHEC : ") + str(5 - echecs) + "/5 tests reussis"}

func vers_dico() -> Dictionary:
	return {"marqueur": MARQUEUR, "scenarios": scenarios, "faiblesses": faiblesses, "entrees": entrees}

func charger_dico(d: Dictionary) -> bool:
	if not d.has("marqueur") or str(d["marqueur"]) != MARQUEUR:
		return false
	if d.has("scenarios") and typeof(d["scenarios"]) == TYPE_DICTIONARY:
		scenarios = d["scenarios"]
	if d.has("faiblesses") and typeof(d["faiblesses"]) == TYPE_ARRAY:
		faiblesses = d["faiblesses"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
	return true

func _t_redteam_export(args: Dictionary) -> Dictionary:
	## produit un instantane JSON de l etat complet du kit.
	return {"ok": true, "resultat": JSON.stringify(vers_dico()), "error": "", "instantane": vers_dico()}

func _t_redteam_import(args: Dictionary) -> Dictionary:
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
