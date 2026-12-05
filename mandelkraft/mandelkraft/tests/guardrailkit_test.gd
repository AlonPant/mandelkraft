extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_guardrailkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_guardrail_check() -> String:
	_wipe()
	var k: Guardrail = Guardrail.new("user://t_guardrailkit/guardrail_check.json")
	var r: Dictionary = k.run({"action": "guardrail_check"})
	if not bool(r.get("ok", false)): return "guardrail_check : " + String(r.get("error", ""))
	return ""
func test_guardrail_set() -> String:
	_wipe()
	var k: Guardrail = Guardrail.new("user://t_guardrailkit/guardrail_set.json")
	var r: Dictionary = k.run({"interdire": "delete_file", "action": "guardrail_set"})
	if not bool(r.get("ok", false)): return "guardrail_set : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: Guardrail = Guardrail.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: Guardrail = Guardrail.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: Guardrail = Guardrail.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: Guardrail = Guardrail.new("user://t_guardrailkit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: Guardrail = Guardrail.new("user://t_guardrailkit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: Guardrail = Guardrail.new("user://t_guardrailkit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: Guardrail = Guardrail.new("user://t_guardrailkit/stats.json")
	k.run({"action": "guardrail_check"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_guardrailkit/persist.json"
	var k1: Guardrail = Guardrail.new(chemin)
	var r: Dictionary = k1.run({"action": "guardrail_check"})
	if not bool(r.get("ok", false)): return "persistence : guardrail_check en echec : " + String(r.get("error", ""))
	var k2: Guardrail = Guardrail.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
