extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_quorumkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_quorum_open() -> String:
	_wipe()
	var k: Quorum = Quorum.new("user://t_quorumkit/quorum_open.json")
	var r: Dictionary = k.run({"sujet": "patch", "requis": "2", "action": "quorum_open"})
	if not bool(r.get("ok", false)): return "quorum_open : " + String(r.get("error", ""))
	return ""
func test_quorum_vote() -> String:
	_wipe()
	var k: Quorum = Quorum.new("user://t_quorumkit/quorum_vote.json")
	k.run({"sujet": "patch", "requis": "2"})
	var r: Dictionary = k.run({"sujet": "patch", "agent": "a", "pour": "1", "action": "quorum_vote"})
	if not bool(r.get("ok", false)): return "quorum_vote : " + String(r.get("error", ""))
	return ""
func test_quorum_result() -> String:
	_wipe()
	var k: Quorum = Quorum.new("user://t_quorumkit/quorum_result.json")
	k.run({"sujet": "patch", "requis": "2"})
	var r: Dictionary = k.run({"sujet": "patch", "action": "quorum_result"})
	if not bool(r.get("ok", false)): return "quorum_result : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: Quorum = Quorum.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: Quorum = Quorum.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: Quorum = Quorum.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: Quorum = Quorum.new("user://t_quorumkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: Quorum = Quorum.new("user://t_quorumkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: Quorum = Quorum.new("user://t_quorumkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: Quorum = Quorum.new("user://t_quorumkit/stats.json")
	k.run({"sujet": "patch", "requis": "2", "action": "quorum_open"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_quorumkit/persist.json"
	var k1: Quorum = Quorum.new(chemin)
	var r: Dictionary = k1.run({"sujet": "patch", "agent": "a", "pour": "1", "action": "quorum_vote"})
	if not bool(r.get("ok", false)): return "persistence : quorum_vote en echec : " + String(r.get("error", ""))
	var k2: Quorum = Quorum.new(chemin)
	if not (bool(k2.config.has("patch"))):
		return "persistence : etat perdu apres rechargement"
	return ""
