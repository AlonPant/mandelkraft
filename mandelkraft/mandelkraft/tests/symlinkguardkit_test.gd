extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_inventaire(): echecs += 1
	if not test_boucle_simple(): echecs += 1
	if not test_pas_de_boucle(): echecs += 1
	if not test_hors_projet(): echecs += 1
	if not test_scan_vide(): echecs += 1
	if not test_lecture_seule(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[SYMLINKGUARDKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[SYMLINKGUARDKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_symlinkguardkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> SymlinkGuard:
	return SymlinkGuard.new("user://t_symlinkguardkit/etat.json", Callable())

func test_inventaire() -> bool:
	var k: SymlinkGuard = _k()
	var r: Dictionary = k.run({"action": "symlinkguard_scan", "liens": {"a": "b"}})
	if not String(r.get("resultat", "")).contains("liens : 1/"):
		return false
	return true

func test_boucle_simple() -> bool:
	var k: SymlinkGuard = _k()
	var r: Dictionary = k.run({"action": "symlinkguard_scan", "liens": {"a": "b", "b": "a"}})
	if int(r.get("boucles", []).size()) != 2:
		return false
	return true

func test_pas_de_boucle() -> bool:
	var k: SymlinkGuard = _k()
	var r: Dictionary = k.run({"action": "symlinkguard_scan", "liens": {"a": "b"}})
	if int(r.get("boucles", []).size()) != 0:
		return false
	return true

func test_hors_projet() -> bool:
	var k: SymlinkGuard = _k()
	var r: Dictionary = k.run({"action": "symlinkguard_scan", "liens": {"l": "/etc/passwd"}})
	if int(r.get("hors_projet", []).size()) != 1:
		return false
	return true

func test_scan_vide() -> bool:
	var k: SymlinkGuard = _k()
	var r: Dictionary = k.run({"action": "symlinkguard_scan", "liens": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_lecture_seule() -> bool:
	var k: SymlinkGuard = _k()
	k.run({"action": "symlinkguard_scan", "liens": {"a": "b", "b": "a"}})
	if not String(k.rapport()).contains("stats") or k.liens.size() != 2:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_symlinkguardkit/persist.json"
	var k1: SymlinkGuard = SymlinkGuard.new(chemin_etat, Callable())
	k1.run({"action": "symlinkguard_scan", "liens": {"a": "b"}})
	var k2: SymlinkGuard = SymlinkGuard.new(chemin_etat, Callable())
	if not k2.liens.has("a"):
		return false
	return true

func test_self_test() -> bool:
	var k: SymlinkGuard = SymlinkGuard.new("user://t_symlinkguardkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: SymlinkGuard = SymlinkGuard.new("user://t_symlinkguardkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "symlinkguard_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: SymlinkGuard = SymlinkGuard.new("user://t_symlinkguardkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "symlinkguard_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "symlinkguard_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: SymlinkGuard = SymlinkGuard.new("user://t_symlinkguardkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "symlinkguard_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "symlinkguard_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
