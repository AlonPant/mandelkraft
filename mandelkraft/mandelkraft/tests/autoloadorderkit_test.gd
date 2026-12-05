extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_ordre_coherent(): echecs += 1
	if not test_ordre_incoherent(): echecs += 1
	if not test_dependance_absente(): echecs += 1
	if not test_sans_dependances(): echecs += 1
	if not test_check_vide(): echecs += 1
	if not test_ordre_affiche(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AUTOLOADORDERKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AUTOLOADORDERKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_autoloadorderkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AutoloadOrder:
	return AutoloadOrder.new("user://t_autoloadorderkit/etat.json", Callable())

func test_ordre_coherent() -> bool:
	var k: AutoloadOrder = _k()
	var r: Dictionary = k.run({"action": "autoloadorder_check", "ordre": ["a", "b"], "dependances": {"b": ["a"]}})
	if int(r.get("incoherences", []).size()) != 0:
		return false
	return true

func test_ordre_incoherent() -> bool:
	var k: AutoloadOrder = _k()
	var r: Dictionary = k.run({"action": "autoloadorder_check", "ordre": ["b", "a"], "dependances": {"b": ["a"]}})
	if int(r.get("incoherences", []).size()) != 1:
		return false
	return true

func test_dependance_absente() -> bool:
	var k: AutoloadOrder = _k()
	var r: Dictionary = k.run({"action": "autoloadorder_check", "ordre": ["a"], "dependances": {"a": ["fantome"]}})
	if not String(r.get("resultat", "")).contains("n est pas un autoload"):
		return false
	return true

func test_sans_dependances() -> bool:
	var k: AutoloadOrder = _k()
	var r: Dictionary = k.run({"action": "autoloadorder_check", "ordre": ["a", "b"], "dependances": {"a": [], "b": []}})
	if int(r.get("incoherences", []).size()) != 0:
		return false
	return true

func test_check_vide() -> bool:
	var k: AutoloadOrder = _k()
	var r: Dictionary = k.run({"action": "autoloadorder_check", "ordre": [], "dependances": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_ordre_affiche() -> bool:
	var k: AutoloadOrder = _k()
	var r: Dictionary = k.run({"action": "autoloadorder_check", "ordre": ["a", "b"], "dependances": {"b": ["a"]}})
	if not String(r.get("resultat", "")).contains("ordre : a, b"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_autoloadorderkit/persist.json"
	var k1: AutoloadOrder = AutoloadOrder.new(chemin_etat, Callable())
	k1.run({"action": "autoloadorder_check", "ordre": ["a"], "dependances": {"a": []}})
	var k2: AutoloadOrder = AutoloadOrder.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: AutoloadOrder = AutoloadOrder.new("user://t_autoloadorderkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AutoloadOrder = AutoloadOrder.new("user://t_autoloadorderkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "autoloadorder_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: AutoloadOrder = AutoloadOrder.new("user://t_autoloadorderkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "autoloadorder_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "autoloadorder_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AutoloadOrder = AutoloadOrder.new("user://t_autoloadorderkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "autoloadorder_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "autoloadorder_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
