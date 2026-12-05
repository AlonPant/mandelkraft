extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_creation(): echecs += 1
	if not test_defaut(): echecs += 1
	if not test_budget_nul(): echecs += 1
	if not test_consome_maj(): echecs += 1
	if not test_alerte_depassement(): echecs += 1
	if not test_bilan_global(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TIMEBOXKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TIMEBOXKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_timeboxkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> TimeBox:
	return TimeBox.new("user://t_timeboxkit/etat.json", Callable())

func test_creation() -> bool:
	var k: TimeBox = _k()
	var r: Dictionary = k.run({"action": "timebox_set", "tache": "t", "budget": 15})
	if not String(r.get("resultat", "")).contains("0/15"):
		return false
	return true

func test_defaut() -> bool:
	var k: TimeBox = _k()
	var r: Dictionary = k.run({"action": "timebox_set", "tache": "t"})
	if not String(r.get("resultat", "")).contains("0/" + str(BUDGET_DEFAUT)):
		return false
	return true

func test_budget_nul() -> bool:
	var k: TimeBox = _k()
	var r: Dictionary = k.run({"action": "timebox_set", "tache": "t", "budget": 0})
	if bool(r.get("ok", true)):
		return false
	return true

func test_consome_maj() -> bool:
	var k: TimeBox = _k()
	k.run({"action": "timebox_set", "tache": "t", "budget": 10})
	var r: Dictionary = k.run({"action": "timebox_set", "tache": "t", "consomme": 4})
	if not String(r.get("resultat", "")).contains("4/10"):
		return false
	return true

func test_alerte_depassement() -> bool:
	var k: TimeBox = _k()
	k.run({"action": "timebox_set", "tache": "t", "budget": 10, "consomme": 10})
	var r: Dictionary = k.run({"action": "timebox_status", "tache": "t"})
	if not String(r.get("resultat", "")).contains("ALERTE") or int(r.get("alertes", 0)) != 1:
		return false
	return true

func test_bilan_global() -> bool:
	var k: TimeBox = _k()
	k.run({"action": "timebox_set", "tache": "a", "budget": 10})
	k.run({"action": "timebox_set", "tache": "b", "budget": 20})
	var r: Dictionary = k.run({"action": "timebox_status"})
	if not String(r.get("resultat", "")).contains("a :") or not String(r.get("resultat", "")).contains("b :"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_timeboxkit/persist.json"
	var k1: TimeBox = TimeBox.new(chemin_etat, Callable())
	k1.run({"action": "timebox_set", "tache": "t", "budget": 9})
	var k2: TimeBox = TimeBox.new(chemin_etat, Callable())
	if not k2.boites.has("t"):
		return false
	return true

func test_self_test() -> bool:
	var k: TimeBox = TimeBox.new("user://t_timeboxkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: TimeBox = TimeBox.new("user://t_timeboxkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "timebox_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: TimeBox = TimeBox.new("user://t_timeboxkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "timebox_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "timebox_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: TimeBox = TimeBox.new("user://t_timeboxkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "timebox_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "timebox_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
