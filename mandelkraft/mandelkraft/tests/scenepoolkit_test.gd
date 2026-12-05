extends RefCounted
func test_scenepool_acquire() -> String:
	var k: ScenePool = ScenePool.new()
	var r: Dictionary = k.run({"type": "ennemi", "action": "scenepool_acquire"})
	if not bool(r.get("ok", false)): return "scenepool_acquire : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("instance acquise"):
		return "scenepool_acquire : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_scenepool_release() -> String:
	var k: ScenePool = ScenePool.new()
	k.run({"type": "ennemi", "action": "scenepool_acquire"})
	var r: Dictionary = k.run({"type": "ennemi", "action": "scenepool_release"})
	if not bool(r.get("ok", false)): return "scenepool_release : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("instance restituee"):
		return "scenepool_release : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_configurer() -> String:
	var k: ScenePool = ScenePool.new()
	var r: Dictionary = k.run({"action": "configurer", "cle": "mode", "valeur": "strict"})
	if not bool(r.get("ok", false)): return "configurer : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("mode = strict"):
		return "configurer : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_journal() -> String:
	var k: ScenePool = ScenePool.new()
	k.run({"type": "ennemi", "action": "scenepool_acquire"})
	var r: Dictionary = k.run({"action": "journal"})
	if not bool(r.get("ok", false)): return "journal : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("evenement"):
		return "journal : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_export_etat() -> String:
	var k: ScenePool = ScenePool.new()
	k.run({"type": "ennemi", "action": "scenepool_acquire"})
	var r: Dictionary = k.run({"action": "export_etat"})
	if not bool(r.get("ok", false)): return "export_etat : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-881"):
		return "export_etat sans version : " + str(r.get("resultat", ""))
	return ""
func test_recherche() -> String:
	var k: ScenePool = ScenePool.new()
	k.run({"type": "ennemi", "action": "scenepool_acquire"})
	var r: Dictionary = k.run({"action": "recherche", "motif": "scenepool_acquire"})
	if not bool(r.get("ok", false)): return "recherche : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("correspondance"):
		return "recherche : resultat inattendu : " + str(r.get("resultat", ""))
	return ""
func test_version() -> String:
	var k: ScenePool = ScenePool.new()
	var r: Dictionary = k.run({"action": "version"})
	if not bool(r.get("ok", false)): return "version : " + str(r.get("error", ""))
	if not str(r.get("resultat", "")).contains("v9-881"):
		return "version inattendue : " + str(r.get("resultat", ""))
	return ""
func test_aide() -> String:
	var k: ScenePool = ScenePool.new()
	var r: Dictionary = k.run({"action": "aide"})
	if not bool(r.get("ok", false)): return "aide : " + str(r.get("error", ""))
	for outil: String in ["scenepool_acquire", "scenepool_release", "configurer", "journal", "export_etat", "recherche"]:
		if not str(r.get("resultat", "")).contains(outil):
			return "aide sans " + outil
	return ""
func test_reset() -> String:
	var k: ScenePool = ScenePool.new()
	k.run({"type": "ennemi", "action": "scenepool_acquire"})
	k.run({"action": "configurer", "cle": "cle_test", "valeur": "v"})
	var t: String = k.reset_etat()
	if t != "etat reinitialise":
		return "reset : " + t
	return ""
func test_action_inconnue() -> String:
	var k: ScenePool = ScenePool.new()
	var r: Dictionary = k.run({"action": "action_inexistante"})
	if bool(r.get("ok", true)): return "action inconnue acceptee"
	return ""
func test_rapport() -> String:
	var k: ScenePool = ScenePool.new()
	k.run({"type": "ennemi", "action": "scenepool_acquire"})
	var t: String = k.rapport()
	if t.strip_edges() == "":
		return "rapport vide"
	for marqueur: String in ["stats", "journal", "outils disponibles"]:
		if not t.contains(marqueur):
			return "rapport sans " + marqueur
	return ""
func test_self_test() -> String:
	var k: ScenePool = ScenePool.new()
	var t: String = k.self_test()
	if t != "":
		return "self_test : " + t
	return ""
func test_determinisme() -> String:
	var k1: ScenePool = ScenePool.new()
	var r1: Dictionary = k1.run({"type": "ennemi", "action": "scenepool_acquire"})
	var k2: ScenePool = ScenePool.new()
	var r2: Dictionary = k2.run({"type": "ennemi", "action": "scenepool_acquire"})
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "determinisme : appel en echec"
	if str(r1.get("resultat", "")) != str(r2.get("resultat", "")):
		return "determinisme : resultats differents"
	return ""
func test_stats() -> String:
	var k: ScenePool = ScenePool.new()
	k.run({"type": "ennemi", "action": "scenepool_acquire"})
	if int(k.stats["actions"]) != 1:
		return "stats : actions = " + str(k.stats["actions"])
	if k.journal.is_empty():
		return "stats : journal vide"
	return ""
