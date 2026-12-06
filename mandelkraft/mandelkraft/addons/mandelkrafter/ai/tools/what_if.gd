class_name WhatIf
extends RefCounted
const PLAFOND: int = 16
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
const PROFILS: Dictionary = {"eco": {"tours": 30, "ram_mo": 400}, "equilibre": {"tours": 60, "ram_mo": 700}, "performance": {"tours": 150, "ram_mo": 1100}}
func _t_whatif_sim(args: Dictionary) -> Dictionary:
	var profil: String = str(args.get("profil", "")).strip_edges().to_lower()
	var ram_mo: float = float(args.get("ram_mo", 0.0))
	if not PROFILS.has(profil):
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "profil attendu parmi : " + ", ".join(PROFILS.keys())}
	if ram_mo <= 0.0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "ram_mo attendue : ram_mo=<mo disponibles>"}
	var p: Dictionary = PROFILS[profil]
	var marge: float = ram_mo - 1024.0 - float(int(p["ram_mo"]))
	var verdict: String = "faisable"
	if marge < 0.0:
		verdict = "risque de saturation"
	return {"ok": true, "resultat": "profil " + profil + " : " + str(int(p["tours"])) + " tours, " + str(int(p["ram_mo"])) + " Mo estimes, marge " + str(marge) + " Mo -> " + verdict, "error": ""}
func detail_rapport() -> String:
	return "profils what-if : " + ", ".join(PROFILS.keys()) + " (marge de securite 1 Go)"
const ACTIONS: Array = ["whatif_sim", "aide", "reset", "version", "capacites"]
const METHODS: Dictionary = {"whatif_sim": "_t_whatif_sim", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version", "capacites": "_t_capacites"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func _t_capacites(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": capacites(), "error": ""}
func version() -> String:
	return "whatifkit v6-65"
func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0)))
func aide() -> String:
	return "outils : " + ", ".join(["whatif_sim", "aide", "reset"])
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
	lignes.append("WhatIf v6-65")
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
	var plan: Array = [[{"profil": "eco", "ram_mo": "2000", "action": "whatif_sim"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""
