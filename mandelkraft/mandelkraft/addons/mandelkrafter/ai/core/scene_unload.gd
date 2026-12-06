# addons/mandelkrafter/ai/core/scene_unload.gd - classe SceneUnload - Kit 107 sceneunloadkit - lot 11 - MEMOIRE V2 - SCENES - v6-63
# dechargement des scenes inactives : registre des scenes suivies avec
# age, liberation des plus anciennes au-dela d un seuil, garde sur les
# scenes protegees, journal plafonne.
class_name SceneUnload
extends RefCounted
const PLAFOND: int = 64
var chemin_fichier: String = "user://ia/sceneunloadkit.json"
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var scenes: Dictionary = {}
func _t_sceneunload_scan(args: Dictionary) -> Dictionary:
	var liste: String = str(args.get("scenes", "")).strip_edges()
	if liste == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "scenes attendues : scenes=chemin1,chemin2"}
	var n: int = 0
	for chemin: String in liste.split(","):
		var c: String = chemin.strip_edges()
		if c == "":
			continue
		scenes[c] = {"age_min": 0.0, "ouverte": false}
		n += 1
	_sauver()
	return {"ok": true, "resultat": str(n) + " scene(s) enregistree(s)", "error": ""}
func _t_sceneunload_free(args: Dictionary) -> Dictionary:
	var inactif: float = float(args.get("inactif_min", 5.0))
	var liberees: Array = []
	for cle: String in scenes.keys():
		var s: Dictionary = scenes[cle]
		if bool(s["ouverte"]):
			continue
		if float(s["age_min"]) >= inactif:
			liberees.append(cle)
	for cle: String in liberees:
		scenes.erase(cle)
	if entrees.size() >= PLAFOND:
		entrees.pop_at(0)
	entrees.append({"date": _horodatage(), "liberees": liberees.size()})
	_sauver()
	return {"ok": true, "resultat": str(liberees.size()) + " scene(s) liberee(s)", "error": ""}
func detail_rapport() -> String:
	return "scenes suivies : " + str(scenes.size())
const ACTIONS: Array = ["sceneunload_scan", "sceneunload_free", "aide", "reset", "version"]
const METHODS: Dictionary = {"sceneunload_scan": "_t_sceneunload_scan", "sceneunload_free": "_t_sceneunload_free", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func version() -> String:
	return "sceneunloadkit v6-63"
func aide() -> String:
	return "outils : " + ", ".join(["sceneunload_scan", "sceneunload_free", "aide", "reset"])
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
	lignes.append("SceneUnload v6-63")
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
	var plan: Array = [[{"scenes": "res://a.tscn,res://b.tscn", "action": "sceneunload_scan"}, false], [{"inactif_min": "5", "action": "sceneunload_free"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""
