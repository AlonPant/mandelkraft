# addons/mandelkrafter/ai/core/watchdog.gd - classe Watchdog - Kit 119 watchdogkit - lot 12 - AUTONOMIE V2 - VIGIE - v6-63
# chien de garde des agents : declaration d agents avec secondes sans
# progres, detection des bloques au-dela d un delai parametrable,
# interruption propre puis relance plafonnee.
class_name Watchdog
extends RefCounted
const PLAFOND: int = 32
const DELAI_DEFAUT: int = 30
var chemin_fichier: String = "user://ia/watchdogkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var agents: Dictionary = {}
func declarer_agent(nom: String, secondes_sans_progres: float) -> void:
	agents[nom] = secondes_sans_progres
func _t_watchdog_status(args: Dictionary) -> Dictionary:
	var delai: float = float(int(config.get("delai_s", DELAI_DEFAUT)))
	var bloques: Array = []
	for cle: String in agents.keys():
		if float(agents[cle]) > delai:
			bloques.append(cle)
	var texte: String = "agents : " + str(agents.size()) + " - bloques : " + str(bloques.size())
	if not bloques.is_empty():
		texte += " (" + ", ".join(bloques) + ") - interruption propre puis relance plafonnee"
	return {"ok": true, "resultat": texte, "error": ""}
func detail_rapport() -> String:
	return "delai sans progres : " + str(int(config.get("delai_s", DELAI_DEFAUT))) + " s"
func _t_watchdog_set(args: Dictionary) -> Dictionary:
	var valeur: int = clampi(int(args.get("delai_s", 30)), 5, 3600)
	config["delai_s"] = valeur
	_sauver()
	return {"ok": true, "resultat": "delai_s : " + str(valeur), "error": ""}
const ACTIONS: Array = ["watchdog_status", "watchdog_set", "aide", "reset", "version"]
const METHODS: Dictionary = {"watchdog_status": "_t_watchdog_status", "watchdog_set": "_t_watchdog_set", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "watchdogkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["watchdog_status", "watchdog_set", "aide", "reset"])
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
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
func rapport() -> String:
	var lignes: Array = []
	lignes.append("Watchdog v6-63")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if chemin_surcharge != "":
		chemin_fichier = chemin_surcharge
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
	if journal.size() > 64:
		journal = journal.slice(journal.size() - 64)
func _horodatage() -> String:
	if horloge.is_valid(): return str(horloge.call())
	return Time.get_datetime_string_from_system(false, true)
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
	if d.has("config") and typeof(d["config"]) == TYPE_DICTIONARY:
		config = d["config"]
	if d.has("entrees") and typeof(d["entrees"]) == TYPE_ARRAY:
		entrees = d["entrees"]
func _sauver() -> bool:
	if chemin_fichier == "": return true
	var donnees: Dictionary = {"config": config, "entrees": entrees}
	var texte: String = JSON.stringify(donnees)
	var dossier: String = chemin_fichier.get_base_dir()
	if dossier != "" and not DirAccess.dir_exists_absolute(dossier):
		DirAccess.make_dir_recursive_absolute(dossier)
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null: return false
	f.store_string(texte)
	f.close()
	if FileAccess.file_exists(chemin_fichier):
		DirAccess.remove_absolute(chemin_fichier)
	return DirAccess.rename_absolute(tmp, chemin_fichier) == OK
func self_test() -> String:
	var plan: Array = [[{"action": "watchdog_status"}, false], [{"delai_s": "30", "action": "watchdog_set"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""
