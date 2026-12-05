extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_watchdogkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_watchdog_status() -> String:
	_wipe()
	var k: Watchdog = Watchdog.new("user://t_watchdogkit/watchdog_status.json")
	var r: Dictionary = k.run({"action": "watchdog_status"})
	if not bool(r.get("ok", false)): return "watchdog_status : " + String(r.get("error", ""))
	return ""
func test_watchdog_set() -> String:
	_wipe()
	var k: Watchdog = Watchdog.new("user://t_watchdogkit/watchdog_set.json")
	var r: Dictionary = k.run({"delai_s": "30", "action": "watchdog_set"})
	if not bool(r.get("ok", false)): return "watchdog_set : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: Watchdog = Watchdog.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: Watchdog = Watchdog.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: Watchdog = Watchdog.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: Watchdog = Watchdog.new("user://t_watchdogkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: Watchdog = Watchdog.new("user://t_watchdogkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: Watchdog = Watchdog.new("user://t_watchdogkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: Watchdog = Watchdog.new("user://t_watchdogkit/stats.json")
	k.run({"action": "watchdog_status"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_watchdogkit/persist.json"
	var k1: Watchdog = Watchdog.new(chemin)
	k1.run({"delai_s": "30", "action": "watchdog_set"})
	var k2: Watchdog = Watchdog.new(chemin)
	if k2.config.is_empty() and k2.entrees.is_empty():
		return "persistence : etat vide apres rechargement"
	return ""
