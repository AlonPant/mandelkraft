extends RefCounted
func test_promptlint_check() -> String:
	var k: PromptLint = PromptLint.new()
	var r: Dictionary = k.run({"prompt": "Ne jamais ne rien oublier", "action": "promptlint_check"})
	if not bool(r.get("ok", false)): return "promptlint_check : " + String(r.get("error", ""))
	return ""
func test_capacites() -> String:
	var k: PromptLint = PromptLint.new()
	var r: Dictionary = k.run({"action": "capacites"})
	if not bool(r.get("ok", false)): return "capacites : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("plafond"): return "err plafond"
	if not String(r.get("resultat", "")).contains("refus"): return "err refus"
	return ""
func test_version() -> String:
	var k: PromptLint = PromptLint.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	return ""
func test_aide() -> String:
	var k: PromptLint = PromptLint.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	return ""
func test_reset() -> String:
	var k: PromptLint = PromptLint.new()
	var r: Dictionary = k.run({"action": "reset"})
	if not bool(r.get("ok", false)): return "reset : " + String(r.get("error", ""))
	return ""
func test_action_inconnue() -> String:
	var k: PromptLint = PromptLint.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: PromptLint = PromptLint.new()
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	if not t.contains("stats"):
		return "rapport sans stats"
	return ""
func test_self_test() -> String:
	var k: PromptLint = PromptLint.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_stats() -> String:
	var k: PromptLint = PromptLint.new()
	k.run({"prompt": "Ne jamais ne rien oublier", "action": "promptlint_check"})
	k.run({"action": "action_inexistante"})
	if int(k.stats["actions"]) < 1:
		return "compteur actions inactif"
	if int(k.stats["refus"]) < 1:
		return "compteur refus inactif"
	return ""
func test_determinisme() -> String:
	var k1: PromptLint = PromptLint.new()
	var r1: Dictionary = k1.run({"prompt": "Ne jamais ne rien oublier", "action": "promptlint_check"})
	var k2: PromptLint = PromptLint.new()
	var r2: Dictionary = k2.run({"prompt": "Ne jamais ne rien oublier", "action": "promptlint_check"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
