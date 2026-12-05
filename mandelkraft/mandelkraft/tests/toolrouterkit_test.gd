extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_toolrouterkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_toolrouter_suggest() -> String:
	_wipe()
	var k: ToolRouter = ToolRouter.new("user://t_toolrouterkit/toolrouter_suggest.json")
	var r: Dictionary = k.run({"demande": "corriger le fichier", "action": "toolrouter_suggest"})
	if not bool(r.get("ok", false)): return "toolrouter_suggest : " + String(r.get("error", ""))
	return ""
func test_toolrouter_learn() -> String:
	_wipe()
	var k: ToolRouter = ToolRouter.new("user://t_toolrouterkit/toolrouter_learn.json")
	var r: Dictionary = k.run({"demande": "corriger", "outil": "quickfix_suggest", "action": "toolrouter_learn"})
	if not bool(r.get("ok", false)): return "toolrouter_learn : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: ToolRouter = ToolRouter.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: ToolRouter = ToolRouter.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: ToolRouter = ToolRouter.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: ToolRouter = ToolRouter.new("user://t_toolrouterkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: ToolRouter = ToolRouter.new("user://t_toolrouterkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: ToolRouter = ToolRouter.new("user://t_toolrouterkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: ToolRouter = ToolRouter.new("user://t_toolrouterkit/stats.json")
	k.run({"demande": "corriger le fichier", "action": "toolrouter_suggest"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_toolrouterkit/persist.json"
	var k1: ToolRouter = ToolRouter.new(chemin)
	var r: Dictionary = k1.run({"demande": "corriger", "outil": "quickfix_suggest", "action": "toolrouter_learn"})
	if not bool(r.get("ok", false)): return "persistence : toolrouter_learn en echec : " + String(r.get("error", ""))
	var k2: ToolRouter = ToolRouter.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
