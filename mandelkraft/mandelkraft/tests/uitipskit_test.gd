extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_uitipskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_uitips_next() -> String:
	_wipe()
	var k: UiTips = UiTips.new("user://t_uitipskit/uitips_next.json")
	var r: Dictionary = k.run({"action": "uitips_next"})
	if not bool(r.get("ok", false)): return "uitips_next : " + String(r.get("error", ""))
	return ""
func test_uitips_set() -> String:
	_wipe()
	var k: UiTips = UiTips.new("user://t_uitipskit/uitips_set.json")
	var r: Dictionary = k.run({"delai_s": "8", "action": "uitips_set"})
	if not bool(r.get("ok", false)): return "uitips_set : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: UiTips = UiTips.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: UiTips = UiTips.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: UiTips = UiTips.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: UiTips = UiTips.new("user://t_uitipskit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: UiTips = UiTips.new("user://t_uitipskit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: UiTips = UiTips.new("user://t_uitipskit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: UiTips = UiTips.new("user://t_uitipskit/stats.json")
	k.run({"action": "uitips_next"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_uitipskit/persist.json"
	var k1: UiTips = UiTips.new(chemin)
	var r: Dictionary = k1.run({"delai_s": "8", "action": "uitips_set"})
	if not bool(r.get("ok", false)): return "persistence : uitips_set en echec : " + String(r.get("error", ""))
	var k2: UiTips = UiTips.new(chemin)
	if not (int(k2.config["delai_s"]) == 8):
		return "persistence : etat perdu apres rechargement"
	return ""
