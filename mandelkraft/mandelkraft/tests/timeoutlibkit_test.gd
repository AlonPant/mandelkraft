extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_get_defaut(): echecs += 1
	if not test_set_et_get(): echecs += 1
	if not test_set_hors_bornes(): echecs += 1
	if not test_observer_et_alerte(): echecs += 1
	if not test_observer_invalide(): echecs += 1
	if not test_report_alertes(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TIMEOUTLIBKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TIMEOUTLIBKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_timeoutlibkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> TimeoutLib:
	return TimeoutLib.new("user://t_timeoutlibkit/etat.json", Callable())

func test_get_defaut() -> bool:
	var k: TimeoutLib = _k()
	var r: Dictionary = k.run({"action": "timeoutlib_get", "type": "x"})
	if int(r.get("delai", -1)) != TimeoutLib.DELAI_DEFAUT:
		return false
	return true

func test_set_et_get() -> bool:
	var k: TimeoutLib = _k()
	k.run({"action": "timeoutlib_set", "type": "inf", "delai": 5000})
	var r: Dictionary = k.run({"action": "timeoutlib_get", "type": "inf"})
	if int(r.get("delai", -1)) != 5000:
		return false
	return true

func test_set_hors_bornes() -> bool:
	var k: TimeoutLib = _k()
	var r1: Dictionary = k.run({"action": "timeoutlib_set", "type": "a", "delai": TimeoutLib.DELAI_MIN - 1})
	var r2: Dictionary = k.run({"action": "timeoutlib_set", "type": "a", "delai": TimeoutLib.DELAI_MAX + 1})
	if bool(r1.get("ok", true)) or bool(r2.get("ok", true)):
		return false
	return true

func test_observer_et_alerte() -> bool:
	var k: TimeoutLib = _k()
	k.run({"action": "timeoutlib_set", "type": "inf", "delai": 10000})
	k.run({"action": "timeoutlib_observer", "type": "inf", "duree": 9500})
	var r: Dictionary = k.run({"action": "timeoutlib_observer", "type": "inf", "duree": 9500})
	if not bool(r.get("alerte", false)):
		return false
	return true

func test_observer_sans_alerte() -> bool:
	var k: TimeoutLib = _k()
	k.run({"action": "timeoutlib_set", "type": "inf", "delai": 100000})
	var r: Dictionary = k.run({"action": "timeoutlib_observer", "type": "inf", "duree": 1000})
	if bool(r.get("alerte", true)):
		return false
	return true

func test_observer_invalide() -> bool:
	var k: TimeoutLib = _k()
	var r: Dictionary = k.run({"action": "timeoutlib_observer", "type": "x", "duree": -5})
	if bool(r.get("ok", true)):
		return false
	return true

func test_report_alertes() -> bool:
	var k: TimeoutLib = _k()
	k.run({"action": "timeoutlib_set", "type": "lent", "delai": 10000})
	k.run({"action": "timeoutlib_observer", "type": "lent", "duree": 9900})
	var r: Dictionary = k.run({"action": "timeoutlib_report"})
	if not str(r.get("resultat", "")).contains("operations trop longues : lent"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_timeoutlibkit/persist.json"
	var k1: TimeoutLib = TimeoutLib.new(chemin_etat, Callable())
	k1.run({"action": "timeoutlib_set", "type": "p", "delai": 7777})
	var k2: TimeoutLib = TimeoutLib.new(chemin_etat, Callable())
	if int(k2.delais.get("p", 0)) != 7777:
		return false
	return true

func test_self_test() -> bool:
	var k: TimeoutLib = TimeoutLib.new("user://t_timeoutlibkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: TimeoutLib = TimeoutLib.new("user://t_timeoutlibkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "timeoutlib_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: TimeoutLib = TimeoutLib.new("user://t_timeoutlibkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "timeoutlib_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "timeoutlib_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: TimeoutLib = TimeoutLib.new("user://t_timeoutlibkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "timeoutlib_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "timeoutlib_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
