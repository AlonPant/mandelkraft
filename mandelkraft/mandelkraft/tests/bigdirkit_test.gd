extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_depassement(): echecs += 1
	if not test_sous_seuil(): echecs += 1
	if not test_seuil_egale(): echecs += 1
	if not test_seuil_personnalise(): echecs += 1
	if not test_scan_vide(): echecs += 1
	if not test_pas_dautomatique(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[BIGDIRKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[BIGDIRKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_bigdirkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> BigDir:
	return BigDir.new("user://t_bigdirkit/etat.json", Callable())

func test_depassement() -> bool:
	var k: BigDir = _k()
	var r: Dictionary = k.run({"action": "bigdir_scan", "comptages": {"d": 120}})
	if int(r.get("gros", []).size()) != 1:
		return false
	return true

func test_sous_seuil() -> bool:
	var k: BigDir = _k()
	var r: Dictionary = k.run({"action": "bigdir_scan", "comptages": {"d": 10}})
	if int(r.get("gros", []).size()) != 0:
		return false
	return true

func test_seuil_egale() -> bool:
	var k: BigDir = _k()
	var r: Dictionary = k.run({"action": "bigdir_scan", "comptages": {"d": 50}})
	if int(r.get("gros", []).size()) != 0:
		return false
	return true

func test_seuil_personnalise() -> bool:
	var k: BigDir = _k()
	var r: Dictionary = k.run({"action": "bigdir_scan", "comptages": {"d": 15}, "seuil": 10})
	if int(r.get("gros", []).size()) != 1:
		return false
	return true

func test_scan_vide() -> bool:
	var k: BigDir = _k()
	var r: Dictionary = k.run({"action": "bigdir_scan", "comptages": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_pas_dautomatique() -> bool:
	var k: BigDir = _k()
	var r: Dictionary = k.run({"action": "bigdir_scan", "comptages": {"d": 999}})
	if not String(r.get("resultat", "")).contains("decision humaine"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_bigdirkit/persist.json"
	var k1: BigDir = BigDir.new(chemin_etat, Callable())
	k1.run({"action": "bigdir_scan", "comptages": {"d": 120}})
	var k2: BigDir = BigDir.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: BigDir = BigDir.new("user://t_bigdirkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: BigDir = BigDir.new("user://t_bigdirkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "bigdir_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: BigDir = BigDir.new("user://t_bigdirkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "bigdir_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "bigdir_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: BigDir = BigDir.new("user://t_bigdirkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "bigdir_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "bigdir_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
