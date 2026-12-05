extends RefCounted
static func _wipe() -> void:
	var d: String = "user://t_hashguardkit"
	if not DirAccess.dir_exists_absolute(d): return
	for f: String in DirAccess.get_files_at(d):
		DirAccess.remove_absolute(d + "/" + f)
	DirAccess.remove_absolute(d)
func test_hashguard_baseline() -> String:
	_wipe()
	var k: HashGuard = HashGuard.new("user://t_hashguardkit/t.json")
	var r: Dictionary = k.run({"empreintes": "a.gd:aa,b.gd:bb", "action": "hashguard_baseline"})
	if not bool(r.get("ok", false)): return "hashguard_baseline : " + String(r.get("error", ""))
	return ""
func test_hashguard_check() -> String:
	_wipe()
	var k: HashGuard = HashGuard.new("user://t_hashguardkit/t.json")
	k.run({"empreintes": "a.gd:aa,b.gd:bb"})
	var r: Dictionary = k.run({"empreintes": "a.gd:aa,b.gd:bb", "action": "hashguard_check"})
	if not bool(r.get("ok", false)): return "hashguard_check : " + String(r.get("error", ""))
	return ""
func test_capacites() -> String:
	var k: HashGuard = HashGuard.new()
	var r: Dictionary = k.run({"action": "capacites"})
	if not bool(r.get("ok", false)): return "capacites : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("plafond"): return "err plafond"
	if not String(r.get("resultat", "")).contains("refus"): return "err refus"
	return ""
func test_version() -> String:
	var k: HashGuard = HashGuard.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: HashGuard = HashGuard.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: HashGuard = HashGuard.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: HashGuard = HashGuard.new("user://t_hashguardkit/t.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: HashGuard = HashGuard.new("user://t_hashguardkit/t.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: HashGuard = HashGuard.new("user://t_hashguardkit/t.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: HashGuard = HashGuard.new("user://t_hashguardkit/t.json")
	k.run({"empreintes": "a.gd:aa,b.gd:bb", "action": "hashguard_baseline"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_hashguardkit/t.json"
	var k1: HashGuard = HashGuard.new(chemin)
	var r: Dictionary = k1.run({"empreintes": "a.gd:aa,b.gd:bb", "action": "hashguard_baseline"})
	if not bool(r.get("ok", false)): return "persistence : hashguard_baseline en echec : " + String(r.get("error", ""))
	var k2: HashGuard = HashGuard.new(chemin)
	if not (int((k2.config["baseline"] as Dictionary).size()) == 2):
		return "persistence : etat perdu apres rechargement"
	return ""
