extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_sessionreplaykit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_sessionreplay_record() -> String:
	_wipe()
	var k: SessionReplay = SessionReplay.new("user://t_sessionreplaykit/sessionreplay_record.json")
	var r: Dictionary = k.run({"prompt": "bonjour", "reponse": "salut", "action": "sessionreplay_record"})
	if not bool(r.get("ok", false)): return "sessionreplay_record : " + String(r.get("error", ""))
	return ""
func test_sessionreplay_play() -> String:
	_wipe()
	var k: SessionReplay = SessionReplay.new("user://t_sessionreplaykit/sessionreplay_play.json")
	k.run({"prompt": "bonjour", "reponse": "salut"})
	var r: Dictionary = k.run({"debut": "1", "fin": "2", "action": "sessionreplay_play"})
	if not bool(r.get("ok", false)): return "sessionreplay_play : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: SessionReplay = SessionReplay.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: SessionReplay = SessionReplay.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: SessionReplay = SessionReplay.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: SessionReplay = SessionReplay.new("user://t_sessionreplaykit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: SessionReplay = SessionReplay.new("user://t_sessionreplaykit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: SessionReplay = SessionReplay.new("user://t_sessionreplaykit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: SessionReplay = SessionReplay.new("user://t_sessionreplaykit/stats.json")
	k.run({"prompt": "bonjour", "reponse": "salut", "action": "sessionreplay_record"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_sessionreplaykit/persist.json"
	var k1: SessionReplay = SessionReplay.new(chemin)
	k1.run({"prompt": "bonjour", "reponse": "salut", "action": "sessionreplay_record"})
	var k2: SessionReplay = SessionReplay.new(chemin)
	if k2.config.is_empty() and k2.entrees.is_empty():
		return "persistence : etat vide apres rechargement"
	return ""
func test_plafond() -> String:
	_wipe()
	var k: SessionReplay = SessionReplay.new("user://t_sessionreplaykit/plafond.json")
	var i: int = 0
	while i <= SessionReplay.PLAFOND:
		var args: Dictionary = {"prompt": "bonjour\" + str(i) + \"", "reponse": "salut", "action": "sessionreplay_record"}
		var r: Dictionary = k.run(args)
		if not bool(r.get("ok", false)):
			return "plafond : refus a l entree " + str(i) + " : " + String(r.get("error", ""))
		i += 1
	if k.entrees.size() != SessionReplay.PLAFOND:
		return "plafond : " + str(k.entrees.size()) + " entrees au lieu de " + str(SessionReplay.PLAFOND)
	return ""
