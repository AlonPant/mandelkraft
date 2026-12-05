extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_nodebudgetkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_nodebudget_status() -> String:
	_wipe()
	var k: NodeBudget = NodeBudget.new("user://t_nodebudgetkit/nodebudget_status.json")
	var r: Dictionary = k.run({"action": "nodebudget_status"})
	if not bool(r.get("ok", false)): return "nodebudget_status : " + String(r.get("error", ""))
	return ""
func test_nodebudget_set() -> String:
	_wipe()
	var k: NodeBudget = NodeBudget.new("user://t_nodebudgetkit/nodebudget_set.json")
	var r: Dictionary = k.run({"plafond_ui": "500", "action": "nodebudget_set"})
	if not bool(r.get("ok", false)): return "nodebudget_set : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: NodeBudget = NodeBudget.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: NodeBudget = NodeBudget.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: NodeBudget = NodeBudget.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: NodeBudget = NodeBudget.new("user://t_nodebudgetkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: NodeBudget = NodeBudget.new("user://t_nodebudgetkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: NodeBudget = NodeBudget.new("user://t_nodebudgetkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: NodeBudget = NodeBudget.new("user://t_nodebudgetkit/stats.json")
	k.run({"action": "nodebudget_status"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_nodebudgetkit/persist.json"
	var k1: NodeBudget = NodeBudget.new(chemin)
	k1.run({"plafond_ui": "500", "action": "nodebudget_set"})
	var k2: NodeBudget = NodeBudget.new(chemin)
	if k2.config.is_empty() and k2.entrees.is_empty():
		return "persistence : etat vide apres rechargement"
	return ""
