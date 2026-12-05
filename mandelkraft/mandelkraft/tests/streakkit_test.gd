extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_serie_et_meilleure(): echecs += 1
	if not test_interruptions(): echecs += 1
	if not test_reset_manuel(): echecs += 1
	if not test_type_manquant(): echecs += 1
	if not test_taux_par_type(): echecs += 1
	if not test_report_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[STREAKKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[STREAKKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_streakkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Streak:
	return Streak.new("user://t_streakkit/etat.json", Callable())

func test_serie_et_meilleure() -> bool:
	var k: Streak = _k()
	k.run({"action": "streak_record", "type_tache": "a", "reussie": true})
	k.run({"action": "streak_record", "type_tache": "a", "reussie": true})
	k.run({"action": "streak_record", "type_tache": "a", "reussie": false})
	if k.serie_courante != 0:
		return false
	if k.meilleure_serie != 2:
		return false
	return true

func test_interruptions() -> bool:
	var k: Streak = _k()
	k.run({"action": "streak_record", "type_tache": "a", "reussie": true})
	k.run({"action": "streak_record", "type_tache": "a", "reussie": false})
	if k.interruptions != 1:
		return false
	return true

func test_reset_manuel() -> bool:
	var k: Streak = _k()
	k.run({"action": "streak_record", "type_tache": "a", "reussie": true})
	var r: Dictionary = k.run({"action": "streak_reset"})
	if not bool(r.get("ok", false)):
		return false
	if k.serie_courante != 0 or k.interruptions != 1:
		return false
	return true

func test_type_manquant() -> bool:
	var k: Streak = _k()
	var r: Dictionary = k.run({"action": "streak_record", "type_tache": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_taux_par_type() -> bool:
	var k: Streak = _k()
	k.run({"action": "streak_record", "type_tache": "a", "reussie": true})
	k.run({"action": "streak_record", "type_tache": "a", "reussie": false})
	k.run({"action": "streak_record", "type_tache": "b", "reussie": true})
	var r: Dictionary = k.run({"action": "streak_report"})
	if not bool(r.get("ok", false)):
		return false
	if not String(r.get("resultat", "")).contains("a : 1/2"):
		return false
	if not String(r.get("resultat", "")).contains("b : 1/1"):
		return false
	return true

func test_report_vide() -> bool:
	var k: Streak = _k()
	var r: Dictionary = k.run({"action": "streak_report"})
	if not bool(r.get("ok", false)):
		return false
	if not String(r.get("resultat", "")).contains("serie courante : 0"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_streakkit/persist.json"
	var k1: Streak = Streak.new(chemin_etat, Callable())
	k1.run({"action": "streak_record", "type_tache": "p", "reussie": true})
	var k2: Streak = Streak.new(chemin_etat, Callable())
	if k2.serie_courante != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: Streak = Streak.new("user://t_streakkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Streak = Streak.new("user://t_streakkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "streak_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: Streak = Streak.new("user://t_streakkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "streak_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "streak_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Streak = Streak.new("user://t_streakkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "streak_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "streak_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
