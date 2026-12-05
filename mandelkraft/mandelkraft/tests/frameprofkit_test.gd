extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_frameprofkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_frameprof_note() -> String:
	_wipe()
	var k: FrameProf = FrameProf.new("user://t_frameprofkit/frameprof_note.json")
	var r: Dictionary = k.run({"section": "rendu", "duree_us": "2000", "action": "frameprof_note"})
	if not bool(r.get("ok", false)): return "frameprof_note : " + String(r.get("error", ""))
	return ""
func test_frameprof_report() -> String:
	_wipe()
	var k: FrameProf = FrameProf.new("user://t_frameprofkit/frameprof_report.json")
	var r: Dictionary = k.run({"action": "frameprof_report"})
	if not bool(r.get("ok", false)): return "frameprof_report : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: FrameProf = FrameProf.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: FrameProf = FrameProf.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: FrameProf = FrameProf.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: FrameProf = FrameProf.new("user://t_frameprofkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: FrameProf = FrameProf.new("user://t_frameprofkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: FrameProf = FrameProf.new("user://t_frameprofkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: FrameProf = FrameProf.new("user://t_frameprofkit/stats.json")
	k.run({"section": "rendu", "duree_us": "2000", "action": "frameprof_note"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_frameprofkit/persist.json"
	var k1: FrameProf = FrameProf.new(chemin)
	var r: Dictionary = k1.run({"section": "rendu", "duree_us": "2000", "action": "frameprof_note"})
	if not bool(r.get("ok", false)): return "persistence : frameprof_note en echec : " + String(r.get("error", ""))
	var k2: FrameProf = FrameProf.new(chemin)
	if not (bool(k2.config.has("rendu"))):
		return "persistence : etat perdu apres rechargement"
	return ""
