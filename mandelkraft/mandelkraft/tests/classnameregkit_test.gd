extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_classe_valide(): echecs += 1
	if not test_doublon(): echecs += 1
	if not test_collision_autoload(): echecs += 1
	if not test_convention_minuscule(): echecs += 1
	if not test_convention_underscore(): echecs += 1
	if not test_scan_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[CLASSNAMEREGKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[CLASSNAMEREGKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_classnameregkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ClassNameReg:
	return ClassNameReg.new("user://t_classnameregkit/etat.json", Callable())

func test_classe_valide() -> bool:
	var k: ClassNameReg = _k()
	var r: Dictionary = k.run({"action": "classnamereg_scan", "classes": {"a": "Valide"}, "autoloads": []})
	if int(r.get("doublons", []).size()) != 0 or int(r.get("collisions", []).size()) != 0:
		return false
	return true

func test_doublon() -> bool:
	var k: ClassNameReg = _k()
	var r: Dictionary = k.run({"action": "classnamereg_scan", "classes": {"a": "X", "b": "X"}})
	if int(r.get("doublons", []).size()) != 1:
		return false
	return true

func test_collision_autoload() -> bool:
	var k: ClassNameReg = _k()
	var r: Dictionary = k.run({"action": "classnamereg_scan", "classes": {"a": "Glob"}, "autoloads": ["Glob"]})
	if int(r.get("collisions", []).size()) != 1:
		return false
	return true

func test_convention_minuscule() -> bool:
	var k: ClassNameReg = _k()
	var r: Dictionary = k.run({"action": "classnamereg_scan", "classes": {"a": "minuscule"}, "autoloads": []})
	if int(r.get("conventions", []).size()) != 1:
		return false
	return true

func test_convention_underscore() -> bool:
	var k: ClassNameReg = _k()
	var r: Dictionary = k.run({"action": "classnamereg_scan", "classes": {"a": "Ma_Classe"}, "autoloads": []})
	if int(r.get("conventions", []).size()) != 1:
		return false
	return true

func test_scan_vide() -> bool:
	var k: ClassNameReg = _k()
	var r: Dictionary = k.run({"action": "classnamereg_scan", "classes": {}, "autoloads": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_classnameregkit/persist.json"
	var k1: ClassNameReg = ClassNameReg.new(chemin_etat, Callable())
	k1.run({"action": "classnamereg_scan", "classes": {"a": "Valide"}, "autoloads": []})
	var k2: ClassNameReg = ClassNameReg.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: ClassNameReg = ClassNameReg.new("user://t_classnameregkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ClassNameReg = ClassNameReg.new("user://t_classnameregkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "classnamereg_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ClassNameReg = ClassNameReg.new("user://t_classnameregkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "classnamereg_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "classnamereg_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ClassNameReg = ClassNameReg.new("user://t_classnameregkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "classnamereg_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "classnamereg_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
