class_name StaticDep
extends RefCounted
const PLAFOND: int = 256
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_staticdep_check(args: Dictionary) -> Dictionary:
	var txt: String = str(args.get("deps", "")).strip_edges()
	if txt == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "deps attendues : deps=a.gd:b.gd,c.gd b.gd:d.gd"}
	var graphe: Dictionary = {}
	var orphelines: Array = []
	for paire: String in txt.split(" "):
		if paire.strip_edges() == "":
			continue
		var morceaux: PackedStringArray = paire.strip_edges().split(":")
		if morceaux.size() != 2 or morceaux[0] == "":
			stats["refus"] = int(stats["refus"]) + 1
			return {"ok": false, "resultat": "", "error": "paire mal formee : " + paire}
		graphe[morceaux[0]] = []
		for d: String in morceaux[1].split(","):
			var dep: String = d.strip_edges()
			if dep != "":
				(graphe[morceaux[0]] as Array).append(dep)
	for fichier: String in graphe.keys():
		for dep: String in graphe[fichier]:
			if not graphe.has(dep):
				orphelines.append(fichier + " -> " + dep)
	var cycles: Array = []
	for depart: String in graphe.keys():
		var visites: Dictionary = {}
		var courant: String = depart
		var profondeur: int = 0
		while profondeur < 16 and (graphe.get(courant, []) as Array).size() > 0:
			if visites.has(courant):
				break
			visites[courant] = true
			courant = str((graphe[courant] as Array)[0])
			if courant == depart:
				cycles.append(depart)
				break
			profondeur += 1
	var lignes_r: Array = []
	lignes_r.append("fichiers : " + str(graphe.size()))
	if not orphelines.is_empty():
		lignes_r.append("orphelines : " + ", ".join(orphelines))
	if not cycles.is_empty():
		lignes_r.append("CYCLES : " + ", ".join(cycles))
	if orphelines.is_empty() and cycles.is_empty():
		lignes_r.append("graphe sain")
	return {"ok": true, "resultat": " ; ".join(lignes_r), "error": ""}
func detail_rapport() -> String:
	return "dependances statiques : cycles et orphelines"
const ACTIONS: Array = ["staticdep_check", "aide", "reset", "version", "capacites"]
const METHODS: Dictionary = {"staticdep_check": "_t_staticdep_check", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version", "capacites": "_t_capacites"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func _t_capacites(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": capacites(), "error": ""}
func version() -> String:
	return "staticdepkit v6-65"
func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0)))
func aide() -> String:
	return "outils : " + ", ".join(["staticdep_check", "aide", "reset"])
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
	lignes.append("StaticDep v6-65")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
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
	return
func _sauver() -> bool:
	return true
func self_test() -> String:
	var plan: Array = [[{"deps": "a.gd:b.gd,c.gd b.gd:d.gd", "action": "staticdep_check"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""
