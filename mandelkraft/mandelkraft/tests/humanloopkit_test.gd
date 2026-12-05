extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_humanloopkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_humanloop_ask() -> String:
	_wipe()
	var k: HumanLoop = HumanLoop.new("user://t_humanloopkit/humanloop_ask.json")
	var r: Dictionary = k.run({"action": "humanloop_ask", "risque": "moyen"})
	if not bool(r.get("ok", false)): return "humanloop_ask : " + String(r.get("error", ""))
	return ""
func test_humanloop_answer() -> String:
	_wipe()
	var k: HumanLoop = HumanLoop.new("user://t_humanloopkit/humanloop_answer.json")
	k.run({"action": "delete", "risque": "faible"})
	var r: Dictionary = k.run({"id": "1", "accord": "1", "action": "humanloop_answer"})
	if not bool(r.get("ok", false)): return "humanloop_answer : " + String(r.get("error", ""))
	return ""
func test_humanloop_pending() -> String:
	_wipe()
	var k: HumanLoop = HumanLoop.new("user://t_humanloopkit/humanloop_pending.json")
	var r: Dictionary = k.run({"action": "humanloop_pending"})
	if not bool(r.get("ok", false)): return "humanloop_pending : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: HumanLoop = HumanLoop.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: HumanLoop = HumanLoop.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: HumanLoop = HumanLoop.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: HumanLoop = HumanLoop.new("user://t_humanloopkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: HumanLoop = HumanLoop.new("user://t_humanloopkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: HumanLoop = HumanLoop.new("user://t_humanloopkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: HumanLoop = HumanLoop.new("user://t_humanloopkit/stats.json")
	k.run({"action": "humanloop_ask", "risque": "moyen"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_humanloopkit/persist.json"
	var k1: HumanLoop = HumanLoop.new(chemin)
	var r: Dictionary = k1.run({"action": "humanloop_ask", "risque": "moyen"})
	if not bool(r.get("ok", false)): return "persistence : humanloop_ask en echec : " + String(r.get("error", ""))
	var k2: HumanLoop = HumanLoop.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
