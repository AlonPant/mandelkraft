extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_duplication_simple(): echecs += 1
	if not test_normalisation(): echecs += 1
	if not test_sans_duplication(): echecs += 1
	if not test_un_seul_fichier(): echecs += 1
	if not test_trois_fichiers(): echecs += 1
	if not test_lecture_seule(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[DUPCODEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[DUPCODEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_dupcodekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> DupCode:
	return DupCode.new("user://t_dupcodekit/etat.json", Callable())

func test_duplication_simple() -> bool:
	var k: DupCode = _k()
	var r: Dictionary = k.run({"action": "dupcode_scan", "fichiers": {"a": "l1\nl2\nl3\nl4\n", "b": "l1\nl2\nl3\nl4\n"}})
	if int(r.get("paires", []).size()) != 1:
		return false
	return true

func test_normalisation() -> bool:
	var k: DupCode = _k()
	var r: Dictionary = k.run({"action": "dupcode_scan", "fichiers": {"a": "  l1\n\n# c\nl2\nl3\nl4\n", "b": "l1\nl2\nl3\nl4\n"}})
	if int(r.get("paires", []).size()) != 1:
		return false
	return true

func test_sans_duplication() -> bool:
	var k: DupCode = _k()
	var r: Dictionary = k.run({"action": "dupcode_scan", "fichiers": {"a": "a1\na2\na3\na4\n", "b": "b1\nb2\nb3\nb4\n"}})
	if int(r.get("paires", []).size()) != 0:
		return false
	return true

func test_un_seul_fichier() -> bool:
	var k: DupCode = _k()
	var r: Dictionary = k.run({"action": "dupcode_scan", "fichiers": {"a": "x"}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_trois_fichiers() -> bool:
	var k: DupCode = _k()
	var r: Dictionary = k.run({"action": "dupcode_scan", "fichiers": {"a": "l1\nl2\nl3\nl4\n", "b": "l1\nl2\nl3\nl4\n", "c": "x\n"}})
	if int(r.get("paires", []).size()) != 1:
		return false
	return true

func test_lecture_seule() -> bool:
	var k: DupCode = _k()
	k.run({"action": "dupcode_scan", "fichiers": {"a": "l1\nl2\nl3\nl4\n", "b": "l1\nl2\nl3\nl4\n"}})
	if not String(k.rapport()).contains("DupCode"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_dupcodekit/persist.json"
	var k1: DupCode = DupCode.new(chemin_etat, Callable())
	k1.run({"action": "dupcode_scan", "fichiers": {"a": "l1\nl2\nl3\nl4\n", "b": "l1\nl2\nl3\nl4\n"}})
	var k2: DupCode = DupCode.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: DupCode = DupCode.new("user://t_dupcodekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: DupCode = DupCode.new("user://t_dupcodekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "dupcode_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: DupCode = DupCode.new("user://t_dupcodekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "dupcode_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "dupcode_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: DupCode = DupCode.new("user://t_dupcodekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "dupcode_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "dupcode_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
