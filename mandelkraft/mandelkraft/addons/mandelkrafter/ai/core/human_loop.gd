# addons/mandelkrafter/ai/core/human_loop.gd - classe HumanLoop - Kit 137 humanloopkit - lot 14 - IA V2 - MULTI-AGENTS - v6-63
# boucle humaine : demandes de validation risque faible, moyen ou eleve,
# file plafonnee, decision humaine par identifiant, compteur des
# demandes en attente.
class_name HumanLoop
extends RefCounted
const PLAFOND: int = 64
var chemin_fichier: String = "user://ia/humanloopkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var demandes: Array = []
var prochain_id: int = 1
func _t_humanloop_ask(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	var risque: String = str(args.get("risque", "faible")).strip_edges().to_lower()
	if action == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "action attendue : action=<nom>;risque=faible|moyen|eleve"}
	if risque != "faible" and risque != "moyen" and risque != "eleve":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "risque attendu : faible, moyen ou eleve"}
	if demandes.size() >= PLAFOND: return {"ok": false, "resultat": "", "error": "file de validation pleine (" + str(PLAFOND) + ")"}
	demandes.append({"id": prochain_id, "action": action, "risque": risque, "statut": "en attente"})
	if entrees.size() >= PLAFOND:
		entrees.pop_at(0)
	entrees.append({"date": _horodatage(), "demande": action, "risque": risque})
	_sauver()
	var id: int = prochain_id
	prochain_id += 1
	return {"ok": true, "resultat": "demande " + str(id) + " en attente de validation humaine", "error": ""}
func _t_humanloop_answer(args: Dictionary) -> Dictionary:
	var id: int = int(args.get("id", 0))
	var accord: bool = int(args.get("accord", 0)) == 1
	if id <= 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "id attendu : id=<numero>;accord=1|0"}
	for d: Dictionary in demandes:
		if int(d["id"]) == id and str(d["statut"]) == "en attente":
			if accord:
				d["statut"] = "approuve"
			else:
				d["statut"] = "refuse"
			return {"ok": true, "resultat": "decision humaine enregistree : " + str(d["statut"]), "error": ""}
	return {"ok": false, "resultat": "", "error": "demande introuvable ou deja traitee : " + str(id)}
func detail_rapport() -> String:
	var en_attente: int = 0
	for d: Dictionary in demandes:
		if str(d["statut"]) == "en attente":
			en_attente += 1
	return "validations humaines : " + str(en_attente) + " en attente, " + str(entrees.size()) + " journalisee(s)"
func _t_humanloop_pending(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": rapport(), "error": ""}
const ACTIONS: Array = ["humanloop_ask", "humanloop_answer", "humanloop_pending", "aide", "reset", "version"]
const METHODS: Dictionary = {"humanloop_ask": "_t_humanloop_ask", "humanloop_answer": "_t_humanloop_answer", "humanloop_pending": "_t_humanloop_pending", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "humanloopkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["humanloop_ask", "humanloop_answer", "humanloop_pending", "aide", "reset"])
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
	lignes.append("HumanLoop v6-63")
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
	var plan: Array = [[{"action": "humanloop_ask", "risque": "moyen"}, false], [{"action": "delete", "risque": "faible"}, true], [{"id": "1", "accord": "1", "action": "humanloop_answer"}, false], [{"action": "humanloop_pending"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)):
		return "action inconnue acceptee"
	return ""
