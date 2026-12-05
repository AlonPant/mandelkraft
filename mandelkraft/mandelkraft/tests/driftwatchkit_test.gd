extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_track_et_report(): echecs += 1
	if not test_moyenne_par_periode(): echecs += 1
	if not test_derive_alerte(): echecs += 1
	if not test_pas_de_derive(): echecs += 1
	if not test_metrique_inconnue(): echecs += 1
	if not test_valeur_negative(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[DRIFTWATCHKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[DRIFTWATCHKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_driftwatchkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> DriftWatch:
	return DriftWatch.new("user://t_driftwatchkit/etat.json", Callable())

func test_track_et_report() -> bool:
	var k: DriftWatch = _k()
	k.run({"action": "driftwatch_track", "metrique": "longueur", "valeur": 100, "periode": "p0"})
	var r: Dictionary = k.run({"action": "driftwatch_report", "metrique": "longueur"})
	if not String(r.get("resultat", "")).contains("p0 : moyenne 100"):
		return false
	return true

func test_moyenne_par_periode() -> bool:
	var k: DriftWatch = _k()
	k.run({"action": "driftwatch_track", "metrique": "m", "valeur": 100, "periode": "p0"})
	k.run({"action": "driftwatch_track", "metrique": "m", "valeur": 200, "periode": "p0"})
	var r: Dictionary = k.run({"action": "driftwatch_report", "metrique": "m"})
	if not String(r.get("resultat", "")).contains("moyenne 150"):
		return false
	return true

func test_derive_alerte() -> bool:
	var k: DriftWatch = _k()
	k.run({"action": "driftwatch_track", "metrique": "m", "valeur": 100, "periode": "p0"})
	k.run({"action": "driftwatch_track", "metrique": "m", "valeur": 200, "periode": "p1"})
	var r: Dictionary = k.run({"action": "driftwatch_report", "metrique": "m"})
	if not bool(r.get("derivee", true)):
		return false
	if not String(r.get("resultat", "")).contains("ALERTE derive"):
		return false
	return true

func test_pas_de_derive() -> bool:
	var k: DriftWatch = _k()
	k.run({"action": "driftwatch_track", "metrique": "m", "valeur": 100, "periode": "p0"})
	k.run({"action": "driftwatch_track", "metrique": "m", "valeur": 110, "periode": "p1"})
	var r: Dictionary = k.run({"action": "driftwatch_report", "metrique": "m"})
	if bool(r.get("derivee", true)):
		return false
	return true

func test_metrique_inconnue() -> bool:
	var k: DriftWatch = _k()
	var r: Dictionary = k.run({"action": "driftwatch_report", "metrique": "zz"})
	if not String(r.get("resultat", "")).contains("aucune mesure"):
		return false
	return true

func test_valeur_negative() -> bool:
	var k: DriftWatch = _k()
	var r: Dictionary = k.run({"action": "driftwatch_track", "metrique": "m", "valeur": -5})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_driftwatchkit/persist.json"
	var k1: DriftWatch = DriftWatch.new(chemin_etat, Callable())
	k1.run({"action": "driftwatch_track", "metrique": "m", "valeur": 42, "periode": "p0"})
	var k2: DriftWatch = DriftWatch.new(chemin_etat, Callable())
	if k2.mesures.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: DriftWatch = DriftWatch.new("user://t_driftwatchkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: DriftWatch = DriftWatch.new("user://t_driftwatchkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "driftwatch_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: DriftWatch = DriftWatch.new("user://t_driftwatchkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "driftwatch_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "driftwatch_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: DriftWatch = DriftWatch.new("user://t_driftwatchkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "driftwatch_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "driftwatch_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
