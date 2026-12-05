extends RefCounted
func test_modelduel_run() -> String:
	var k: ModelDuel = ModelDuel.new()
	var r: Dictionary = k.run({"modeles": "alpha,beta", "prompt": "resumer un journal", "action": "modelduel_run"})
	if not bool(r.get("ok", false)): return "modelduel_run : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("duel"):
		return "modelduel_run : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_modelduel_vote() -> String:
	var k: ModelDuel = ModelDuel.new()
	k.run({"modeles": "alpha,beta", "prompt": "resumer un journal", "action": "modelduel_run"})
	var r: Dictionary = k.run({"vainqueur": "alpha", "action": "modelduel_vote"})
	if not bool(r.get("ok", false)): return "modelduel_vote : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("vote enregistre"):
		return "modelduel_vote : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: ModelDuel = ModelDuel.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: ModelDuel = ModelDuel.new()
	k.run({"modeles": "alpha,beta", "prompt": "resumer un journal", "action": "modelduel_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: ModelDuel = ModelDuel.new()
	k.run({"modeles": "alpha,beta", "prompt": "resumer un journal", "action": "modelduel_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-825"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: ModelDuel = ModelDuel.new()
	k.run({"modeles": "alpha,beta", "prompt": "resumer un journal", "action": "modelduel_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "modelduel_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: ModelDuel = ModelDuel.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-825"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: ModelDuel = ModelDuel.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["modelduel_run", "modelduel_vote", "configurer", "journal", "export_etat", "recherche"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: ModelDuel = ModelDuel.new()
	k.run({"modeles": "alpha,beta", "prompt": "resumer un journal", "action": "modelduel_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: ModelDuel = ModelDuel.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: ModelDuel = ModelDuel.new()
	k.run({"modeles": "alpha,beta", "prompt": "resumer un journal", "action": "modelduel_run"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: ModelDuel = ModelDuel.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: ModelDuel = ModelDuel.new()
	var r1: Dictionary = k1.run({"modeles": "alpha,beta", "prompt": "resumer un journal", "action": "modelduel_run"})
	var k2: ModelDuel = ModelDuel.new()
	var r2: Dictionary = k2.run({"modeles": "alpha,beta", "prompt": "resumer un journal", "action": "modelduel_run"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: ModelDuel = ModelDuel.new()
	k.run({"modeles": "alpha,beta", "prompt": "resumer un journal", "action": "modelduel_run"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
