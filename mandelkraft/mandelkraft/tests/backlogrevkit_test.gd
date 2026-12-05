extends RefCounted
func test_backlogrev_sort() -> String:
	var k: BacklogRev = BacklogRev.new()
	var r: Dictionary = k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	if not bool(r.get("ok", false)): return "backlogrev_sort : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("backlog trie"):
		return "backlogrev_sort : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_backlogrev_prune() -> String:
	var k: BacklogRev = BacklogRev.new()
	k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	var r: Dictionary = k.run({"seuil": "0", "action": "backlogrev_prune"})
	if not bool(r.get("ok", false)): return "backlogrev_prune : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("prune"):
		return "backlogrev_prune : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: BacklogRev = BacklogRev.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: BacklogRev = BacklogRev.new()
	k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: BacklogRev = BacklogRev.new()
	k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-816"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: BacklogRev = BacklogRev.new()
	k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "backlogrev_sort"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: BacklogRev = BacklogRev.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-816"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: BacklogRev = BacklogRev.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["backlogrev_sort", "backlogrev_prune", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: BacklogRev = BacklogRev.new()
	k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: BacklogRev = BacklogRev.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: BacklogRev = BacklogRev.new()
	k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: BacklogRev = BacklogRev.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: BacklogRev = BacklogRev.new()
	var r1: Dictionary = k1.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	var k2: BacklogRev = BacklogRev.new()
	var r2: Dictionary = k2.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: BacklogRev = BacklogRev.new()
	k.run({"items": "moteur:8:2:1,sonde:5:1:3,obs_vieux:2:1:1", "action": "backlogrev_sort"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
