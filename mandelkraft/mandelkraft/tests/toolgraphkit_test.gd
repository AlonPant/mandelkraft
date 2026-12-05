extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_aretes_comptees(): echecs += 1
	if not test_frequence(): echecs += 1
	if not test_apples_ensemble(): echecs += 1
	if not test_sequence_vide(): echecs += 1
	if not test_singleton(): echecs += 1
	if not test_rapport(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TOOLGRAPHKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TOOLGRAPHKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_toolgraphkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ToolGraph:
	return ToolGraph.new("user://t_toolgraphkit/etat.json", Callable())

func test_aretes_comptees() -> bool:
	var k: ToolGraph = _k()
	k.run({"action": "toolgraph_build", "sequence": ["a", "b", "c"]})
	if not k.aretes.has("a -> b") or not k.aretes.has("b -> c"):
		return false
	return true

func test_frequence() -> bool:
	var k: ToolGraph = _k()
	k.run({"action": "toolgraph_build", "sequence": ["a", "b"]})
	k.run({"action": "toolgraph_build", "sequence": ["a", "b"]})
	if int(k.aretes.get("a -> b", 0)) != 2:
		return false
	return true

func test_apples_ensemble() -> bool:
	var k: ToolGraph = _k()
	var r: Dictionary = k.run({"action": "toolgraph_build", "sequence": ["a", "b", "a"]})
	if not String(r.get("resultat", "")).contains("a, b"):
		return false
	return true

func test_sequence_vide() -> bool:
	var k: ToolGraph = _k()
	var r: Dictionary = k.run({"action": "toolgraph_build", "sequence": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_singleton() -> bool:
	var k: ToolGraph = _k()
	var r: Dictionary = k.run({"action": "toolgraph_build", "sequence": ["solo"]})
	if not bool(r.get("ok", false)) or int(r.get("aretes", 0)) != 0:
		return false
	return true

func test_rapport() -> bool:
	var k: ToolGraph = _k()
	k.run({"action": "toolgraph_build", "sequence": ["a", "b"]})
	var texte: String = k.rapport()
	if not texte.contains("a -> b (1x)"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_toolgraphkit/persist.json"
	var k1: ToolGraph = ToolGraph.new(chemin_etat, Callable())
	k1.run({"action": "toolgraph_build", "sequence": ["x", "y"]})
	var k2: ToolGraph = ToolGraph.new(chemin_etat, Callable())
	if int(k2.aretes.get("x -> y", 0)) != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: ToolGraph = ToolGraph.new("user://t_toolgraphkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ToolGraph = ToolGraph.new("user://t_toolgraphkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "toolgraph_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ToolGraph = ToolGraph.new("user://t_toolgraphkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "toolgraph_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "toolgraph_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ToolGraph = ToolGraph.new("user://t_toolgraphkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "toolgraph_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "toolgraph_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
