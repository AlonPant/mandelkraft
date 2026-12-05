extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_ajoutes(): echecs += 1
	if not test_retires(): echecs += 1
	if not test_inchange(): echecs += 1
	if not test_incoherence_dispatch(): echecs += 1
	if not test_versions_vides(): echecs += 1
	if not test_journal(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TOOLDIFFKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TOOLDIFFKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_tooldiffkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ToolDiff:
	return ToolDiff.new("user://t_tooldiffkit/etat.json", Callable())

func test_ajoutes() -> bool:
	var k: ToolDiff = _k()
	var r: Dictionary = k.run({"action": "tooldiff_compare", "avant": ["a"], "apres": ["a", "b"]})
	if (r.get("ajoutes", []) as Array) != ["b"]:
		return false
	return true

func test_retires() -> bool:
	var k: ToolDiff = _k()
	var r: Dictionary = k.run({"action": "tooldiff_compare", "avant": ["a", "b"], "apres": ["a"]})
	if (r.get("retires", []) as Array) != ["b"]:
		return false
	return true

func test_inchange() -> bool:
	var k: ToolDiff = _k()
	var r: Dictionary = k.run({"action": "tooldiff_compare", "avant": ["a", "b"], "apres": ["a", "b"]})
	if not String(r.get("resultat", "")).contains("inchanges : 2"):
		return false
	return true

func test_incoherence_dispatch() -> bool:
	var k: ToolDiff = _k()
	var r: Dictionary = k.run({"action": "tooldiff_compare", "avant": [], "apres": ["a", "b"], "dispatch": ["a"]})
	if not String(r.get("resultat", "")).contains("INCOHERENCE") or not String(r.get("resultat", "")).contains("b"):
		return false
	return true

func test_versions_vides() -> bool:
	var k: ToolDiff = _k()
	var r: Dictionary = k.run({"action": "tooldiff_compare", "avant": [], "apres": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_journal() -> bool:
	var k: ToolDiff = _k()
	k.run({"action": "tooldiff_compare", "avant": ["a"], "apres": ["a"]})
	if k.historique.size() != 1:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_tooldiffkit/persist.json"
	var k1: ToolDiff = ToolDiff.new(chemin_etat, Callable())
	k1.run({"action": "tooldiff_compare", "avant": ["a"], "apres": ["a"]})
	var k2: ToolDiff = ToolDiff.new(chemin_etat, Callable())
	if k2.historique.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: ToolDiff = ToolDiff.new("user://t_tooldiffkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ToolDiff = ToolDiff.new("user://t_tooldiffkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "tooldiff_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ToolDiff = ToolDiff.new("user://t_tooldiffkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "tooldiff_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "tooldiff_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ToolDiff = ToolDiff.new("user://t_tooldiffkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "tooldiff_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "tooldiff_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
