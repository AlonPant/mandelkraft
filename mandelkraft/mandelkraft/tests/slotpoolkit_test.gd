extends RefCounted
func test_slotpool_acquire() -> String:
	var k: SlotPool = SlotPool.new()
	var r: Dictionary = k.run({"action": "slotpool_acquire"})
	if not bool(r.get("ok", false)): return "slotpool_acquire : " + String(r.get("error", ""))
	return ""
func test_slotpool_release() -> String:
	var k: SlotPool = SlotPool.new()
	var r: Dictionary = k.run({"slot": "0", "action": "slotpool_release"})
	if not bool(r.get("ok", false)): return "slotpool_release : " + String(r.get("error", ""))
	return ""
func test_capacites() -> String:
	var k: SlotPool = SlotPool.new()
	var r: Dictionary = k.run({"action": "capacites"})
	if not bool(r.get("ok", false)): return "capacites : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("plafond"): return "err plafond"
	if not String(r.get("resultat", "")).contains("refus"): return "err refus"
	return ""
func test_version() -> String:
	var k: SlotPool = SlotPool.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: SlotPool = SlotPool.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: SlotPool = SlotPool.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	var k: SlotPool = SlotPool.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)):
		return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: SlotPool = SlotPool.new()
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	var k: SlotPool = SlotPool.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	var k: SlotPool = SlotPool.new()
	k.run({"action": "slotpool_acquire"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_determinisme() -> String:
	var k1: SlotPool = SlotPool.new()
	var r1: Dictionary = k1.run({"action": "slotpool_acquire"})
	var k2: SlotPool = SlotPool.new()
	var r2: Dictionary = k2.run({"action": "slotpool_acquire"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
