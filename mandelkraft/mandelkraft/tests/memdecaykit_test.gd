extends RefCounted
func test_memdecay_scan() -> String:
	var k: MemDecay = MemDecay.new()
	var r: Dictionary = k.run({"souvenirs": "diagnostic:0.9,archive_ancienne:0.1", "action": "memdecay_scan"})
	if not bool(r.get("ok", false)): return "memdecay_scan : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("scannes"):
		return "memdecay_scan : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_memdecay_archive() -> String:
	var k: MemDecay = MemDecay.new()
	k.run({"souvenirs": "diagnostic:0.9,archive_ancienne:0.1", "action": "memdecay_scan"})
	var r: Dictionary = k.run({"seuil": "0.5", "action": "memdecay_archive"})
	if not bool(r.get("ok", false)): return "memdecay_archive : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("archivage"):
		return "memdecay_archive : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: MemDecay = MemDecay.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: MemDecay = MemDecay.new()
	k.run({"souvenirs": "diagnostic:0.9,archive_ancienne:0.1", "action": "memdecay_scan"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: MemDecay = MemDecay.new()
	k.run({"souvenirs": "diagnostic:0.9,archive_ancienne:0.1", "action": "memdecay_scan"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-807"):
		return "export_etat sans version : " + String(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: MemDecay = MemDecay.new()
	k.run({"souvenirs": "diagnostic:0.9,archive_ancienne:0.1", "action": "memdecay_scan"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "memdecay_scan"})
	if not bool(r.get("ok", false)): return "recherche : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + String(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: MemDecay = MemDecay.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + String(r.get("error", ""))
	if not String(r.get("resultat", "")).contains("v9-807"):
		return "version inattendue : " + String(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: MemDecay = MemDecay.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + String(r.get("error", ""))
	for outil: String in ["memdecay_scan", "memdecay_archive", "configurer", "journal", "export_etat", "recherche"]:
		if not String(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: MemDecay = MemDecay.new()
	k.run({"souvenirs": "diagnostic:0.9,archive_ancienne:0.1", "action": "memdecay_scan"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: MemDecay = MemDecay.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: MemDecay = MemDecay.new()
	k.run({"souvenirs": "diagnostic:0.9,archive_ancienne:0.1", "action": "memdecay_scan"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: MemDecay = MemDecay.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: MemDecay = MemDecay.new()
	var r1: Dictionary = k1.run({"souvenirs": "diagnostic:0.9,archive_ancienne:0.1", "action": "memdecay_scan"})
	var k2: MemDecay = MemDecay.new()
	var r2: Dictionary = k2.run({"souvenirs": "diagnostic:0.9,archive_ancienne:0.1", "action": "memdecay_scan"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: MemDecay = MemDecay.new()
	k.run({"souvenirs": "diagnostic:0.9,archive_ancienne:0.1", "action": "memdecay_scan"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + String(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
