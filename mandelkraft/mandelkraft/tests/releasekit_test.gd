extends RefCounted
static func _wipe() -> void:
	var d: String = "user://t_releasekit"
	if not DirAccess.dir_exists_absolute(d): return
	for f: String in DirAccess.get_files_at(d):
		DirAccess.remove_absolute(d + "/" + f)
	DirAccess.remove_absolute(d)
func test_release_check() -> String:
	_wipe()
	var k: ReleaseKit = ReleaseKit.new("user://t_releasekit/t.json")
	var r: Dictionary = k.run({"etape": "stamp", "action": "release_check"})
	if not bool(r.get("ok", false)): return "release_check : " + String(r.get("error", ""))
	return ""
func test_release_status() -> String:
	_wipe()
	var k: ReleaseKit = ReleaseKit.new("user://t_releasekit/t.json")
	var r: Dictionary = k.run({"action": "release_status"})
	if not bool(r.get("ok", false)): return "release_status : " + String(r.get("error", ""))
	return ""
func test_capacites() -> String:
	var k: ReleaseKit = ReleaseKit.new()
	var r: Dictionary = k.run({"action": "capacites"})
	if not bool(r.get("ok", false)): return "capacites : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("plafond"): return "err plafond"
	if not String(r.get("resultat", "")).contains("refus"): return "err refus"
	return ""
func test_version() -> String:
	var k: ReleaseKit = ReleaseKit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: ReleaseKit = ReleaseKit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: ReleaseKit = ReleaseKit.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: ReleaseKit = ReleaseKit.new("user://t_releasekit/t.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: ReleaseKit = ReleaseKit.new("user://t_releasekit/t.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: ReleaseKit = ReleaseKit.new("user://t_releasekit/t.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: ReleaseKit = ReleaseKit.new("user://t_releasekit/t.json")
	k.run({"etape": "stamp", "action": "release_check"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_releasekit/t.json"
	var k1: ReleaseKit = ReleaseKit.new(chemin)
	var r: Dictionary = k1.run({"etape": "stamp", "action": "release_check"})
	if not bool(r.get("ok", false)): return "persistence : release_check en echec : " + String(r.get("error", ""))
	var k2: ReleaseKit = ReleaseKit.new(chemin)
	if not (bool(k2.config.has("stamp"))):
		return "persistence : etat perdu apres rechargement"
	return ""
