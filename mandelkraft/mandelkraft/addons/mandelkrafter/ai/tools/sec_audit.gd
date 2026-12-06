class_name SecAudit
extends RefCounted
const PLAFOND: int = 200
var chemin_fichier: String = ""
var horloge: Callable = Callable()
var config: Dictionary = {}
var entrees: Array = []
var stats: Dictionary = {"actions": 0, "refus": 0}
var journal: Array = []
func _masque(valeur: String) -> String:
	if valeur.length() <= 4: return "****"
	return "****" + valeur.substr(valeur.length() - 4)
func _t_secaudit_scan(args: Dictionary) -> Dictionary:
	var source: String = str(args.get("source", ""))
	if source.strip_edges() == "":
		stats["refus"] = int(stats["refus"]) + 1
		return {"ok": false, "resultat": "", "error": "source attendue : source=<code ou bloc>"}
	var problemes: Array = []
	var lignes: PackedStringArray = source.split("\n")
	var i: int = 0
	while i < lignes.size() and problemes.size() < PLAFOND:
		var ligne: String = lignes[i]
		var n: int = i + 1
		var cle_pos: int = ligne.find("api_key=")
		if cle_pos < 0:
			cle_pos = ligne.find("password=")
		if cle_pos < 0:
			cle_pos = ligne.find("token=")
		if cle_pos >= 0:
			var reste: String = ligne.substr(cle_pos)
			problemes.append("ligne " + str(n) + " : secret en clair (" + _masque(reste) + ")")
		if ligne.contains("os.execute") or ligne.contains("OS.execute"):
			problemes.append("ligne " + str(n) + " : appel de processus a auditer")
		i += 1
	if problemes.is_empty(): return {"ok": true, "resultat": "aucun probleme de securite detecte", "error": ""}
	return {"ok": true, "resultat": str(problemes.size()) + " probleme(s) : " + "\n".join(problemes.slice(0, 10)), "error": ""}
func detail_rapport() -> String:
	return "audit de securite : secrets, processus, chemins (valeurs masquees)"
const ACTIONS: Array = ["secaudit_scan", "aide", "reset", "version", "capacites"]
const METHODS: Dictionary = {"secaudit_scan": "_t_secaudit_scan", "aide": "_t_aide", "reset": "_t_reset_etat", "version": "_t_version", "capacites": "_t_capacites"}
func _t_aide(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": aide(), "error": ""}
func _t_reset_etat(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": reset_etat(), "error": ""}
func _t_version(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": version(), "error": ""}
func _t_capacites(args: Dictionary) -> Dictionary:
	return {"ok": true, "resultat": capacites(), "error": ""}
func version() -> String:
	return "secauditkit v6-65"
func capacites() -> String:
	return version() + " - " + aide() + " - plafond: " + str(PLAFOND) + " - refus : " + str(int(stats.get("refus", 0)))
func aide() -> String:
	return "outils : " + ", ".join(["secaudit_scan", "aide", "reset"])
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
	lignes.append("SecAudit v6-65")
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
	var plan: Array = [[{"source": "var cle = \"api_key=abc123456789\"", "action": "secaudit_scan"}, false]]
	for p: Array in plan:
		var a: Dictionary = p[0]
		var r: Dictionary = run(a)
		if not bool(r.get("ok", false)) and not bool(p[1]):
			return "echec sur " + str(a.get("action", "")) + " : " + str(r.get("error", ""))
	var r2: Dictionary = run({"action": "action_inexistante"})
	if bool(r2.get("ok", true)): return "action inconnue acceptee"
	return ""
