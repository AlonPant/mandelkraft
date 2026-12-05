extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_set_plafond(): echecs += 1
	if not test_plafond_invalide(): echecs += 1
	if not test_acquisition_creation(): echecs += 1
	if not test_plafond_par_hote(): echecs += 1
	if not test_hote_vide(): echecs += 1
	if not test_stats(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[CONNPOOLKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[CONNPOOLKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_connpoolkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ConnPool:
	return ConnPool.new("user://t_connpoolkit/etat.json", Callable())

func test_set_plafond() -> bool:
	var k: ConnPool = _k()
	var r: Dictionary = k.run({"action": "connpool_set", "plafond": 3})
	if not String(r.get("resultat", "")).contains("plafond par hote : 3"):
		return false
	return true

func test_plafond_invalide() -> bool:
	var k: ConnPool = _k()
	var r: Dictionary = k.run({"action": "connpool_set", "plafond": 20})
	if bool(r.get("ok", true)):
		return false
	return true

func test_acquisition_creation() -> bool:
	var k: ConnPool = _k()
	k.acquisition("h1")
	if int(k.pool.get("h1", 0)) != 1 or k.creations != 1:
		return false
	return true

func test_plafond_par_hote() -> bool:
	var k: ConnPool = _k()
	k.run({"action": "connpool_set", "plafond": 1})
	var a: Dictionary = k.acquisition("h1")
	var b: Dictionary = k.acquisition("h1")
	if bool(a.get("ok", false)) or bool(b.get("ok", true)):
		return false
	return true

func test_hote_vide() -> bool:
	var k: ConnPool = _k()
	var r: Dictionary = k.acquisition("")
	if bool(r.get("ok", true)):
		return false
	return true

func test_stats() -> bool:
	var k: ConnPool = _k()
	k.acquisition("h1")
	k.acquisition("h1")
	var r: Dictionary = k.run({"action": "connpool_stats"})
	var texte: String = String(r.get("resultat", ""))
	if not texte.contains("acquisitions : 2") or not texte.contains("creations : 1"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_connpoolkit/persist.json"
	var k1: ConnPool = ConnPool.new(chemin_etat, Callable())
	k1.acquisition("h1")
	var k2: ConnPool = ConnPool.new(chemin_etat, Callable())
	if int(k2.pool.get("h1", 0)) != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: ConnPool = ConnPool.new("user://t_connpoolkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ConnPool = ConnPool.new("user://t_connpoolkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "connpool_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ConnPool = ConnPool.new("user://t_connpoolkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "connpool_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "connpool_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ConnPool = ConnPool.new("user://t_connpoolkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "connpool_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "connpool_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
