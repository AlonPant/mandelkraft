extends RefCounted
func test_msgqueue_push() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var r: Dictionary = k.run({"action": "msgqueue_push"})
	if not bool(r.get("ok", false)): return "msgqueue_push : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).strip_edges() == "":
		return "msgqueue_push : resultat vide"
	var r2: Dictionary = k.run({"action": "msgqueue_push", "valeur": "msgqueuekit_fiche"})
	if not bool(r2.get("ok", false)): return "msgqueue_push cible : " + String(r2.get("error", ""))
	if not String(r2.get("resultat", "")).contains("effet"):
		return "msgqueue_push : effet absent : " + String(r2.get("resultat", ""))
	return ""
func test_msgqueue_report() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var r: Dictionary = k.run({"action": "msgqueue_report"})
	if not bool(r.get("ok", false)): return "msgqueue_report : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).strip_edges() == "":
		return "msgqueue_report : resultat vide"
	if not String(r.get("resultat", "")).contains("effet"):
		return "msgqueue_report : effet absent : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	k.run({"action": "msgqueue_push"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	k.run({"action": "msgqueue_push"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-2650"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_export_json() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	k.run({"action": "msgqueue_push"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if String(r.get("resultat", "")).substr(0, 1) != "{":
		return "export_etat : JSON inattendu"
	return ""
func test_recherche() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	k.run({"action": "msgqueue_push"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "msgqueue_push"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("msgqueue_push"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	var rf: Dictionary = k.run({"action": "action_inexistante"})
	var rj: Dictionary = k.run({"action": "recherche", "motif": "refus"})
	if not bool(rj.get("ok", false)): return "recherche : " + String(rj.get("error", ""))
	if not String(rj.get("resultat", "")).contains("refus action_inexistante"):
		return "recherche : refus non journalise : " + String(rj.get("resultat", ""))
	return ""
func test_recherche_vide() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var r: Dictionary = k.run({"action": "recherche", "motif": "zz_inexistant_zz"})
	if not bool(r.get("ok", false)): return "recherche vide : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("0 correspondance(s)"):
		return "recherche vide : comptage inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v18b-2650"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["msgqueue_push", "msgqueue_report", "configurer", "journal", "statistiques", "paliers", "audit", "calibrage", "export_etat", "recherche", "reset", "version"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	k.run({"action": "msgqueue_push"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var rep: String = k.reset_etat()
	if rep != "etat reinitialise":
		return "reset : " + rep
	var ex: Dictionary = k.run({"action": "export_etat"})
	if not bool(ex.get("ok", false)): return "reset : export : " + String(ex.get("error", ""))
	if String(ex.get("resultat", "")).contains("cle_test"): return "reset : cle_test encore presente"
	return ""
	return ""
func test_double_reset() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var rep1: String = k.reset_etat()
	var rep2: String = k.reset_etat()
	if rep1 != "etat reinitialise" or rep2 != "etat reinitialise":
		return "double reset : " + rep1 + " / " + rep2
	return ""
func test_action_inconnue() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	k.run({"action": "msgqueue_push"})
	var rep: String = k.rapport()
	if rep.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles", "domaine", "fiche", "v18b-"]:
		if not rep.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var rep: String = k.self_test()
	if rep != "":
		return "self_test : " + rep
	return ""
func test_determinisme() -> String:
	var k1: MsgQueueKit = MsgQueueKit.new()
	var r1: Dictionary = k1.run({"action": "msgqueue_push"})
	var k2: MsgQueueKit = MsgQueueKit.new()
	var r2: Dictionary = k2.run({"action": "msgqueue_push"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	k.run({"action": "msgqueue_push"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
func test_journal_borne() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var n: int = 70
	var i: int = 0
	while i < n:
		k.run({"action": "version"})
		i += 1
	if k.journal.size() > 64:
		return "journal non borne : " + str(k.journal.size())
	return ""
func test_statistiques() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var r: Dictionary = k.run({"action": "statistiques"})
	if not bool(r.get("ok", false)): return "statistiques : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("actions : 0"):
		return "statistiques : compteur inattendu : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("taux de reussite : 0 %"):
		return "statistiques : taux inattendu : " + String(r.get("resultat", ""))
	var k2: MsgQueueKit = MsgQueueKit.new()
	k2.run({"action": "msgqueue_push"})
	var rk: Dictionary = k2.run({"action": "statistiques"})
	if not bool(rk.get("ok", false)): return "statistiques 2 : " + String(rk.get("error", ""))
	if not String(rk.get("resultat", "")).contains("actions : 1"):
		return "statistiques : compteur actions inattendu : " + String(rk.get("resultat", ""))
	return ""
func test_paliers() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var r: Dictionary = k.run({"action": "paliers"})
	if not bool(r.get("ok", false)): return "paliers : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("plafond : 128"):
		return "paliers : plafond absent : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("fiche : "):
		return "paliers : fiche absente : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("commande : /"):
		return "paliers : commande absente : " + String(r.get("resultat", ""))
	return ""
func test_audit() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var r: Dictionary = k.run({"action": "audit"})
	if not bool(r.get("ok", false)): return "audit : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("tout conforme"):
		return "audit : verifications incompletes : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("caracteres"):
		return "audit : caracteres absent : " + String(r.get("resultat", ""))
	return ""
func test_calibrage() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var r: Dictionary = k.run({"action": "calibrage"})
	if not bool(r.get("ok", false)): return "calibrage : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("items : 3"):
		return "calibrage : items inattendus : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("mots : 8"):
		return "calibrage : mots inattendus : " + String(r.get("resultat", ""))
	if not String(r.get("resultat", "")).contains("plus court : probe alpha"):
		return "calibrage : plus court inattendu : " + String(r.get("resultat", ""))
	return ""
func test_calibrage_refus() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var r: Dictionary = k.run({"action": "calibrage", "probe": ""})
	if bool(r.get("ok", true)): return "calibrage : probe vide accepte"
	return ""
func test_actions_complete() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	for a: String in ["msgqueue_push", "msgqueue_report", "journal", "export_etat", "statistiques", "paliers", "audit", "calibrage", "aide", "version"]:
		var r: Dictionary = k.run({"action": a})
		if not bool(r.get("ok", false)):
			return "action " + a + " en echec : " + String(r.get("error", ""))
	return ""
func test_plafond() -> String:
	var k: MsgQueueKit = MsgQueueKit.new()
	var refus_vus: int = 0
	var i: int = 0
	while i < 70:
		var r: Dictionary = k.run({"action": "configurer", "cle": "cle_" + str(i), "valeur": "v"})
		if not bool(r.get("ok", false)):
			refus_vus += 1
		i += 1
	if refus_vus < 1:
		return "plafond config non enforce : " + str(refus_vus)
	return ""
