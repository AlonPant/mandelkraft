extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_non_lisible(): echecs += 1
	if not test_non_ecrivable(): echecs += 1
	if not test_sain(): echecs += 1
	if not test_scan_vide(): echecs += 1
	if not test_conseils(): echecs += 1
	if not test_plafond(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[FILELOCKDETECTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[FILELOCKDETECTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_filelockdetectkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> FileLockDetect:
	return FileLockDetect.new("user://t_filelockdetectkit/etat.json", Callable())

func test_non_lisible() -> bool:
	var k: FileLockDetect = _k()
	var r: Dictionary = k.run({"action": "filelockdetect_scan", "etats": {"a": {"lisible": false, "ecrivable": true}}})
	if int(r.get("verrouilles", []).size()) != 1:
		return false
	return true

func test_non_ecrivable() -> bool:
	var k: FileLockDetect = _k()
	var r: Dictionary = k.run({"action": "filelockdetect_scan", "etats": {"a": {"lisible": true, "ecrivable": false}}})
	if int(r.get("verrouilles", []).size()) != 1:
		return false
	return true

func test_sain() -> bool:
	var k: FileLockDetect = _k()
	var r: Dictionary = k.run({"action": "filelockdetect_scan", "etats": {"a": {"lisible": true, "ecrivable": true}}})
	if int(r.get("verrouilles", []).size()) != 0:
		return false
	return true

func test_scan_vide() -> bool:
	var k: FileLockDetect = _k()
	var r: Dictionary = k.run({"action": "filelockdetect_scan", "etats": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_conseils() -> bool:
	var k: FileLockDetect = _k()
	var r: Dictionary = k.run({"action": "filelockdetect_scan", "etats": {"a": {"lisible": false, "ecrivable": false}}})
	var texte: String = str(r.get("resultat", ""))
	if not texte.contains("lecture seule"):
		return false
	return true

func test_plafond() -> bool:
	var k: FileLockDetect = _k()
	var etats: Dictionary = {}
	for i: int in range(200):
		etats["f" + str(i)] = {"lisible": false, "ecrivable": false}
	var r: Dictionary = k.run({"action": "filelockdetect_scan", "etats": etats})
	if int(r.get("verrouilles", []).size()) != FileLockDetect.PLAFOND_RAPPORT:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_filelockdetectkit/persist.json"
	var k1: FileLockDetect = FileLockDetect.new(chemin_etat, Callable())
	k1.run({"action": "filelockdetect_scan", "etats": {"a": {"lisible": false, "ecrivable": true}}})
	var k2: FileLockDetect = FileLockDetect.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: FileLockDetect = FileLockDetect.new("user://t_filelockdetectkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: FileLockDetect = FileLockDetect.new("user://t_filelockdetectkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "filelockdetect_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: FileLockDetect = FileLockDetect.new("user://t_filelockdetectkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "filelockdetect_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "filelockdetect_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: FileLockDetect = FileLockDetect.new("user://t_filelockdetectkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "filelockdetect_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "filelockdetect_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
