class_name SlotPool
extends RefCounted
const PLAFOND: int = 64
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var journal: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var slots: Dictionary = {}
var generation: int = 1
var acquisitions: int = 0
func _t_slotpool_acquire(args: Dictionary) -> Dictionary:
	if slots.size() >= PLAFOND: return {"ok": false, "resultat": "", "error": "pool plein (" + str(PLAFOND) + " slots)"}
	var slot: int = 0
	while slots.has(slot):
		slot += 1
	slots[slot] = generation
	acquisitions += 1
	return {"ok": true, "resultat": "slot " + str(slot) + " acquis (generation " + str(generation) + ")", "error": ""}
func _t_slotpool_release(args: Dictionary) -> Dictionary:
	var slot: int = int(args.get("slot", -1))
	if slot < 0:
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "slot attendu : slot=<numero>"}
	if not slots.has(slot): return {"ok": false, "resultat": "", "error": "slot inconnu ou deja libere : " + str(slot)}
	slots.erase(slot)
	return {"ok": true, "resultat": "slot " + str(slot) + " libere", "error": ""}
func detail_rapport() -> String:
	return "slots actifs : " + str(slots.size()) + "/" + str(PLAFOND) + " - acquisitions : " + str(acquisitions)
const ACTIONS: Array = ["slotpool_acquire", "slotpool_release", "aide", "reset", "version", "capacites"]
const METHODS: Dictionary = {"slotpool_acquire": "_t_slotpool_acquire", "slotpool_release": "_t_slotpool_release", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version", "capacites": "_t_capacites"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func _t_capacites(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": capacites(), "error": ""}
func version() -> String:
	return "slotpoolkit v6-65"
func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0)))
func aide() -> String:
	return "outils : " + ", ".join(["slotpool_acquire", "slotpool_release", "aide", "reset"])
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
	lignes.append("SlotPool v6-65")
	lignes.append("config : " + str(config))
	lignes.append("entrees : " + str(entrees.size()) + "/" + str(PLAFOND))
	lignes.append("stats : " + str(stats))
	lignes.append(detail_rapport())
	return "\n".join(lignes)
func _init(chemin_surcharge: String = "", horloge_surchargee: Callable = Callable()) -> void:
	if horloge_surchargee.is_valid():
		horloge = horloge_surchargee
	_charger()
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
	var plan: Array = [[{"action": "slotpool_acquire"}, false], [{"slot": "0", "action": "slotpool_release"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""
