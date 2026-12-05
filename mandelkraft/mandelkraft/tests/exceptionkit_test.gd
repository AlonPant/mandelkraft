extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_declare_et_check(): echecs += 1
	if not test_check_sans_exception(): echecs += 1
	if not test_tester_et_couverture(): echecs += 1
	if not test_tester_id_inconnu(): echecs += 1
	if not test_declare_incomplet(): echecs += 1
	if not test_module_separe(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[EXCEPTIONKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[EXCEPTIONKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_exceptionkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Exception:
	return Exception.new("user://t_exceptionkit/etat.json", Callable())

func test_declare_et_check() -> bool:
	var k: Exception = _k()
	k.run({"action": "exception_declare", "id": "e1", "module": "io", "cas": "fichier absent", "attendu": "erreur controllee"})
	var r: Dictionary = k.run({"action": "exception_check", "module": "io", "entree": "lecture fichier absent ici"})
	if String(r.get("id", "")) != "e1":
		return false
	return true

func test_check_sans_exception() -> bool:
	var k: Exception = _k()
	k.run({"action": "exception_declare", "id": "e1", "module": "io", "cas": "fichier absent", "attendu": "erreur"})
	var r: Dictionary = k.run({"action": "exception_check", "module": "io", "entree": "cas normal"})
	if not String(r.get("resultat", "")).contains("aucune exception"):
		return false
	return true

func test_tester_et_couverture() -> bool:
	var k: Exception = _k()
	k.run({"action": "exception_declare", "id": "e1", "module": "io", "cas": "a", "attendu": "b"})
	k.run({"action": "exception_declare", "id": "e2", "module": "io", "cas": "c", "attendu": "d"})
	k.run({"action": "exception_tester", "id": "e1", "resultat": "ok"})
	var r: Dictionary = k.run({"action": "exception_report"})
	if not String(r.get("resultat", "")).contains("1/2"):
		return false
	if not String(r.get("resultat", "")).contains("e2"):
		return false
	return true

func test_tester_id_inconnu() -> bool:
	var k: Exception = _k()
	var r: Dictionary = k.run({"action": "exception_tester", "id": "zz", "resultat": "ok"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_declare_incomplet() -> bool:
	var k: Exception = _k()
	var r: Dictionary = k.run({"action": "exception_declare", "id": "e1", "module": "", "cas": "a", "attendu": "b"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_module_separe() -> bool:
	var k: Exception = _k()
	k.run({"action": "exception_declare", "id": "e1", "module": "io", "cas": "a", "attendu": "b"})
	var r: Dictionary = k.run({"action": "exception_check", "module": "net", "entree": "a"})
	if not String(r.get("resultat", "")).contains("aucune exception"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_exceptionkit/persist.json"
	var k1: Exception = Exception.new(chemin_etat, Callable())
	k1.run({"action": "exception_declare", "id": "e1", "module": "m", "cas": "c", "attendu": "a"})
	var k2: Exception = Exception.new(chemin_etat, Callable())
	if not k2.exceptions.has("e1"):
		return false
	return true

func test_self_test() -> bool:
	var k: Exception = Exception.new("user://t_exceptionkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Exception = Exception.new("user://t_exceptionkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "exception_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: Exception = Exception.new("user://t_exceptionkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "exception_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "exception_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Exception = Exception.new("user://t_exceptionkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "exception_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "exception_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
