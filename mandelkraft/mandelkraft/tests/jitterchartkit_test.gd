extends RefCounted
func test_jitterchart_run() -> String:
	var k: JitterChart = JitterChart.new()
	var r: Dictionary = k.run({"action": "jitterchart_run"})
	if not bool(r.get("ok", false)): return "jitterchart_run : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("(2 palier(s))"):
		return "jitterchart_run : resultat inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("fenetre courante"):
		return "jitterchart_run : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_jitterchart_report() -> String:
	var k: JitterChart = JitterChart.new()
	var r: Dictionary = k.run({"action": "jitterchart_report"})
	if not bool(r.get("ok", false)): return "jitterchart_report : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("rapide : 2"):
		return "jitterchart_report : resultat inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("lent : 1"):
		return "jitterchart_report : resultat inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("total : 1 mesure(s)"):
		return "jitterchart_report : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: JitterChart = JitterChart.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: JitterChart = JitterChart.new()
	k.run({"action": "jitterchart_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: JitterChart = JitterChart.new()
	k.run({"action": "jitterchart_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-2758"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: JitterChart = JitterChart.new()
	k.run({"action": "jitterchart_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "jitterchart_run"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("jitterchart_run"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	var rf: Dictionary = k.run({"action": "action_inexistante"})
	var rj: Dictionary = k.run({"action": "recherche", "motif": "refus"})
	if not bool(rj.get("ok", false)): return "recherche : " + String(rj.get("error", ""))
	if not String(rj.get("resultat", "")).contains("refus action_inexistante"):
		return "recherche : refus non journalise : " + String(rj.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: JitterChart = JitterChart.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-2758"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: JitterChart = JitterChart.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["jitterchart_run", "jitterchart_report", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: JitterChart = JitterChart.new()
	k.run({"action": "jitterchart_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	var ex: Dictionary = k.run({"action": "export_etat"})
	if not bool(ex.get("ok", false)): return "reset : export : " + String(ex.get("error", ""))
	if String(ex.get("resultat", "")).contains("cle_test"): return "reset : cle_test encore presente"
	return ""
func test_action_inconnue() -> String:
	var k: JitterChart = JitterChart.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: JitterChart = JitterChart.new()
	k.run({"action": "jitterchart_run"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: JitterChart = JitterChart.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: JitterChart = JitterChart.new()
	var r1: Dictionary = k1.run({"action": "jitterchart_run"})
	var k2: JitterChart = JitterChart.new()
	var r2: Dictionary = k2.run({"action": "jitterchart_run"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: JitterChart = JitterChart.new()
	k.run({"action": "jitterchart_run"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_statistiques() -> String:
	var k: JitterChart = JitterChart.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + String(r.get("resultat", ""))
	var k2: JitterChart = JitterChart.new()
	k2.run({"action": "jitterchart_run"})
	var rk: Dictionary = k2.run({"action": "statistiques"})
	if not bool(rk.get("ok", false)): return "statistiques : " + String(rk.get("error", ""))
	if not String(rk.get("resultat", "")).contains("actions : 1"):
		return "statistiques : compteur actions inattendu : " + String(rk.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: JitterChart = JitterChart.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("cible : 4"):
		return "paliers : cible absente : " + String(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: JitterChart = JitterChart.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("caracteres"):
		return "audit : caracteres absent : " + String(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: JitterChart = JitterChart.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("items : 1"):
		return "calibrage : items inattendus : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("mots : 6"):
		return "calibrage : mots inattendus : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("plus long : 9 3 14 7 20 5"):
		return "calibrage : plus long inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("plus court : 9 3 14 7 20 5"):
		return "calibrage : plus court inattendu : " + String(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: JitterChart = JitterChart.new()
	var r: Dictionary = k.run({"action": "calibrage", "items": ""})
	if bool(r.get("ok", true)): return "calibrage : items vides acceptes"
	return ""
func test_actions_complete() -> String:
	var k: JitterChart = JitterChart.new()
	for a: String in ["jitterchart_run", "jitterchart_report", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if not bool(r.get("ok", false)):
			return "actions : " + a + " refusee : " + String(r.get("error", ""))
	return ""
func test_export_json() -> String:
	var k: JitterChart = JitterChart.new()
	k.run({"action": "jitterchart_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_json : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("\"version\""):
		return "export_json : cle version absente"
	if not String(r.get("resultat", "")).contains("\"actions\":1"):
		return "export_json : compteur actions absent : " + String(r.get("resultat", ""))
	return ""
func test_journal_borne() -> String:
	var k: JitterChart = JitterChart.new()
	var i: int = 0
	while i < 70:
		k.run({"action": "journal"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_recherche_vide() -> String:
	var k: JitterChart = JitterChart.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": ""})
	if bool(r.get("ok", true)): return "recherche : motif vide accepte"
	return ""
func test_double_reset() -> String:
	var k: JitterChart = JitterChart.new()
	k.run({"action": "configurer", "cle": "c", "valeur": "v"})
	k.reset_etat()
	k.reset_etat()
	if not k.config.is_empty(): return "double reset : config non vide"
	if not k.entrees.is_empty(): return "double reset : entrees non vides"
	return ""
func test_plafond() -> String:
	var k: JitterChart = JitterChart.new()
	var longu: String = "x"
	var j: int = 0
	while j < 199:
		longu += "x|"
		j += 1
	var r: Dictionary = k.run({"action": "calibrage", "items": longu})
	if bool(r.get("ok", true)): return "plafond non enforce"
	return ""
