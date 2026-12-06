extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_scene_coherente(): echecs += 1
	if not test_noeud_absent(): echecs += 1
	if not test_connexion_invalide(): echecs += 1
	if not test_rapport_par_scene(): echecs += 1
	if not test_check_vide(): echecs += 1
	if not test_plafond(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[SCENEPARITYKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[SCENEPARITYKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_sceneparitykit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> SceneParity:
	return SceneParity.new("user://t_sceneparitykit/etat.json", Callable())

func test_scene_coherente() -> bool:
	var k: SceneParity = _k()
	var r: Dictionary = k.run({"action": "sceneparity_check", "scenes": {"a.tscn": {"noeuds": ["Root"], "references": ["Root"], "connexions": []}}})
	if int(r.get("alertes", []).size()) != 0:
		return false
	return true

func test_noeud_absent() -> bool:
	var k: SceneParity = _k()
	var r: Dictionary = k.run({"action": "sceneparity_check", "scenes": {"a.tscn": {"noeuds": ["Root"], "references": ["Root/X"], "connexions": []}}})
	if int(r.get("alertes", []).size()) != 1:
		return false
	return true

func test_connexion_invalide() -> bool:
	var k: SceneParity = _k()
	var r: Dictionary = k.run({"action": "sceneparity_check", "scenes": {"a.tscn": {"noeuds": ["Root"], "references": [], "connexions": ["Root/X:pressed"]}}})
	if int(r.get("alertes", []).size()) != 1:
		return false
	return true

func test_rapport_par_scene() -> bool:
	var k: SceneParity = _k()
	var r: Dictionary = k.run({"action": "sceneparity_check", "scenes": {"a.tscn": {"noeuds": ["Root"], "references": [], "connexions": []}, "b.tscn": {"noeuds": ["R"], "references": [], "connexions": []}}})
	if not str(r.get("resultat", "")).contains("scenes : 2/"):
		return false
	return true

func test_check_vide() -> bool:
	var k: SceneParity = _k()
	var r: Dictionary = k.run({"action": "sceneparity_check", "scenes": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_plafond() -> bool:
	var k: SceneParity = _k()
	var scenes: Dictionary = {}
	for i: int in range(100):
		scenes["s" + str(i) + ".tscn"] = {"noeuds": ["R"], "references": [], "connexions": []}
	var r: Dictionary = k.run({"action": "sceneparity_check", "scenes": scenes})
	if not str(r.get("resultat", "")).contains("scenes : " + str(SceneParity.PLAFOND_SCENES) + "/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_sceneparitykit/persist.json"
	var k1: SceneParity = SceneParity.new(chemin_etat, Callable())
	k1.run({"action": "sceneparity_check", "scenes": {"a.tscn": {"noeuds": ["R"], "references": [], "connexions": []}}})
	var k2: SceneParity = SceneParity.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: SceneParity = SceneParity.new("user://t_sceneparitykit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: SceneParity = SceneParity.new("user://t_sceneparitykit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "sceneparity_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: SceneParity = SceneParity.new("user://t_sceneparitykit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "sceneparity_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "sceneparity_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: SceneParity = SceneParity.new("user://t_sceneparitykit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "sceneparity_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "sceneparity_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
