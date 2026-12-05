extends RefCounted
func test_debrisbudget_set() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	var r: Dictionary = k.run({"action": "debrisbudget_set"})
	if not bool(r.get("ok", false)): return "debrisbudget_set : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("(3 bac(s))"):
		return "debrisbudget_set : resultat inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("atelier : 14"):
		return "debrisbudget_set : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_debrisbudget_report() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	var r: Dictionary = k.run({"action": "debrisbudget_report"})
	if not bool(r.get("ok", false)): return "debrisbudget_report : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("groupes : 3"):
		return "debrisbudget_report : resultat inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("somme totale : 29"):
		return "debrisbudget_report : resultat inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("total : 3 debris(s)"):
		return "debrisbudget_report : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	k.run({"action": "debrisbudget_set"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	k.run({"action": "debrisbudget_set"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-2748"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	k.run({"action": "debrisbudget_set"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "debrisbudget_set"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("debrisbudget_set"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	var rf: Dictionary = k.run({"action": "action_inexistante"})
	var rj: Dictionary = k.run({"action": "recherche", "motif": "refus"})
	if not bool(rj.get("ok", false)): return "recherche : " + String(rj.get("error", ""))
	if not String(rj.get("resultat", "")).contains("refus action_inexistante"):
		return "recherche : refus non journalise : " + String(rj.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-2748"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["debrisbudget_set", "debrisbudget_report", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	k.run({"action": "debrisbudget_set"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	var ex: Dictionary = k.run({"action": "export_etat"})
	if not bool(ex.get("ok", false)): return "reset : export : " + String(ex.get("error", ""))
	if String(ex.get("resultat", "")).contains("cle_test"): return "reset : cle_test encore presente"
	return ""
func test_action_inconnue() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	k.run({"action": "debrisbudget_set"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: DebrisBudget = DebrisBudget.new()
	var r1: Dictionary = k1.run({"action": "debrisbudget_set"})
	var k2: DebrisBudget = DebrisBudget.new()
	var r2: Dictionary = k2.run({"action": "debrisbudget_set"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	k.run({"action": "debrisbudget_set"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_statistiques() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + String(r.get("resultat", ""))
	var k2: DebrisBudget = DebrisBudget.new()
	k2.run({"action": "debrisbudget_set"})
	var rk: Dictionary = k2.run({"action": "statistiques"})
	if not bool(rk.get("ok", false)): return "statistiques : " + String(rk.get("error", ""))
	if not String(rk.get("resultat", "")).contains("actions : 1"):
		return "statistiques : compteur actions inattendu : " + String(rk.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("cible : 1"):
		return "paliers : cible absente : " + String(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("caracteres"):
		return "audit : caracteres absent : " + String(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("mots : 3"):
		return "calibrage : mots inattendus : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("plus long : atelier:14"):
		return "calibrage : plus long inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("plus court : limbe:6"):
		return "calibrage : plus court inattendu : " + String(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	var r: Dictionary = k.run({"action": "calibrage", "items": ""})
	if bool(r.get("ok", true)): return "calibrage : items vides acceptes"
	return ""
func test_actions_complete() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	for a: String in ["debrisbudget_set", "debrisbudget_report", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if not bool(r.get("ok", false)):
			return "actions : " + a + " refusee : " + String(r.get("error", ""))
	return ""
func test_export_json() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	k.run({"action": "debrisbudget_set"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_json : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("\"version\""):
		return "export_json : cle version absente"
	if not String(r.get("resultat", "")).contains("\"actions\":1"):
		return "export_json : compteur actions absent : " + String(r.get("resultat", ""))
	return ""
func test_journal_borne() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	var i: int = 0
	while i < 70:
		k.run({"action": "journal"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_recherche_vide() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": ""})
	if bool(r.get("ok", true)): return "recherche : motif vide accepte"
	return ""
func test_double_reset() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	k.run({"action": "configurer", "cle": "c", "valeur": "v"})
	k.reset_etat()
	k.reset_etat()
	if not k.config.is_empty(): return "double reset : config non vide"
	if not k.entrees.is_empty(): return "double reset : entrees non vides"
	return ""
func test_plafond() -> String:
	var k: DebrisBudget = DebrisBudget.new()
	var longu: String = "x"
	var j: int = 0
	while j < 199:
		longu += "x|"
		j += 1
	var r: Dictionary = k.run({"action": "calibrage", "items": longu})
	if bool(r.get("ok", true)): return "plafond non enforce"
	return ""
