extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_cle_simple(): echecs += 1
	if not test_indice(): echecs += 1
	if not test_joker(): echecs += 1
	if not test_chemin_absent(): echecs += 1
	if not test_chemin_vide(): echecs += 1
	if not test_indice_hors_limites(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[JSONPATHKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[JSONPATHKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_jsonpathkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> JsonPath:
	return JsonPath.new("user://t_jsonpathkit/etat.json", Callable())

func test_cle_simple() -> bool:
	var k: JsonPath = _k()
	var r: Dictionary = k.run({"action": "jsonpath_query", "chemin": "a", "document": {"a": 5}})
	if String(r.get("resultat", "")) != "5":
		return false
	return true

func test_indice() -> bool:
	var k: JsonPath = _k()
	var r: Dictionary = k.run({"action": "jsonpath_query", "chemin": "l.0", "document": {"l": ["x", "y"]}})
	if String(r.get("resultat", "")) != "x":
		return false
	return true

func test_joker() -> bool:
	var k: JsonPath = _k()
	var r: Dictionary = k.run({"action": "jsonpath_query", "chemin": "d.*", "document": {"d": {"a": 1, "b": 2}}})
	if int(r.get("nb", 0)) != 2:
		return false
	return true

func test_chemin_absent() -> bool:
	var k: JsonPath = _k()
	var r: Dictionary = k.run({"action": "jsonpath_query", "chemin": "a.b", "document": {"a": 1}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_chemin_vide() -> bool:
	var k: JsonPath = _k()
	var r: Dictionary = k.run({"action": "jsonpath_query", "chemin": "", "document": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_indice_hors_limites() -> bool:
	var k: JsonPath = _k()
	var r: Dictionary = k.run({"action": "jsonpath_query", "chemin": "l.5", "document": {"l": [1]}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_jsonpathkit/persist.json"
	var k1: JsonPath = JsonPath.new(chemin_etat, Callable())
	k1.run({"action": "jsonpath_query", "chemin": "a", "document": {"a": 1}})
	var k2: JsonPath = JsonPath.new(chemin_etat, Callable())
	if k2.requetes.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: JsonPath = JsonPath.new("user://t_jsonpathkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: JsonPath = JsonPath.new("user://t_jsonpathkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "jsonpath_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: JsonPath = JsonPath.new("user://t_jsonpathkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "jsonpath_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "jsonpath_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: JsonPath = JsonPath.new("user://t_jsonpathkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "jsonpath_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "jsonpath_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
