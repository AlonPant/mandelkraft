extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_promptabkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_promptab_run() -> String:
	_wipe()
	var k: PromptAB = PromptAB.new("user://t_promptabkit/promptab_run.json")
	var r: Dictionary = k.run({"variantes": "A,B", "scores": "70,80", "action": "promptab_run"})
	if not bool(r.get("ok", false)): return "promptab_run : " + String(r.get("error", ""))
	return ""
func test_promptab_result() -> String:
	_wipe()
	var k: PromptAB = PromptAB.new("user://t_promptabkit/promptab_result.json")
	var r: Dictionary = k.run({"action": "promptab_result"})
	if not bool(r.get("ok", false)): return "promptab_result : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: PromptAB = PromptAB.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: PromptAB = PromptAB.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: PromptAB = PromptAB.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: PromptAB = PromptAB.new("user://t_promptabkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: PromptAB = PromptAB.new("user://t_promptabkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: PromptAB = PromptAB.new("user://t_promptabkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: PromptAB = PromptAB.new("user://t_promptabkit/stats.json")
	k.run({"variantes": "A,B", "scores": "70,80", "action": "promptab_run"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_promptabkit/persist.json"
	var k1: PromptAB = PromptAB.new(chemin)
	var r: Dictionary = k1.run({"variantes": "A,B", "scores": "70,80", "action": "promptab_run"})
	if not bool(r.get("ok", false)): return "persistence : promptab_run en echec : " + String(r.get("error", ""))
	var k2: PromptAB = PromptAB.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
