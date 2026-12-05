extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_liste_principes(): echecs += 1
	if not test_conforme(): echecs += 1
	if not test_violation_ascii(): echecs += 1
	if not test_violation_multiple(): echecs += 1
	if not test_livraison_manquante(): echecs += 1
	if not test_compteur(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[PRINCIPLESKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[PRINCIPLESKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_principleskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Principles:
	return Principles.new("user://t_principleskit/etat.json", Callable())

func test_liste_principes() -> bool:
	var k: Principles = _k()
	var r: Dictionary = k.run({"action": "principles_list"})
	if not String(r.get("resultat", "")).contains("1. 100 pourcent local"):
		return false
	return true

func test_conforme() -> bool:
	var k: Principles = _k()
	var r: Dictionary = k.run({"action": "principles_check", "livraison": "l"})
	if not bool(r.get("conforme", false)):
		return false
	return true

func test_violation_ascii() -> bool:
	var k: Principles = _k()
	var r: Dictionary = k.run({"action": "principles_check", "livraison": "l", "ascii": false})
	if bool(r.get("conforme", true)) or not String(r.get("resultat", "")).contains("ascii pur"):
		return false
	return true

func test_violation_multiple() -> bool:
	var k: Principles = _k()
	var r: Dictionary = k.run({"action": "principles_check", "livraison": "l", "local": false, "tests": false})
	if bool(r.get("conforme", true)):
		return false
	return true

func test_livraison_manquante() -> bool:
	var k: Principles = _k()
	var r: Dictionary = k.run({"action": "principles_check", "livraison": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_compteur() -> bool:
	var k: Principles = _k()
	k.run({"action": "principles_check", "livraison": "l1"})
	k.run({"action": "principles_check", "livraison": "l2"})
	if not String(k.rapport()).contains("verifications : 2"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_principleskit/persist.json"
	var k1: Principles = Principles.new(chemin_etat, Callable())
	k1.run({"action": "principles_check", "livraison": "l"})
	var k2: Principles = Principles.new(chemin_etat, Callable())
	if k2.verifications.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: Principles = Principles.new("user://t_principleskit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Principles = Principles.new("user://t_principleskit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "principles_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: Principles = Principles.new("user://t_principleskit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "principles_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "principles_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Principles = Principles.new("user://t_principleskit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "principles_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "principles_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
