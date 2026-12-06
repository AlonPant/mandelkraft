extends RefCounted
func test_welcomepack_run() -> String:
	var k: WelcomePack = WelcomePack.new()
	var r: Dictionary = k.run({"action": "welcomepack_run"})
	if not bool(r.get("ok", false)): return "welcomepack_run : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("(4 etape(s))"):
		return "welcomepack_run : resultat inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("etapes"):
		return "welcomepack_run : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_welcomepack_report() -> String:
	var k: WelcomePack = WelcomePack.new()
	var r: Dictionary = k.run({"action": "welcomepack_report"})
	if not bool(r.get("ok", false)): return "welcomepack_report : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("etapes : 4"):
		return "welcomepack_report : resultat inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("premiere : etapes"):
		return "welcomepack_report : resultat inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("derniere : rendez-vous"):
		return "welcomepack_report : resultat inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("total : 4 point(s)"):
		return "welcomepack_report : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: WelcomePack = WelcomePack.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: WelcomePack = WelcomePack.new()
	k.run({"action": "welcomepack_run"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: WelcomePack = WelcomePack.new()
	k.run({"action": "welcomepack_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-2795"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: WelcomePack = WelcomePack.new()
	k.run({"action": "welcomepack_run"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "welcomepack_run"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("welcomepack_run"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	var rf: Dictionary = k.run({"action": "action_inexistante"})
	var rj: Dictionary = k.run({"action": "recherche", "motif": "refus"})
	if not bool(rj.get("ok", false)): return "recherche : " + str(rj.get("error", ""))
	if not str(rj.get("resultat", "")).contains("refus action_inexistante"):
		return "recherche : refus non journalise : " + str(rj.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: WelcomePack = WelcomePack.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v18b-2795"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: WelcomePack = WelcomePack.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["welcomepack_run", "welcomepack_report", "configurer", "journal", "export_etat", "recherche"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: WelcomePack = WelcomePack.new()
	k.run({"action": "welcomepack_run"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	var ex: Dictionary = k.run({"action": "export_etat"})
	if not bool(ex.get("ok", false)): return "reset : export : " + str(ex.get("error", ""))
	if str(ex.get("resultat", "")).contains("cle_test"): return "reset : cle_test encore presente"
	return ""
func test_action_inconnue() -> String:
	var k: WelcomePack = WelcomePack.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: WelcomePack = WelcomePack.new()
	k.run({"action": "welcomepack_run"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: WelcomePack = WelcomePack.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: WelcomePack = WelcomePack.new()
	var r1: Dictionary = k1.run({"action": "version"})
	var k2: WelcomePack = WelcomePack.new()
	var r2: Dictionary = k2.run({"action": "version"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: WelcomePack = WelcomePack.new()
	k.run({"action": "version"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_statistiques() -> String:
	var k: WelcomePack = WelcomePack.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + str(r.get("resultat", ""))
	var k2: WelcomePack = WelcomePack.new()
	k2.run({"action": "welcomepack_run"})
	var rk: Dictionary = k2.run({"action": "statistiques"})
	if not bool(rk.get("ok", false)): return "statistiques : " + str(rk.get("error", ""))
	if not str(rk.get("resultat", "")).contains("actions : 1"):
		return "statistiques : compteur actions inattendu : " + str(rk.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: WelcomePack = WelcomePack.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("cible : 1"):
		return "paliers : cible absente : " + str(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: WelcomePack = WelcomePack.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("caracteres"):
		return "audit : caracteres absent : " + str(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: WelcomePack = WelcomePack.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("items : 4"):
		return "calibrage : items inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("mots : 4"):
		return "calibrage : mots inattendus : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("plus long : rendez-vous"):
		return "calibrage : plus long inattendu : " + str(r.get("resultat", ""))
	if not str(r.get("resultat", "")).contains("plus court : etapes"):
		return "calibrage : plus court inattendu : " + str(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: WelcomePack = WelcomePack.new()
	var r: Dictionary = k.run({"action": "calibrage", "items": ""})
	if bool(r.get("ok", true)): return "calibrage : items vides acceptes"
	return ""
func test_actions_complete() -> String:
	var k: WelcomePack = WelcomePack.new()
	for a: String in ["welcomepack_run", "welcomepack_report", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if bool(r.get("ok", false)):
			if str(r.get("resultat", "")).strip_edges() == "":
				return "action " + a + " : resultat vide"
			continue
		if str(r.get("error", "")) == "":
			return "action " + a + " refuse sans erreur"
		var trouve: bool = false
		var j: int = 0
		while j < k.journal.size():
			if str(k.journal[j]).contains("refus " + a):
				trouve = true
				break
			j += 1
		if not trouve:
			return "action " + a + " refuse sans journalisation"
	return ""
func test_export_json() -> String:
	var k: WelcomePack = WelcomePack.new()
	k.run({"action": "welcomepack_run"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_json : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("\"version\""):
		return "export_json : cle version absente"
	if not str(r.get("resultat", "")).contains("\"actions\":1"):
		return "export_json : compteur actions absent : " + str(r.get("resultat", ""))
	return ""
func test_journal_borne() -> String:
	var k: WelcomePack = WelcomePack.new()
	var i: int = 0
	while i < 70:
		k.run({"action": "journal"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_recherche_vide() -> String:
	var k: WelcomePack = WelcomePack.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": ""})
	if bool(r.get("ok", true)): return "recherche : motif vide accepte"
	return ""
func test_double_reset() -> String:
	var k: WelcomePack = WelcomePack.new()
	k.run({"action": "configurer", "cle": "c", "valeur": "v"})
	k.reset_etat()
	k.reset_etat()
	if not k.config.is_empty(): return "double reset : config non vide"
	if not k.entrees.is_empty(): return "double reset : entrees non vides"
	return ""
func test_plafond() -> String:
	var k: WelcomePack = WelcomePack.new()
	var longu: String = "x"
	var j: int = 0
	while j < 199:
		longu += "x|"
		j += 1
	var r: Dictionary = k.run({"action": "calibrage", "items": longu})
	if bool(r.get("ok", true)): return "plafond non enforce"
	return ""

