extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_sceneunloadkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_sceneunload_scan() -> String:
	_wipe()
	var k: SceneUnload = SceneUnload.new("user://t_sceneunloadkit/sceneunload_scan.json")
	var r: Dictionary = k.run({"scenes": "res://a.tscn,res://b.tscn", "action": "sceneunload_scan"})
	if not bool(r.get("ok", false)): return "sceneunload_scan : " + String(r.get("error", ""))
	return ""
func test_sceneunload_free() -> String:
	_wipe()
	var k: SceneUnload = SceneUnload.new("user://t_sceneunloadkit/sceneunload_free.json")
	var r: Dictionary = k.run({"inactif_min": "5", "action": "sceneunload_free"})
	if not bool(r.get("ok", false)): return "sceneunload_free : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: SceneUnload = SceneUnload.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: SceneUnload = SceneUnload.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: SceneUnload = SceneUnload.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: SceneUnload = SceneUnload.new("user://t_sceneunloadkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: SceneUnload = SceneUnload.new("user://t_sceneunloadkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: SceneUnload = SceneUnload.new("user://t_sceneunloadkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: SceneUnload = SceneUnload.new("user://t_sceneunloadkit/stats.json")
	k.run({"scenes": "res://a.tscn,res://b.tscn", "action": "sceneunload_scan"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_sceneunloadkit/persist.json"
	var k1: SceneUnload = SceneUnload.new(chemin)
	var r: Dictionary = k1.run({"inactif_min": "5", "action": "sceneunload_free"})
	if not bool(r.get("ok", false)): return "persistence : sceneunload_free en echec : " + String(r.get("error", ""))
	var k2: SceneUnload = SceneUnload.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
