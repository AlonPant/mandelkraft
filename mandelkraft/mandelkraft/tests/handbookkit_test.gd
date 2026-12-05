extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_handbookkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_handbook_show() -> String:
	_wipe()
	var k: Handbook = Handbook.new("user://t_handbookkit/handbook_show.json")
	var r: Dictionary = k.run({"section": "commandes", "action": "handbook_show"})
	if not bool(r.get("ok", false)): return "handbook_show : " + String(r.get("error", ""))
	return ""
func test_handbook_add() -> String:
	_wipe()
	var k: Handbook = Handbook.new("user://t_handbookkit/handbook_add.json")
	var r: Dictionary = k.run({"titre": "mon_astuce", "contenu": "Tab complete", "action": "handbook_add"})
	if not bool(r.get("ok", false)): return "handbook_add : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: Handbook = Handbook.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: Handbook = Handbook.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: Handbook = Handbook.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: Handbook = Handbook.new("user://t_handbookkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: Handbook = Handbook.new("user://t_handbookkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: Handbook = Handbook.new("user://t_handbookkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: Handbook = Handbook.new("user://t_handbookkit/stats.json")
	k.run({"section": "commandes", "action": "handbook_show"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_handbookkit/persist.json"
	var k1: Handbook = Handbook.new(chemin)
	var r: Dictionary = k1.run({"titre": "mon_astuce", "contenu": "Tab complete", "action": "handbook_add"})
	if not bool(r.get("ok", false)): return "persistence : handbook_add en echec : " + String(r.get("error", ""))
	var k2: Handbook = Handbook.new(chemin)
	if not (bool(k2.config.has("mon_astuce"))):
		return "persistence : etat perdu apres rechargement"
	return ""
