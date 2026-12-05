extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_record(): echecs += 1
	if not test_report_vide(): echecs += 1
	if not test_report_moyenne(): echecs += 1
	if not test_top_sites(): echecs += 1
	if not test_site_vide(): echecs += 1
	if not test_duree_negative(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[GCPRESSUREKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[GCPRESSUREKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_gcpressurekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> GcPressure:
	return GcPressure.new("user://t_gcpressurekit/etat.json", Callable())

func test_record() -> bool:
	var k: GcPressure = _k()
	var r: Dictionary = k.run({"action": "gcpressure_record", "site": "site1", "duree_ms": 12})
	if not bool(r.get("ok", false)):
		return false
	if k.mesures.size() != 1:
		return false
	return true

func test_report_vide() -> bool:
	var k: GcPressure = _k()
	var r: Dictionary = k.run({"action": "gcpressure_report"})
	if not bool(r.get("ok", false)):
		return false
	if not String(r.get("resultat", "")).contains("aucune mesure"):
		return false
	return true

func test_report_moyenne() -> bool:
	var k: GcPressure = _k()
	k.run({"action": "gcpressure_record", "site": "a", "duree_ms": 10})
	k.run({"action": "gcpressure_record", "site": "b", "duree_ms": 30})
	var r: Dictionary = k.run({"action": "gcpressure_report"})
	if int(r.get("total", -1)) != 2:
		return false
	if float(r.get("moyenne_ms", -1.0)) != 20.0:
		return false
	return true

func test_top_sites() -> bool:
	var k: GcPressure = _k()
	for i: int in range(3):
		k.run({"action": "gcpressure_record", "site": "chaud", "duree_ms": 5})
	k.run({"action": "gcpressure_record", "site": "froid", "duree_ms": 5})
	var r: Dictionary = k.run({"action": "gcpressure_report"})
	if not String(r.get("resultat", "")).contains("chaud (3)"):
		return false
	return true

func test_site_vide() -> bool:
	var k: GcPressure = _k()
	var r: Dictionary = k.run({"action": "gcpressure_record", "site": "", "duree_ms": 5})
	if bool(r.get("ok", true)):
		return false
	return true

func test_duree_negative() -> bool:
	var k: GcPressure = _k()
	var r: Dictionary = k.run({"action": "gcpressure_record", "site": "x", "duree_ms": -2})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_gcpressurekit/persist.json"
	var k1: GcPressure = GcPressure.new(chemin_etat, Callable())
	k1.run({"action": "gcpressure_record", "site": "p", "duree_ms": 7})
	var k2: GcPressure = GcPressure.new(chemin_etat, Callable())
	if k2.mesures.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: GcPressure = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: GcPressure = GcPressure.new("user://t_gcpressurekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "gcpressure_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: GcPressure = GcPressure.new("user://t_gcpressurekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "gcpressure_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "gcpressure_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: GcPressure = GcPressure.new("user://t_gcpressurekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "gcpressure_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "gcpressure_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
