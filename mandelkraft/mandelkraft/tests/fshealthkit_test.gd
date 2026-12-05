extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_volume_sain(): echecs += 1
	if not test_espace_faible(): echecs += 1
	if not test_erreurs_lecture(): echecs += 1
	if not test_acces_plafond(): echecs += 1
	if not test_check_vide(): echecs += 1
	if not test_plusieurs_volumes(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[FSHEALTHKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[FSHEALTHKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_fshealthkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> FsHealth:
	return FsHealth.new("user://t_fshealthkit/etat.json", Callable())

func test_volume_sain() -> bool:
	var k: FsHealth = _k()
	var r: Dictionary = k.run({"action": "fshealth_check", "volumes": {"c": {"libre": 500, "total": 1000, "erreurs": 0, "acces_ms": 10}}})
	if int(r.get("alertes", []).size()) != 0:
		return false
	return true

func test_espace_faible() -> bool:
	var k: FsHealth = _k()
	var r: Dictionary = k.run({"action": "fshealth_check", "volumes": {"c": {"libre": 50, "total": 1000, "erreurs": 0, "acces_ms": 10}}})
	if not String(String(r.get("resultat", ""))).contains("espace libre < 10%"):
		return false
	return true

func test_erreurs_lecture() -> bool:
	var k: FsHealth = _k()
	var r: Dictionary = k.run({"action": "fshealth_check", "volumes": {"c": {"libre": 500, "total": 1000, "erreurs": 3, "acces_ms": 10}}})
	if int(r.get("alertes", []).size()) != 1:
		return false
	return true

func test_acces_plafond() -> bool:
	var k: FsHealth = _k()
	var r: Dictionary = k.run({"action": "fshealth_check", "volumes": {"c": {"libre": 500, "total": 1000, "erreurs": 0, "acces_ms": 6000}}})
	if int(r.get("alertes", []).size()) != 1:
		return false
	return true

func test_check_vide() -> bool:
	var k: FsHealth = _k()
	var r: Dictionary = k.run({"action": "fshealth_check", "volumes": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_plusieurs_volumes() -> bool:
	var k: FsHealth = _k()
	var r: Dictionary = k.run({"action": "fshealth_check", "volumes": {"c": {"libre": 500, "total": 1000, "erreurs": 0, "acces_ms": 10}, "d": {"libre": 10, "total": 1000, "erreurs": 0, "acces_ms": 10}}})
	if not String(r.get("resultat", "")).contains("volumes : 2"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_fshealthkit/persist.json"
	var k1: FsHealth = FsHealth.new(chemin_etat, Callable())
	k1.run({"action": "fshealth_check", "volumes": {"c": {"libre": 500, "total": 1000, "erreurs": 0, "acces_ms": 10}}})
	var k2: FsHealth = FsHealth.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: FsHealth = FsHealth.new("user://t_fshealthkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: FsHealth = FsHealth.new("user://t_fshealthkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "fshealth_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: FsHealth = FsHealth.new("user://t_fshealthkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "fshealth_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "fshealth_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: FsHealth = FsHealth.new("user://t_fshealthkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "fshealth_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "fshealth_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
