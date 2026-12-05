extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_snapshotkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_snapshot_make() -> String:
	_wipe()
	var k: SnapshotKit = SnapshotKit.new("user://t_snapshotkit/snapshot_make.json")
	var r: Dictionary = k.run({"description": "avant patch", "action": "snapshot_make"})
	if not bool(r.get("ok", false)): return "snapshot_make : " + String(r.get("error", ""))
	return ""
func test_snapshot_list() -> String:
	_wipe()
	var k: SnapshotKit = SnapshotKit.new("user://t_snapshotkit/snapshot_list.json")
	var r: Dictionary = k.run({"action": "snapshot_list"})
	if not bool(r.get("ok", false)): return "snapshot_list : " + String(r.get("error", ""))
	return ""
func test_snapshot_restore() -> String:
	_wipe()
	var k: SnapshotKit = SnapshotKit.new("user://t_snapshotkit/snapshot_restore.json")
	k.run({"description": "avant patch"})
	var r: Dictionary = k.run({"id": "1", "action": "snapshot_restore"})
	if not bool(r.get("ok", false)): return "snapshot_restore : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: SnapshotKit = SnapshotKit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: SnapshotKit = SnapshotKit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: SnapshotKit = SnapshotKit.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: SnapshotKit = SnapshotKit.new("user://t_snapshotkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: SnapshotKit = SnapshotKit.new("user://t_snapshotkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: SnapshotKit = SnapshotKit.new("user://t_snapshotkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: SnapshotKit = SnapshotKit.new("user://t_snapshotkit/stats.json")
	k.run({"description": "avant patch", "action": "snapshot_make"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_snapshotkit/persist.json"
	var k1: SnapshotKit = SnapshotKit.new(chemin)
	var r: Dictionary = k1.run({"description": "avant patch", "action": "snapshot_make"})
	if not bool(r.get("ok", false)): return "persistence : snapshot_make en echec : " + String(r.get("error", ""))
	var k2: SnapshotKit = SnapshotKit.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
