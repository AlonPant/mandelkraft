extends RefCounted
static func _wipe() -> void:
	var dossier: String = "user://t_tracekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
		DirAccess.remove_absolute(dossier)
func test_trace_start() -> String:
	_wipe()
	var k: Trace = Trace.new("user://t_tracekit/trace_start.json")
	var r: Dictionary = k.run({"span": "mission1", "parent": "", "action": "trace_start"})
	if not bool(r.get("ok", false)): return "trace_start : " + String(r.get("error", ""))
	return ""
func test_trace_end() -> String:
	_wipe()
	var k: Trace = Trace.new("user://t_tracekit/trace_end.json")
	k.run({"span": "mission1"})
	var r: Dictionary = k.run({"span": "mission1", "action": "trace_end"})
	if not bool(r.get("ok", false)): return "trace_end : " + String(r.get("error", ""))
	return ""
func test_trace_dump() -> String:
	_wipe()
	var k: Trace = Trace.new("user://t_tracekit/trace_dump.json")
	var r: Dictionary = k.run({"action": "trace_dump"})
	if not bool(r.get("ok", false)): return "trace_dump : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: Trace = Trace.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: Trace = Trace.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: Trace = Trace.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	_wipe()
	var k: Trace = Trace.new("user://t_tracekit/inconnue.json")
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	_wipe()
	var k: Trace = Trace.new("user://t_tracekit/rapport.json")
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	_wipe()
	var k: Trace = Trace.new("user://t_tracekit/selftest.json")
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	_wipe()
	var k: Trace = Trace.new("user://t_tracekit/stats.json")
	k.run({"span": "mission1", "parent": "", "action": "trace_start"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_persistence() -> String:
	_wipe()
	var chemin: String = "user://t_tracekit/persist.json"
	var k1: Trace = Trace.new(chemin)
	var r: Dictionary = k1.run({"span": "mission1", "action": "trace_start"})
	if not bool(r.get("ok", false)): return "persistence : trace_start en echec : " + String(r.get("error", ""))
	var k2: Trace = Trace.new(chemin)
	if not (bool(k2.config.has("mission1"))):
		return "persistence : etat perdu apres rechargement"
	return ""
