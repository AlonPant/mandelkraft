extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_sous_seuils(): echecs += 1
	if not test_noeuds_seuil(): echecs += 1
	if not test_taille_seuil(): echecs += 1
	if not test_rapport_par_scene(): echecs += 1
	if not test_rapport_vide(): echecs += 1
	if not test_plafond(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[SCENEMETRICSKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[SCENEMETRICSKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_scenemetricskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> SceneMetrics:
	return SceneMetrics.new("user://t_scenemetricskit/etat.json", Callable())

func test_sous_seuils() -> bool:
	var k: SceneMetrics = _k()
	var r: Dictionary = k.run({"action": "scenemetrics_report", "scenes": {"a": {"noeuds": 5, "ressources": 1, "taille": 100, "profondeur": 2}}})
	if int(r.get("depassements", []).size()) != 0:
		return false
	return true

func test_noeuds_seuil() -> bool:
	var k: SceneMetrics = _k()
	var r: Dictionary = k.run({"action": "scenemetrics_report", "scenes": {"a": {"noeuds": 200, "ressources": 1, "taille": 100, "profondeur": 2}}})
	if int(r.get("depassements", []).size()) != 1:
		return false
	return true

func test_taille_seuil() -> bool:
	var k: SceneMetrics = _k()
	var r: Dictionary = k.run({"action": "scenemetrics_report", "scenes": {"a": {"noeuds": 1, "ressources": 1, "taille": 999999, "profondeur": 2}}})
	if int(r.get("depassements", []).size()) != 1:
		return false
	return true

func test_rapport_par_scene() -> bool:
	var k: SceneMetrics = _k()
	var r: Dictionary = k.run({"action": "scenemetrics_report", "scenes": {"a": {"noeuds": 1, "ressources": 0, "taille": 10, "profondeur": 1}, "b": {"noeuds": 2, "ressources": 0, "taille": 20, "profondeur": 1}}})
	if not str(r.get("resultat", "")).contains("scenes : 2/"):
		return false
	return true

func test_rapport_vide() -> bool:
	var k: SceneMetrics = _k()
	var r: Dictionary = k.run({"action": "scenemetrics_report", "scenes": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_plafond() -> bool:
	var k: SceneMetrics = _k()
	var scenes: Dictionary = {}
	for i: int in range(100):
		scenes["s" + str(i)] = {"noeuds": 1, "ressources": 0, "taille": 1, "profondeur": 1}
	var r: Dictionary = k.run({"action": "scenemetrics_report", "scenes": scenes})
	if not str(r.get("resultat", "")).contains("scenes : " + str(SceneMetrics.PLAFOND_SCENES) + "/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_scenemetricskit/persist.json"
	var k1: SceneMetrics = SceneMetrics.new(chemin_etat, Callable())
	k1.run({"action": "scenemetrics_report", "scenes": {"a": {"noeuds": 1, "ressources": 0, "taille": 1, "profondeur": 1}}})
	var k2: SceneMetrics = SceneMetrics.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: SceneMetrics = SceneMetrics.new("user://t_scenemetricskit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: SceneMetrics = SceneMetrics.new("user://t_scenemetricskit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "scenemetrics_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: SceneMetrics = SceneMetrics.new("user://t_scenemetricskit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "scenemetrics_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "scenemetrics_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: SceneMetrics = SceneMetrics.new("user://t_scenemetricskit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "scenemetrics_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "scenemetrics_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
