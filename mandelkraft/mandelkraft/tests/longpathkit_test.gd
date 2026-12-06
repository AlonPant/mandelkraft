extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_sous_limite(): echecs += 1
	if not test_depassement(): echecs += 1
	if not test_limite_exacte(): echecs += 1
	if not test_scan_vide(): echecs += 1
	if not test_rapport(): echecs += 1
	if not test_plafond_rapport(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[LONGPATHKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[LONGPATHKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_longpathkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> LongPath:
	return LongPath.new("user://t_longpathkit/etat.json", Callable())

func test_sous_limite() -> bool:
	var k: LongPath = _k()
	var r: Dictionary = k.run({"action": "longpath_scan", "chemins": ["a/b/c.txt"]})
	if int(r.get("depassements", []).size()) != 0:
		return false
	return true

func test_depassement() -> bool:
	var k: LongPath = _k()
	var long: String = ""
	for i: int in range(300):
		long += "x"
	var r: Dictionary = k.run({"action": "longpath_scan", "chemins": [long]})
	if int(r.get("depassements", []).size()) != 1:
		return false
	return true

func test_limite_exacte() -> bool:
	var k: LongPath = _k()
	var exact: String = ""
	for i: int in range(LongPath.LIMITE_WINDOWS):
		exact += "x"
	var r: Dictionary = k.run({"action": "longpath_scan", "chemins": [exact]})
	if int(r.get("depassements", []).size()) != 0:
		return false
	return true

func test_scan_vide() -> bool:
	var k: LongPath = _k()
	var r: Dictionary = k.run({"action": "longpath_scan", "chemins": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_rapport() -> bool:
	var k: LongPath = _k()
	k.run({"action": "longpath_scan", "chemins": ["a.txt"]})
	if not k.dernier_rapport.contains("chemins scannes : 1"):
		return false
	return true

func test_plafond_rapport() -> bool:
	var k: LongPath = _k()
	var chemins: Array = []
	for i: int in range(200):
		var long: String = ""
		for j: int in range(300):
			long += "y"
		chemins.append(long + str(i))
	k.run({"action": "longpath_scan", "chemins": chemins})
	if not k.dernier_rapport.contains("depassements (>" + str(LongPath.LIMITE_WINDOWS) + ") : " + str(LongPath.PLAFOND_RAPPORT)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_longpathkit/persist.json"
	var k1: LongPath = LongPath.new(chemin_etat, Callable())
	k1.run({"action": "longpath_scan", "chemins": ["a.txt"]})
	var k2: LongPath = LongPath.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: LongPath = LongPath.new("user://t_longpathkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: LongPath = LongPath.new("user://t_longpathkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "longpath_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: LongPath = LongPath.new("user://t_longpathkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "longpath_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "longpath_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: LongPath = LongPath.new("user://t_longpathkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "longpath_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "longpath_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
