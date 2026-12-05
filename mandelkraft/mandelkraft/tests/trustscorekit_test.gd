extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_record_et_taux(): echecs += 1
	if not test_action_manquante(): echecs += 1
	if not test_tendance_baisse(): echecs += 1
	if not test_tendance_insuffisante(): echecs += 1
	if not test_corrections(): echecs += 1
	if not test_report_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TRUSTSCOREKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TRUSTSCOREKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_trustscorekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> TrustScore:
	return TrustScore.new("user://t_trustscorekit/etat.json", Callable())

func test_record_et_taux() -> bool:
	var k: TrustScore = _k()
	k.run({"action": "trustscore_record", "action_faite": "a", "approuvee": true})
	k.run({"action": "trustscore_record", "action_faite": "b", "approuvee": true})
	k.run({"action": "trustscore_record", "action_faite": "c", "approuvee": false})
	var r: Dictionary = k.run({"action": "trustscore_report"})
	if not bool(r.get("ok", false)):
		return false
	if float(r.get("taux", -1.0)) < 60.0 or float(r.get("taux", -1.0)) > 70.0:
		return false
	return true

func test_action_manquante() -> bool:
	var k: TrustScore = _k()
	var r: Dictionary = k.run({"action": "trustscore_record", "action_faite": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_tendance_baisse() -> bool:
	var k: TrustScore = _k()
	k.run({"action": "trustscore_record", "action_faite": "a", "approuvee": true})
	k.run({"action": "trustscore_record", "action_faite": "b", "approuvee": true})
	k.run({"action": "trustscore_record", "action_faite": "c", "approuvee": false})
	k.run({"action": "trustscore_record", "action_faite": "d", "approuvee": false})
	var r: Dictionary = k.run({"action": "trustscore_tendance"})
	if not bool(r.get("ok", false)):
		return false
	if float(r.get("ecart", 0.0)) >= 0.0:
		return false
	return true

func test_tendance_insuffisante() -> bool:
	var k: TrustScore = _k()
	var r: Dictionary = k.run({"action": "trustscore_tendance"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_corrections() -> bool:
	var k: TrustScore = _k()
	k.run({"action": "trustscore_record", "action_faite": "a", "approuvee": false, "corrigee": true})
	var r: Dictionary = k.run({"action": "trustscore_report"})
	if int(r.get("corrections", -1)) != 1:
		return false
	return true

func test_report_vide() -> bool:
	var k: TrustScore = _k()
	var r: Dictionary = k.run({"action": "trustscore_report"})
	if not bool(r.get("ok", false)):
		return false
	if not String(r.get("resultat", "")).contains("aucune decision"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_trustscorekit/persist.json"
	var k1: TrustScore = TrustScore.new(chemin_etat, Callable())
	k1.run({"action": "trustscore_record", "action_faite": "p", "approuvee": true})
	var k2: TrustScore = TrustScore.new(chemin_etat, Callable())
	if k2.decisions.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: TrustScore = TrustScore.new("user://t_trustscorekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: TrustScore = TrustScore.new("user://t_trustscorekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "trustscore_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: TrustScore = TrustScore.new("user://t_trustscorekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "trustscore_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "trustscore_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: TrustScore = TrustScore.new("user://t_trustscorekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "trustscore_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "trustscore_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
