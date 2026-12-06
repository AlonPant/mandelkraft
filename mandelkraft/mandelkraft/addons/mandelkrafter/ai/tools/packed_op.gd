class_name PackedOp
extends RefCounted
const PLAFOND: int = 32
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _t_packedop_ops(args: Dictionary) -> Dictionary:
	var op: String = str(args.get("op", "")).strip_edges().to_lower()
	var valeurs: Array = []
	var valeurs_txt: String = str(args.get("valeurs", "")).strip_edges()
	if op == "" or valeurs_txt == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "args attendus : op=rotation|partition|fusion;valeurs=1,2,3,4"}
	for v: String in valeurs_txt.split(","):
		valeurs.append(int(v.strip_edges()))
	var resultat: Array = []
	if op == "rotation":
		if valeurs.size() > 0:
			var moitie: int = int(valeurs.size() / 2.0)
			var i: int = moitie
			while i < valeurs.size():
				resultat.append(valeurs[i])
				i += 1
			i = 0
			while i < moitie:
				resultat.append(valeurs[i])
				i += 1
	elif op == "partition":
		var pairs: Array = []
		var impairs: Array = []
		for v: int in valeurs:
			if v % 2 == 0:
				pairs.append(v)
			else:
				impairs.append(v)
		resultat = pairs
		resultat.append(-1)
		for v: int in impairs:
			resultat.append(v)
	elif op == "fusion":
		var moitie: int = int(valeurs.size() / 2.0)
		var a: Array = valeurs.slice(0, moitie)
		var b: Array = valeurs.slice(moitie)
		a.sort()
		b.sort()
		var ia: int = 0
		var ib: int = 0
		while ia < a.size() and ib < b.size():
			if int(a[ia]) <= int(b[ib]):
				resultat.append(a[ia])
				ia += 1
			else:
				resultat.append(b[ib])
				ib += 1
		while ia < a.size():
			resultat.append(a[ia])
			ia += 1
		while ib < b.size():
			resultat.append(b[ib])
			ib += 1
	else:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "op attendue : rotation, partition ou fusion"}
	var txt: Array = []
	for v: int in resultat:
		txt.append(str(v))
	return {"ok": true, "resultat": op + " -> " + ", ".join(txt), "error": ""}
func detail_rapport() -> String:
	return "operations denses : rotation, partition, fusion (pur calcul)"
const ACTIONS: Array = ["packedop_ops", "aide", "reset", "version", "capacites"]
const METHODS: Dictionary = {"packedop_ops": "_t_packedop_ops", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version", "capacites": "_t_capacites"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func _t_capacites(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": capacites(), "error": ""}
func version() -> String:
	return "packedopkit v6-65"
func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0)))
func aide() -> String:
	return "outils : " + ", ".join(["packedop_ops", "aide", "reset"])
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
	lignes.append("PackedOp v6-65")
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
	var plan: Array = [[{"op": "rotation", "valeurs": "1,2,3,4", "action": "packedop_ops"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""
