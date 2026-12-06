# addons/mandelkrafter/ai/tools/prompt_ab.gd - classe PromptAB - Kit 122 promptabkit - lot 13 - IA V2 - QUALITE - v6-63
# comparaison A/B de prompts : variantes evaluees avec scores, vainqueur
# par meilleur score, journal horodate des evaluations plafonne,
# persistance.
class_name PromptAB
extends RefCounted
const PLAFOND: int = 64
var chemin_fichier: String = "user://ia/promptabkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
var variantes: Dictionary = {}
func _t_promptab_run(args: Dictionary) -> Dictionary:
	var liste: String = str(args.get("variantes", "")).strip_edges()
	var scores_txt: String = str(args.get("scores", "")).strip_edges()
	if liste == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "args attendus : variantes=A,B;scores=70,80"}
	var noms: PackedStringArray = liste.split(",")
	var valeurs: PackedStringArray = scores_txt.split(",")
	if valeurs.size() != noms.size():
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "autant de scores que de variantes attendu"}
	var i: int = 0
	while i < noms.size():
		variantes[noms[i]] = int(valeurs[i])
		if entrees.size() >= PLAFOND:
			entrees.pop_at(0)
		entrees.append({"date": _horodatage(), "variante": noms[i], "score": int(valeurs[i])})
		i += 1
	_sauver()
	return {"ok": true, "resultat": str(noms.size()) + " variante(s) evaluee(s)", "error": ""}
func _t_promptab_result(args: Dictionary) -> Dictionary:
	var meilleur: String = ""
	var meilleur_score: int = -1
	for cle: String in variantes.keys():
		if int(variantes[cle]) > meilleur_score:
			meilleur_score = int(variantes[cle])
			meilleur = cle
	if meilleur == "": return {"ok": true, "resultat": "(aucune variante evaluee)", "error": ""}
	return {"ok": true, "resultat": "vainqueur : " + meilleur + " (" + str(meilleur_score) + ")", "error": ""}
func detail_rapport() -> String:
	return "variantes : " + str(variantes.size())
const ACTIONS: Array = ["promptab_run", "promptab_result", "aide", "reset", "version"]
const METHODS: Dictionary = {"promptab_run": "_t_promptab_run", "promptab_result": "_t_promptab_result", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "promptabkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["promptab_run", "promptab_result", "aide", "reset"])
func reset_etat() -> String:
	config.clear()
	entrees.clear()
	if has_method("_sauver"):
		_sauver()
	return "etat reinitialise"
func run(args: Dictionary) -> Dictionary:
	var action: String = str(args.get("action", "")).strip_edges()
	if not ACTIONS.has(action):
		stats["refus"] = int(stats["refus"]) + 1
		_journaliser("refus " + action)
		return {"ok": false, "resultat": "", "error": "action inconnue : " + action + " (actions : " + ", ".join(ACTIONS) + ")"}
	var r: Dictionary = call(str(METHODS[action]), args)
	if bool(r.get("ok", false)):
		stats["actions"] = int(stats["actions"]) + 1
	return r
func rapport() -> String:
	var lignes: Array = []
	lignes.append("PromptAB v6-63")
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
func _journaliser(action: String) -> void:
	journal.append(_horodatage() + " " + action)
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
	var plan: Array = [[{"variantes": "A,B", "scores": "70,80", "action": "promptab_run"}, false], [{"action": "promptab_result"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)):
		return "action inconnue acceptee"
	return ""
