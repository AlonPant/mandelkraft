extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_handoffkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_handoff_write() -> String:
	_wipe()
	var k: Handoff = Handoff.new("user://t_handoffkit/handoff_write.json")
	var r: Dictionary = k.run({"etat": "ok", "restes": "tests", "action": "handoff_write"})
	if not bool(r.get("ok", false)): return "handoff_write : " + String(r.get("error", ""))
	return ""
func test_handoff_read() -> String:
	_wipe()
	var k: Handoff = Handoff.new("user://t_handoffkit/handoff_read.json")
	var r: Dictionary = k.run({"limite": "5", "action": "handoff_read"})
	if not bool(r.get("ok", false)): return "handoff_read : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: Handoff = Handoff.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: Handoff = Handoff.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: Handoff = Handoff.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: Handoff = Handoff.new("user://t_handoffkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: Handoff = Handoff.new("user://t_handoffkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: Handoff = Handoff.new("user://t_handoffkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: Handoff = Handoff.new("user://t_handoffkit/stats.json")
	k.run({"etat": "ok", "restes": "tests", "action": "handoff_write"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_handoffkit/persist.json"
	var k1: Handoff = Handoff.new(chemin)
	k1.run({"etat": "ok", "restes": "tests", "action": "handoff_write"})
	var k2: Handoff = Handoff.new(chemin)
	if k2.config.is_empty() and k2.entrees.is_empty():
		return "persistence : etat vide apres rechargement"
	return ""
func test_plafond() -> String:
	_wipe()
	var k: Handoff = Handoff.new("user://t_handoffkit/plafond.json")
	var i: int = 0
	while i <= Handoff.PLAFOND:
		var args: Dictionary = {"etat": "ok\" + str(i) + \"", "restes": "tests", "action": "handoff_write"}
		var r: Dictionary = k.run(args)
		if not bool(r.get("ok", false)):
			return "plafond : refus a l entree " + str(i) + " : " + String(r.get("error", ""))
		i += 1
	if k.entrees.size() != Handoff.PLAFOND:
		return "plafond : " + str(k.entrees.size()) + " entrees au lieu de " + str(Handoff.PLAFOND)
	return ""
