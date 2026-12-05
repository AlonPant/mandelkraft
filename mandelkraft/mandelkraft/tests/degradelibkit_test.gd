extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_declare_et_status(): echecs += 1
	if not test_declencher_et_annonce(): echecs += 1
	if not test_double_declenchement(): echecs += 1
	if not test_restaurer(): echecs += 1
	if not test_service_inconnu(): echecs += 1
	if not test_declare_incomplet(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[DEGRADELIBKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[DEGRADELIBKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_degradelibkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> DegradeLib:
	return DegradeLib.new("user://t_degradelibkit/etat.json", Callable())

func test_declare_et_status() -> bool:
	var k: DegradeLib = _k()
	k.run({"action": "degradelib_declare", "service": "s1", "normal": "n", "degrade": "d"})
	var r: Dictionary = k.run({"action": "degradelib_status"})
	if not String(r.get("resultat", "")).contains("s1 : normal"):
		return false
	return true

func test_declencher_et_annonce() -> bool:
	var k: DegradeLib = _k()
	k.run({"action": "degradelib_declare", "service": "s1", "normal": "n", "degrade": "d"})
	var r: Dictionary = k.run({"action": "degradelib_declencher", "service": "s1"})
	if not String(r.get("resultat", "")).begins_with("ANNONCE"):
		return false
	return true

func test_double_declenchement() -> bool:
	var k: DegradeLib = _k()
	k.run({"action": "degradelib_declare", "service": "s1", "normal": "n", "degrade": "d"})
	k.run({"action": "degradelib_declencher", "service": "s1"})
	var r: Dictionary = k.run({"action": "degradelib_declencher", "service": "s1"})
	if not String(r.get("resultat", "")).contains("deja en mode degrade"):
		return false
	return true

func test_restaurer() -> bool:
	var k: DegradeLib = _k()
	k.run({"action": "degradelib_declare", "service": "s1", "normal": "n", "degrade": "d"})
	k.run({"action": "degradelib_declencher", "service": "s1"})
	k.run({"action": "degradelib_restaurer", "service": "s1"})
	var r: Dictionary = k.run({"action": "degradelib_status", "service": "s1"})
	if not String(r.get("resultat", "")).contains("s1 : normal"):
		return false
	return true

func test_service_inconnu() -> bool:
	var k: DegradeLib = _k()
	var r: Dictionary = k.run({"action": "degradelib_declencher", "service": "zz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_declare_incomplet() -> bool:
	var k: DegradeLib = _k()
	var r: Dictionary = k.run({"action": "degradelib_declare", "service": "s1", "normal": "n", "degrade": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_declenchements_comptes() -> bool:
	var k: DegradeLib = _k()
	k.run({"action": "degradelib_declare", "service": "s1", "normal": "n", "degrade": "d"})
	k.run({"action": "degradelib_declencher", "service": "s1"})
	k.run({"action": "degradelib_restaurer", "service": "s1"})
	k.run({"action": "degradelib_declencher", "service": "s1"})
	var r: Dictionary = k.run({"action": "degradelib_status", "service": "s1"})
	if not String(r.get("resultat", "")).contains("declenchements : 2"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_degradelibkit/persist.json"
	var k1: DegradeLib = DegradeLib.new(chemin_etat, Callable())
	k1.run({"action": "degradelib_declare", "service": "s1", "normal": "n", "degrade": "d"})
	var k2: DegradeLib = DegradeLib.new(chemin_etat, Callable())
	if not k2.services.has("s1"):
		return false
	return true

func test_self_test() -> bool:
	var k: DegradeLib = DegradeLib.new("user://t_degradelibkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: DegradeLib = DegradeLib.new("user://t_degradelibkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "degradelib_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: DegradeLib = DegradeLib.new("user://t_degradelibkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "degradelib_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "degradelib_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: DegradeLib = DegradeLib.new("user://t_degradelibkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "degradelib_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "degradelib_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
