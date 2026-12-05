extends RefCounted
func test_planreview_run() -> String:
	var k: PlanReview = PlanReview.new()
	var r: Dictionary = k.run({"plan": "cadrage;prototype;tests", "action": "planreview_run"})
	if not bool(r.get("ok", false)): return "planreview_run : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plan revu"):
		return "planreview_run : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_planreport() -> String:
	var k: PlanReview = PlanReview.new()
	k.run({"plan": "cadrage;prototype;tests", "action": "planreview_run"})
	var r: Dictionary = k.run({"action": "planreport"})
	if not bool(r.get("ok", false)): return "planreport : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("rapport de revue"):
		return "planreport : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: PlanReview = PlanReview.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: PlanReview = PlanReview.new()
	k.run({"plan": "cadrage;prototype;tests", "action": "planreview_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: PlanReview = PlanReview.new()
	k.run({"plan": "cadrage;prototype;tests", "action": "planreview_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-813"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: PlanReview = PlanReview.new()
	k.run({"plan": "cadrage;prototype;tests", "action": "planreview_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "planreview_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: PlanReview = PlanReview.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-813"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: PlanReview = PlanReview.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["planreview_run", "planreport", "configurer", "journal", "export_etat", "recherche"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: PlanReview = PlanReview.new()
	k.run({"plan": "cadrage;prototype;tests", "action": "planreview_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: PlanReview = PlanReview.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: PlanReview = PlanReview.new()
	k.run({"plan": "cadrage;prototype;tests", "action": "planreview_run"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: PlanReview = PlanReview.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: PlanReview = PlanReview.new()
	var r1: Dictionary = k1.run({"plan": "cadrage;prototype;tests", "action": "planreview_run"})
	var k2: PlanReview = PlanReview.new()
	var r2: Dictionary = k2.run({"plan": "cadrage;prototype;tests", "action": "planreview_run"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: PlanReview = PlanReview.new()
	k.run({"plan": "cadrage;prototype;tests", "action": "planreview_run"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
