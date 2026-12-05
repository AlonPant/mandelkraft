extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_audit_sain(): echecs += 1
	if not test_orphelin(): echecs += 1
	if not test_action_manquante(): echecs += 1
	if not test_doublon_touche(): echecs += 1
	if not test_pas_de_doublon(): echecs += 1
	if not test_audit_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[INPUTCHECKKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[INPUTCHECKKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_inputcheckkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> InputCheck:
	return InputCheck.new("user://t_inputcheckkit/etat.json", Callable())

func test_audit_sain() -> bool:
	var k: InputCheck = _k()
	var r: Dictionary = k.run({"action": "inputcheck_audit", "declarees": ["a"], "utilisees": ["a"], "touches": {"a": "X"}})
	if int(r.get("orphelins", []).size()) != 0 or int(r.get("doublons", []).size()) != 0:
		return false
	return true

func test_orphelin() -> bool:
	var k: InputCheck = _k()
	var r: Dictionary = k.run({"action": "inputcheck_audit", "declarees": ["a", "b"], "utilisees": ["a"], "touches": {}})
	if int(r.get("orphelins", []).size()) != 1:
		return false
	return true

func test_action_manquante() -> bool:
	var k: InputCheck = _k()
	var r: Dictionary = k.run({"action": "inputcheck_audit", "declarees": ["a"], "utilisees": ["a", "z"], "touches": {}})
	if not String(r.get("resultat", "")).contains("manquantes (utilisees non declarees) : 1"):
		return false
	return true

func test_doublon_touche() -> bool:
	var k: InputCheck = _k()
	var r: Dictionary = k.run({"action": "inputcheck_audit", "declarees": ["a", "b"], "utilisees": ["a", "b"], "touches": {"a": "X", "b": "X"}})
	if int(r.get("doublons", []).size()) != 1:
		return false
	return true

func test_pas_de_doublon() -> bool:
	var k: InputCheck = _k()
	var r: Dictionary = k.run({"action": "inputcheck_audit", "declarees": ["a", "b"], "utilisees": ["a", "b"], "touches": {"a": "X", "b": "Y"}})
	if int(r.get("doublons", []).size()) != 0:
		return false
	return true

func test_audit_vide() -> bool:
	var k: InputCheck = _k()
	var r: Dictionary = k.run({"action": "inputcheck_audit", "declarees": [], "utilisees": [], "touches": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_inputcheckkit/persist.json"
	var k1: InputCheck = InputCheck.new(chemin_etat, Callable())
	k1.run({"action": "inputcheck_audit", "declarees": ["a"], "utilisees": ["a"], "touches": {}})
	var k2: InputCheck = InputCheck.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: InputCheck = InputCheck.new("user://t_inputcheckkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: InputCheck = InputCheck.new("user://t_inputcheckkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "inputcheck_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: InputCheck = InputCheck.new("user://t_inputcheckkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "inputcheck_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "inputcheck_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: InputCheck = InputCheck.new("user://t_inputcheckkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "inputcheck_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "inputcheck_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
