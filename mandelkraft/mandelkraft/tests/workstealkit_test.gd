extends RefCounted
static func _wipe() -> void:
	var d: String = "user://t_workstealkit"
	if not DirAccess.dir_exists_absolute(d): return
	for f: String in DirAccess.get_files_at(d):
		DirAccess.remove_absolute(d + "/" + f)
	DirAccess.remove_absolute(d)
func test_worksteal_stats() -> String:
	_wipe()
	var k: WorkSteal = WorkSteal.new("user://t_workstealkit/t.json")
	var r: Dictionary = k.run({"action": "worksteal_stats"})
	if not bool(r.get("ok", false)): return "worksteal_stats : " + String(r.get("error", ""))
	return ""
func test_worksteal_set() -> String:
	_wipe()
	var k: WorkSteal = WorkSteal.new("user://t_workstealkit/t.json")
	var r: Dictionary = k.run({"seuil": "3", "action": "worksteal_set"})
	if not bool(r.get("ok", false)): return "worksteal_set : " + String(r.get("error", ""))
	return ""
func test_capacites() -> String:
	var k: WorkSteal = WorkSteal.new()
	var r: Dictionary = k.run({"action": "capacites"})
	if not bool(r.get("ok", false)): return "capacites : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("plafond"): return "err plafond"
	if not String(r.get("resultat", "")).contains("refus"): return "err refus"
	return ""
func test_version() -> String:
	var k: WorkSteal = WorkSteal.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: WorkSteal = WorkSteal.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: WorkSteal = WorkSteal.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: WorkSteal = WorkSteal.new("user://t_workstealkit/t.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: WorkSteal = WorkSteal.new("user://t_workstealkit/t.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: WorkSteal = WorkSteal.new("user://t_workstealkit/t.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: WorkSteal = WorkSteal.new("user://t_workstealkit/t.json")
	k.run({"action": "worksteal_stats"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_workstealkit/t.json"
	var k1: WorkSteal = WorkSteal.new(chemin)
	var r: Dictionary = k1.run({"seuil": "3", "action": "worksteal_set"})
	if not bool(r.get("ok", false)): return "persistence : worksteal_set en echec : " + String(r.get("error", ""))
	var k2: WorkSteal = WorkSteal.new(chemin)
	if not (int(k2.config["seuil"]) == 3):
		return "persistence : etat perdu apres rechargement"
	return ""
