extends RefCounted
func test_incident_declare() -> String:
	var k: Incident = Incident.new()
	var r: Dictionary = k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	if not bool(r.get("ok", false)): return "incident_declare : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("incident declare"):
		return "incident_declare : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_incident_track() -> String:
	var k: Incident = Incident.new()
	k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	var r: Dictionary = k.run({"titre": "plantage ui", "statut": "resolu", "action": "incident_track"})
	if not bool(r.get("ok", false)): return "incident_track : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("statut resolu"):
		return "incident_track : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: Incident = Incident.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: Incident = Incident.new()
	k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: Incident = Incident.new()
	k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-839"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: Incident = Incident.new()
	k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "incident_declare"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: Incident = Incident.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-839"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: Incident = Incident.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["incident_declare", "incident_track", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: Incident = Incident.new()
	k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: Incident = Incident.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: Incident = Incident.new()
	k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: Incident = Incident.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: Incident = Incident.new()
	var r1: Dictionary = k1.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	var k2: Incident = Incident.new()
	var r2: Dictionary = k2.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: Incident = Incident.new()
	k.run({"titre": "plantage ui", "gravite": "majeure", "action": "incident_declare"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
