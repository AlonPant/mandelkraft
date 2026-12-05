extends RefCounted
func test_turnpack_build() -> String:
	var k: TurnPack = TurnPack.new()
	var r: Dictionary = k.run({"systeme": "s", "contexte": "c", "consigne": "f", "action": "turnpack_build"})
	if not bool(r.get("ok", false)): return "turnpack_build : " + String(r.get("error", ""))
	return ""
func test_turnpack_diff() -> String:
	var k: TurnPack = TurnPack.new()
	var r: Dictionary = k.run({"empreinte_a": "aa", "empreinte_b": "aa", "action": "turnpack_diff"})
	if not bool(r.get("ok", false)): return "turnpack_diff : " + String(r.get("error", ""))
	return ""
func test_version() -> String:
	var k: TurnPack = TurnPack.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: TurnPack = TurnPack.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: TurnPack = TurnPack.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	var k: TurnPack = TurnPack.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: TurnPack = TurnPack.new()
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	var k: TurnPack = TurnPack.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	var k: TurnPack = TurnPack.new()
	k.run({"systeme": "s", "contexte": "c", "consigne": "f", "action": "turnpack_build"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_determinisme() -> String:
	var k1: TurnPack = TurnPack.new()
	var r1: Dictionary = k1.run({"systeme": "s", "contexte": "c", "consigne": "f", "action": "turnpack_build"})
	var k2: TurnPack = TurnPack.new()
	var r2: Dictionary = k2.run({"systeme": "s", "contexte": "c", "consigne": "f", "action": "turnpack_build"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
