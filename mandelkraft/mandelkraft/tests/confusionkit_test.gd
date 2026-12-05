extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_record_correct(): echecs += 1
	if not test_record_confondu(): echecs += 1
	if not test_champ_manquant(): echecs += 1
	if not test_taux_par_classe(): echecs += 1
	if not test_classes_confondues_listees(): echecs += 1
	if not test_report_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[CONFUSIONKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[CONFUSIONKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_confusionkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Confusion:
	return Confusion.new("user://t_confusionkit/etat.json", Callable())

func test_record_correct() -> bool:
	var k: Confusion = _k()
	var r: Dictionary = k.run({"action": "confusion_record", "predite": "bug", "reelle": "bug"})
	if not String(r.get("resultat", "")).contains("correct"):
		return false
	return true

func test_record_confondu() -> bool:
	var k: Confusion = _k()
	var r: Dictionary = k.run({"action": "confusion_record", "predite": "perf", "reelle": "bug"})
	if not String(r.get("resultat", "")).contains("confondu"):
		return false
	return true

func test_champ_manquant() -> bool:
	var k: Confusion = _k()
	var r: Dictionary = k.run({"action": "confusion_record", "predite": "bug", "reelle": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_taux_par_classe() -> bool:
	var k: Confusion = _k()
	k.run({"action": "confusion_record", "predite": "bug", "reelle": "bug"})
	k.run({"action": "confusion_record", "predite": "bug", "reelle": "bug"})
	k.run({"action": "confusion_record", "predite": "perf", "reelle": "bug"})
	var r: Dictionary = k.run({"action": "confusion_report"})
	if not String(r.get("resultat", "")).contains("bug : 66.7 pourcent"):
		return false
	return true

func test_classes_confondues_listees() -> bool:
	var k: Confusion = _k()
	k.run({"action": "confusion_record", "predite": "perf", "reelle": "bug"})
	var r: Dictionary = k.run({"action": "confusion_report"})
	if not String(r.get("resultat", "")).contains("classes confondues : perf|bug (1)"):
		return false
	return true

func test_report_vide() -> bool:
	var k: Confusion = _k()
	var r: Dictionary = k.run({"action": "confusion_report"})
	if not String(r.get("resultat", "")).contains("aucune classification"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_confusionkit/persist.json"
	var k1: Confusion = Confusion.new(chemin_etat, Callable())
	k1.run({"action": "confusion_record", "predite": "a", "reelle": "b"})
	var k2: Confusion = Confusion.new(chemin_etat, Callable())
	if not k2.matrice.has("a|b"):
		return false
	return true

func test_self_test() -> bool:
	var k: Confusion = Confusion.new("user://t_confusionkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Confusion = Confusion.new("user://t_confusionkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "confusion_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: Confusion = Confusion.new("user://t_confusionkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "confusion_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "confusion_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Confusion = Confusion.new("user://t_confusionkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "confusion_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "confusion_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
