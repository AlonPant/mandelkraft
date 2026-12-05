extends RefCounted
func test_slippage_track() -> String:
	var k: Slippage = Slippage.new()
	var r: Dictionary = k.run({"jalon": "prototype", "jours": "12", "action": "slippage_track"})
	if not bool(r.get("ok", false)): return "slippage_track : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("derive journalisee"):
		return "slippage_track : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_slippage_alert() -> String:
	var k: Slippage = Slippage.new()
	k.run({"jalon": "prototype", "jours": "12", "action": "slippage_track"})
	var r: Dictionary = k.run({"seuil": "7", "action": "slippage_alert"})
	if not bool(r.get("ok", false)): return "slippage_alert : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("alertes"):
		return "slippage_alert : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: Slippage = Slippage.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Slippage = Slippage.new()
	k.run({"jalon": "prototype", "jours": "12", "action": "slippage_track"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Slippage = Slippage.new()
	k.run({"jalon": "prototype", "jours": "12", "action": "slippage_track"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-819"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: Slippage = Slippage.new()
	k.run({"jalon": "prototype", "jours": "12", "action": "slippage_track"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "slippage_track"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Slippage = Slippage.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-819"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Slippage = Slippage.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["slippage_track", "slippage_alert", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Slippage = Slippage.new()
	k.run({"jalon": "prototype", "jours": "12", "action": "slippage_track"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: Slippage = Slippage.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Slippage = Slippage.new()
	k.run({"jalon": "prototype", "jours": "12", "action": "slippage_track"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Slippage = Slippage.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: Slippage = Slippage.new()
	var r1: Dictionary = k1.run({"jalon": "prototype", "jours": "12", "action": "slippage_track"})
	var k2: Slippage = Slippage.new()
	var r2: Dictionary = k2.run({"jalon": "prototype", "jours": "12", "action": "slippage_track"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Slippage = Slippage.new()
	k.run({"jalon": "prototype", "jours": "12", "action": "slippage_track"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
