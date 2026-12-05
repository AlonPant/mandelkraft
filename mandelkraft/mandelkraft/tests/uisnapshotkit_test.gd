extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_uisnapshotkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_uisnap_take() -> String:
	_wipe()
	var k: UiSnapshot = UiSnapshot.new("user://t_uisnapshotkit/uisnap_take.json")
	var r: Dictionary = k.run({"panneaux": "agent,editeur", "action": "uisnap_take"})
	if not bool(r.get("ok", false)): return "uisnap_take : " + String(r.get("error", ""))
	return ""
func test_uisnap_last() -> String:
	_wipe()
	var k: UiSnapshot = UiSnapshot.new("user://t_uisnapshotkit/uisnap_last.json")
	var r: Dictionary = k.run({"action": "uisnap_last"})
	if not bool(r.get("ok", false)): return "uisnap_last : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: UiSnapshot = UiSnapshot.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: UiSnapshot = UiSnapshot.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: UiSnapshot = UiSnapshot.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: UiSnapshot = UiSnapshot.new("user://t_uisnapshotkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: UiSnapshot = UiSnapshot.new("user://t_uisnapshotkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: UiSnapshot = UiSnapshot.new("user://t_uisnapshotkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: UiSnapshot = UiSnapshot.new("user://t_uisnapshotkit/stats.json")
	k.run({"panneaux": "agent,editeur", "action": "uisnap_take"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_uisnapshotkit/persist.json"
	var k1: UiSnapshot = UiSnapshot.new(chemin)
	var r: Dictionary = k1.run({"panneaux": "agent,editeur", "action": "uisnap_take"})
	if not bool(r.get("ok", false)): return "persistence : uisnap_take en echec : " + String(r.get("error", ""))
	var k2: UiSnapshot = UiSnapshot.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
