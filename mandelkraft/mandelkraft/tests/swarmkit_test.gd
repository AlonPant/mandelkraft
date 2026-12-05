extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_swarmkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_swarm_start() -> String:
	_wipe()
	var k: Swarm = Swarm.new("user://t_swarmkit/swarm_start.json")
	var r: Dictionary = k.run({"taches": "a,b,c", "action": "swarm_start"})
	if not bool(r.get("ok", false)): return "swarm_start : " + String(r.get("error", ""))
	return ""
func test_swarm_status() -> String:
	_wipe()
	var k: Swarm = Swarm.new("user://t_swarmkit/swarm_status.json")
	var r: Dictionary = k.run({"action": "swarm_status"})
	if not bool(r.get("ok", false)): return "swarm_status : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: Swarm = Swarm.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: Swarm = Swarm.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: Swarm = Swarm.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: Swarm = Swarm.new("user://t_swarmkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: Swarm = Swarm.new("user://t_swarmkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: Swarm = Swarm.new("user://t_swarmkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: Swarm = Swarm.new("user://t_swarmkit/stats.json")
	k.run({"taches": "a,b,c", "action": "swarm_start"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_swarmkit/persist.json"
	var k1: Swarm = Swarm.new(chemin)
	var r: Dictionary = k1.run({"taches": "a,b,c", "action": "swarm_start"})
	if not bool(r.get("ok", false)): return "persistence : swarm_start en echec : " + String(r.get("error", ""))
	var k2: Swarm = Swarm.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
