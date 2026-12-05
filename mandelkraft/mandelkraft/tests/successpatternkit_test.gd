extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_scan_detecte(): echecs += 1
	if not test_scan_sous_seuil(): echecs += 1
	if not test_echecs_ignores(): echecs += 1
	if not test_replication_jamais_automatique(): echecs += 1
	if not test_steps_vides(): echecs += 1
	if not test_list_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[SUCCESSPATTERNKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[SUCCESSPATTERNKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_successpatternkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> SuccessPattern:
	return SuccessPattern.new("user://t_successpatternkit/etat.json", Callable())

func test_scan_detecte() -> bool:
	var k: SuccessPattern = _k()
	k.run({"action": "successpattern_record", "steps": ["lire", "patcher"], "succes": true})
	k.run({"action": "successpattern_record", "steps": ["lire", "patcher"], "succes": true})
	var r: Dictionary = k.run({"action": "successpattern_scan"})
	if not String(r.get("resultat", "")).contains("lire->patcher"):
		return false
	return true

func test_scan_sous_seuil() -> bool:
	var k: SuccessPattern = _k()
	k.run({"action": "successpattern_record", "steps": ["a", "b"], "succes": true})
	var r: Dictionary = k.run({"action": "successpattern_scan"})
	if not String(r.get("resultat", "")).contains("aucun pattern"):
		return false
	return true

func test_echecs_ignores() -> bool:
	var k: SuccessPattern = _k()
	k.run({"action": "successpattern_record", "steps": ["a", "b"], "succes": false})
	k.run({"action": "successpattern_record", "steps": ["a", "b"], "succes": false})
	var r: Dictionary = k.run({"action": "successpattern_scan"})
	if not String(r.get("resultat", "")).contains("aucun pattern"):
		return false
	return true

func test_replication_jamais_automatique() -> bool:
	var k: SuccessPattern = _k()
	k.run({"action": "successpattern_record", "steps": ["a"], "succes": true})
	k.run({"action": "successpattern_record", "steps": ["a"], "succes": true})
	var r: Dictionary = k.run({"action": "successpattern_scan"})
	if not String(r.get("resultat", "")).contains("jamais automatique"):
		return false
	return true

func test_steps_vides() -> bool:
	var k: SuccessPattern = _k()
	var r: Dictionary = k.run({"action": "successpattern_record", "steps": [], "succes": true})
	if bool(r.get("ok", true)):
		return false
	return true

func test_list_vide() -> bool:
	var k: SuccessPattern = _k()
	var r: Dictionary = k.run({"action": "successpattern_list"})
	if not String(r.get("resultat", "")).contains("aucun pattern"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_successpatternkit/persist.json"
	var k1: SuccessPattern = SuccessPattern.new(chemin_etat, Callable())
	k1.run({"action": "successpattern_record", "steps": ["a"], "succes": true})
	var k2: SuccessPattern = SuccessPattern.new(chemin_etat, Callable())
	if k2.sequences.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: SuccessPattern = SuccessPattern.new("user://t_successpatternkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: SuccessPattern = SuccessPattern.new("user://t_successpatternkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "successpattern_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: SuccessPattern = SuccessPattern.new("user://t_successpatternkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "successpattern_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "successpattern_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: SuccessPattern = SuccessPattern.new("user://t_successpatternkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "successpattern_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "successpattern_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
