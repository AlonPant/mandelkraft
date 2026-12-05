extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_statusbarkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_statusbar_set() -> String:
	_wipe()
	var k: StatusBarKit = StatusBarKit.new("user://t_statusbarkit/statusbar_set.json")
	var r: Dictionary = k.run({"indicateur": "ollama", "valeur": "pret", "action": "statusbar_set"})
	if not bool(r.get("ok", false)): return "statusbar_set : " + String(r.get("error", ""))
	return ""
func test_statusbar_list() -> String:
	_wipe()
	var k: StatusBarKit = StatusBarKit.new("user://t_statusbarkit/statusbar_list.json")
	var r: Dictionary = k.run({"action": "statusbar_list"})
	if not bool(r.get("ok", false)): return "statusbar_list : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: StatusBarKit = StatusBarKit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: StatusBarKit = StatusBarKit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: StatusBarKit = StatusBarKit.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: StatusBarKit = StatusBarKit.new("user://t_statusbarkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: StatusBarKit = StatusBarKit.new("user://t_statusbarkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: StatusBarKit = StatusBarKit.new("user://t_statusbarkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: StatusBarKit = StatusBarKit.new("user://t_statusbarkit/stats.json")
	k.run({"indicateur": "ollama", "valeur": "pret", "action": "statusbar_set"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_statusbarkit/persist.json"
	var k1: StatusBarKit = StatusBarKit.new(chemin)
	var r: Dictionary = k1.run({"indicateur": "ollama", "valeur": "pret", "action": "statusbar_set"})
	if not bool(r.get("ok", false)): return "persistence : statusbar_set en echec : " + String(r.get("error", ""))
	var k2: StatusBarKit = StatusBarKit.new(chemin)
	if not (bool(k2.config.has("ollama"))):
		return "persistence : etat perdu apres rechargement"
	return ""
