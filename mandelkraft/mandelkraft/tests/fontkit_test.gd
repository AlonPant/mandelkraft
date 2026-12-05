extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_fontkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_font_status() -> String:
	_wipe()
	var k: FontTool = FontTool.new("user://t_fontkit/font_status.json")
	var r: Dictionary = k.run({"action": "font_status"})
	if not bool(r.get("ok", false)): return "font_status : " + String(r.get("error", ""))
	return ""
func test_font_set() -> String:
	_wipe()
	var k: FontTool = FontTool.new("user://t_fontkit/font_set.json")
	var r: Dictionary = k.run({"taille_min": "14", "action": "font_set"})
	if not bool(r.get("ok", false)): return "font_set : " + String(r.get("error", ""))
	return ""
func test_font_declare() -> String:
	_wipe()
	var k: FontTool = FontTool.new("user://t_fontkit/font_declare.json")
	var r: Dictionary = k.run({"police": "mono", "taille": "14", "action": "font_declare"})
	if not bool(r.get("ok", false)): return "font_declare : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: FontTool = FontTool.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: FontTool = FontTool.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: FontTool = FontTool.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: FontTool = FontTool.new("user://t_fontkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: FontTool = FontTool.new("user://t_fontkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: FontTool = FontTool.new("user://t_fontkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: FontTool = FontTool.new("user://t_fontkit/stats.json")
	k.run({"action": "font_status"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_fontkit/persist.json"
	var k1: FontTool = FontTool.new(chemin)
	var r: Dictionary = k1.run({"taille_min": "14", "action": "font_set"})
	if not bool(r.get("ok", false)): return "persistence : font_set en echec : " + String(r.get("error", ""))
	var k2: FontTool = FontTool.new(chemin)
	if not (int(k2.config["taille_min"]) == 14):
		return "persistence : etat perdu apres rechargement"
	return ""
