extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_versionbumpkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_versionbump_bump() -> String:
	_wipe()
	var k: VersionBump = VersionBump.new("user://t_versionbumpkit/versionbump_bump.json")
	var r: Dictionary = k.run({"version": "1.2.3", "niveau": "patch", "action": "versionbump_bump"})
	if not bool(r.get("ok", false)): return "versionbump_bump : " + String(r.get("error", ""))
	return ""
func test_versionbump_history() -> String:
	_wipe()
	var k: VersionBump = VersionBump.new("user://t_versionbumpkit/versionbump_history.json")
	var r: Dictionary = k.run({"action": "versionbump_history"})
	if not bool(r.get("ok", false)): return "versionbump_history : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: VersionBump = VersionBump.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: VersionBump = VersionBump.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: VersionBump = VersionBump.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: VersionBump = VersionBump.new("user://t_versionbumpkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: VersionBump = VersionBump.new("user://t_versionbumpkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: VersionBump = VersionBump.new("user://t_versionbumpkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: VersionBump = VersionBump.new("user://t_versionbumpkit/stats.json")
	k.run({"version": "1.2.3", "niveau": "patch", "action": "versionbump_bump"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_versionbumpkit/persist.json"
	var k1: VersionBump = VersionBump.new(chemin)
	var r: Dictionary = k1.run({"version": "1.2.3", "niveau": "patch", "action": "versionbump_bump"})
	if not bool(r.get("ok", false)): return "persistence : versionbump_bump en echec : " + String(r.get("error", ""))
	var k2: VersionBump = VersionBump.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
