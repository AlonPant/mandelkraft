extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_quickfixkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_quickfix_suggest() -> String:
	_wipe()
	var k: QuickFix = QuickFix.new("user://t_quickfixkit/quickfix_suggest.json")
	var r: Dictionary = k.run({"erreur": "Invalid assignment of property", "action": "quickfix_suggest"})
	if not bool(r.get("ok", false)): return "quickfix_suggest : " + String(r.get("error", ""))
	return ""
func test_quickfix_apply() -> String:
	_wipe()
	var k: QuickFix = QuickFix.new("user://t_quickfixkit/quickfix_apply.json")
	k.run({"erreur": "Invalid assignment of property"})
	var r: Dictionary = k.run({"regle": "highlighter", "action": "quickfix_apply"})
	if not bool(r.get("ok", false)): return "quickfix_apply : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: QuickFix = QuickFix.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: QuickFix = QuickFix.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: QuickFix = QuickFix.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: QuickFix = QuickFix.new("user://t_quickfixkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: QuickFix = QuickFix.new("user://t_quickfixkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: QuickFix = QuickFix.new("user://t_quickfixkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: QuickFix = QuickFix.new("user://t_quickfixkit/stats.json")
	k.run({"erreur": "Invalid assignment of property", "action": "quickfix_suggest"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_quickfixkit/persist.json"
	var k1: QuickFix = QuickFix.new(chemin)
	var r: Dictionary = k1.run({"regle": "highlighter", "action": "quickfix_apply"})
	if not bool(r.get("ok", false)): return "persistence : quickfix_apply en echec : " + String(r.get("error", ""))
	var k2: QuickFix = QuickFix.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
