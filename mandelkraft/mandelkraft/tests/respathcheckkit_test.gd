extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_reference_valide(): echecs += 1
	if not test_manquante(): echecs += 1
	if not test_cassee(): echecs += 1
	if not test_chemin_hors_res(): echecs += 1
	if not test_scan_vide(): echecs += 1
	if not test_comptage(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[RESPATHCHECKKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[RESPATHCHECKKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_respathcheckkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ResPathCheck:
	return ResPathCheck.new("user://t_respathcheckkit/etat.json", Callable())

func test_reference_valide() -> bool:
	var k: ResPathCheck = _k()
	var r: Dictionary = k.run({"action": "respathcheck_scan", "references": {"a": ["res://x.tscn"]}, "existantes": ["res://x.tscn"]})
	if int(r.get("manquantes", []).size()) != 0 or int(r.get("cassees", []).size()) != 0:
		return false
	return true

func test_manquante() -> bool:
	var k: ResPathCheck = _k()
	var r: Dictionary = k.run({"action": "respathcheck_scan", "references": {"a": ["res://y.tscn"]}, "existantes": []})
	if int(r.get("manquantes", []).size()) != 1:
		return false
	return true

func test_cassee() -> bool:
	var k: ResPathCheck = _k()
	var r: Dictionary = k.run({"action": "respathcheck_scan", "references": {"a": [""]}, "existantes": []})
	if int(r.get("cassees", []).size()) != 1:
		return false
	return true

func test_chemin_hors_res() -> bool:
	var k: ResPathCheck = _k()
	var r: Dictionary = k.run({"action": "respathcheck_scan", "references": {"a": ["/abs/x"]}, "existantes": []})
	if int(r.get("cassees", []).size()) != 1:
		return false
	return true

func test_scan_vide() -> bool:
	var k: ResPathCheck = _k()
	var r: Dictionary = k.run({"action": "respathcheck_scan", "references": {}, "existantes": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_comptage() -> bool:
	var k: ResPathCheck = _k()
	var r: Dictionary = k.run({"action": "respathcheck_scan", "references": {"a": ["res://1", "res://2"]}, "existantes": ["res://1", "res://2"]})
	if not String(r.get("resultat", "")).contains("references : 2/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_respathcheckkit/persist.json"
	var k1: ResPathCheck = ResPathCheck.new(chemin_etat, Callable())
	k1.run({"action": "respathcheck_scan", "references": {"a": ["res://x"]}, "existantes": []})
	var k2: ResPathCheck = ResPathCheck.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: ResPathCheck = ResPathCheck.new("user://t_respathcheckkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ResPathCheck = ResPathCheck.new("user://t_respathcheckkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "respathcheck_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ResPathCheck = ResPathCheck.new("user://t_respathcheckkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "respathcheck_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "respathcheck_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ResPathCheck = ResPathCheck.new("user://t_respathcheckkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "respathcheck_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "respathcheck_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
