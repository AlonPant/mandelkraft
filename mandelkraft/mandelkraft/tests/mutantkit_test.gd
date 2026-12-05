extends RefCounted
static func _wipe() -> void:
	var d: String = "user://t_mutantkit"
	if not DirAccess.dir_exists_absolute(d): return
	for f: String in DirAccess.get_files_at(d):
		DirAccess.remove_absolute(d + "/" + f)
	DirAccess.remove_absolute(d)
func test_mutant_gen() -> String:
	_wipe()
	var k: MutantKit = MutantKit.new("user://t_mutantkit/t.json")
	var r: Dictionary = k.run({"fonction": "calc", "type": "plus_en_moins", "action": "mutant_gen"})
	if not bool(r.get("ok", false)): return "mutant_gen : " + String(r.get("error", ""))
	return ""
func test_mutant_run() -> String:
	_wipe()
	var k: MutantKit = MutantKit.new("user://t_mutantkit/t.json")
	k.run({"fonction": "calc", "type": "plus_en_moins"})
	var r: Dictionary = k.run({"fonction": "calc", "test_echoue": "1", "action": "mutant_run"})
	if not bool(r.get("ok", false)): return "mutant_run : " + String(r.get("error", ""))
	return ""
func test_capacites() -> String:
	var k: MutantKit = MutantKit.new()
	var r: Dictionary = k.run({"action": "capacites"})
	if not bool(r.get("ok", false)): return "capacites : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("plafond"): return "err plafond"
	if not String(r.get("resultat", "")).contains("refus"): return "err refus"
	return ""
func test_version() -> String:
	var k: MutantKit = MutantKit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: MutantKit = MutantKit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: MutantKit = MutantKit.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: MutantKit = MutantKit.new("user://t_mutantkit/t.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: MutantKit = MutantKit.new("user://t_mutantkit/t.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: MutantKit = MutantKit.new("user://t_mutantkit/t.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: MutantKit = MutantKit.new("user://t_mutantkit/t.json")
	k.run({"fonction": "calc", "type": "plus_en_moins", "action": "mutant_gen"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_mutantkit/t.json"
	var k1: MutantKit = MutantKit.new(chemin)
	var r: Dictionary = k1.run({"fonction": "calc", "type": "plus_en_moins", "action": "mutant_gen"})
	if not bool(r.get("ok", false)): return "persistence : mutant_gen en echec : " + String(r.get("error", ""))
	var k2: MutantKit = MutantKit.new(chemin)
	if not (int(k2.entrees.size()) >= 1):
		return "persistence : etat perdu apres rechargement"
	return ""
