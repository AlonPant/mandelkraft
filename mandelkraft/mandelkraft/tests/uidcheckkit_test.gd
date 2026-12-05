extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_unicite_ok(): echecs += 1
	if not test_doublon(): echecs += 1
	if not test_uid_invalide(): echecs += 1
	if not test_orphelin(): echecs += 1
	if not test_reference_coherente(): echecs += 1
	if not test_scan_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[UIDCHECKKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[UIDCHECKKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_uidcheckkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> UidCheck:
	return UidCheck.new("user://t_uidcheckkit/etat.json", Callable())

func test_unicite_ok() -> bool:
	var k: UidCheck = _k()
	var r: Dictionary = k.run({"action": "uidcheck_scan", "fichiers": {"a": "uid://1", "b": "uid://2"}})
	if int(r.get("doublons", []).size()) != 0:
		return false
	return true

func test_doublon() -> bool:
	var k: UidCheck = _k()
	var r: Dictionary = k.run({"action": "uidcheck_scan", "fichiers": {"a": "uid://1", "b": "uid://1"}})
	if int(r.get("doublons", []).size()) != 1:
		return false
	return true

func test_uid_invalide() -> bool:
	var k: UidCheck = _k()
	var r: Dictionary = k.run({"action": "uidcheck_scan", "fichiers": {"a": "xyz"}})
	if not String(r.get("resultat", "")).contains("invalides : 1"):
		return false
	return true

func test_orphelin() -> bool:
	var k: UidCheck = _k()
	var r: Dictionary = k.run({"action": "uidcheck_scan", "fichiers": {"a": "uid://1"}, "references": ["uid://9"]})
	if int(r.get("orphelins", []).size()) != 1:
		return false
	return true

func test_reference_coherente() -> bool:
	var k: UidCheck = _k()
	var r: Dictionary = k.run({"action": "uidcheck_scan", "fichiers": {"a": "uid://1"}, "references": ["uid://1"]})
	if int(r.get("orphelins", []).size()) != 0:
		return false
	return true

func test_scan_vide() -> bool:
	var k: UidCheck = _k()
	var r: Dictionary = k.run({"action": "uidcheck_scan", "fichiers": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_uidcheckkit/persist.json"
	var k1: UidCheck = UidCheck.new(chemin_etat, Callable())
	k1.run({"action": "uidcheck_scan", "fichiers": {"a": "uid://1"}})
	var k2: UidCheck = UidCheck.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: UidCheck = UidCheck.new("user://t_uidcheckkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: UidCheck = UidCheck.new("user://t_uidcheckkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "uidcheck_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: UidCheck = UidCheck.new("user://t_uidcheckkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "uidcheck_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "uidcheck_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: UidCheck = UidCheck.new("user://t_uidcheckkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "uidcheck_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "uidcheck_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
