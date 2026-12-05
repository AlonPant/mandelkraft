extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_sans_dependance(): echecs += 1
	if not test_dependance(): echecs += 1
	if not test_auto_dependance(): echecs += 1
	if not test_cycle_direct(): echecs += 1
	if not test_cycle_long(): echecs += 1
	if not test_module_manquant(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[LINEAGEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[LINEAGEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_lineagekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Lineage:
	return Lineage.new("user://t_lineagekit/etat.json", Callable())

func test_sans_dependance() -> bool:
	var k: Lineage = _k()
	var r: Dictionary = k.run({"action": "lineage_build", "module": "a", "requiert": []})
	if not String(r.get("resultat", "")).contains("aucune dependance"):
		return false
	return true

func test_dependance() -> bool:
	var k: Lineage = _k()
	var r: Dictionary = k.run({"action": "lineage_build", "module": "b", "requiert": ["a"]})
	if not String(r.get("resultat", "")).contains("requiert : a"):
		return false
	return true

func test_auto_dependance() -> bool:
	var k: Lineage = _k()
	var r: Dictionary = k.run({"action": "lineage_build", "module": "a", "requiert": ["a"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_cycle_direct() -> bool:
	var k: Lineage = _k()
	k.run({"action": "lineage_build", "module": "b", "requiert": ["a"]})
	var r: Dictionary = k.run({"action": "lineage_build", "module": "a", "requiert": ["b"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_cycle_long() -> bool:
	var k: Lineage = _k()
	k.run({"action": "lineage_build", "module": "b", "requiert": ["a"]})
	k.run({"action": "lineage_build", "module": "c", "requiert": ["b"]})
	var r: Dictionary = k.run({"action": "lineage_build", "module": "a", "requiert": ["c"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_module_manquant() -> bool:
	var k: Lineage = _k()
	var r: Dictionary = k.run({"action": "lineage_build", "module": "", "requiert": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_lineagekit/persist.json"
	var k1: Lineage = Lineage.new(chemin_etat, Callable())
	k1.run({"action": "lineage_build", "module": "b", "requiert": ["a"]})
	var k2: Lineage = Lineage.new(chemin_etat, Callable())
	if not k2.dependances.has("b"):
		return false
	return true

func test_self_test() -> bool:
	var k: Lineage = Lineage.new("user://t_lineagekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Lineage = Lineage.new("user://t_lineagekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "lineage_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: Lineage = Lineage.new("user://t_lineagekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "lineage_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "lineage_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Lineage = Lineage.new("user://t_lineagekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "lineage_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "lineage_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
