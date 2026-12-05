extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_patcherkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_patcher_make() -> String:
	_wipe()
	var k: Patcher = Patcher.new("user://t_patcherkit/patcher_make.json")
	var r: Dictionary = k.run({"liste": "a.gd:aa,b.gd:bb", "action": "patcher_make"})
	if not bool(r.get("ok", false)): return "patcher_make : " + String(r.get("error", ""))
	return ""
func test_patcher_apply() -> String:
	_wipe()
	var k: Patcher = Patcher.new("user://t_patcherkit/patcher_apply.json")
	k.run({"liste": "a.gd:aa,b.gd:bb"})
	var r: Dictionary = k.run({"supprimes": "c.gd", "action": "patcher_apply"})
	if not bool(r.get("ok", false)): return "patcher_apply : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: Patcher = Patcher.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: Patcher = Patcher.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: Patcher = Patcher.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: Patcher = Patcher.new("user://t_patcherkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: Patcher = Patcher.new("user://t_patcherkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: Patcher = Patcher.new("user://t_patcherkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: Patcher = Patcher.new("user://t_patcherkit/stats.json")
	k.run({"liste": "a.gd:aa,b.gd:bb", "action": "patcher_make"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_patcherkit/persist.json"
	var k1: Patcher = Patcher.new(chemin)
	var r: Dictionary = k1.run({"supprimes": "c.gd", "action": "patcher_apply"})
	if not bool(r.get("ok", false)): return "persistence : patcher_apply en echec : " + String(r.get("error", ""))
	var k2: Patcher = Patcher.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
