extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_plan_simple(): echecs += 1
	if not test_destination_refusee(): echecs += 1
	if not test_simulation(): echecs += 1
	if not test_application(): echecs += 1
	if not test_rollback_journal(): echecs += 1
	if not test_apply_sans_plan(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[MOVEPLANKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[MOVEPLANKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_moveplankit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> MovePlan:
	return MovePlan.new("user://t_moveplankit/etat.json", Callable())

func test_plan_simple() -> bool:
	var k: MovePlan = _k()
	var r: Dictionary = k.run({"action": "moveplan_plan", "deplacements": {"a": "res://core"}, "autorisees": ["res://core"]})
	if int(r.get("plan", {}).size()) != 1:
		return false
	return true

func test_destination_refusee() -> bool:
	var k: MovePlan = _k()
	var r: Dictionary = k.run({"action": "moveplan_plan", "deplacements": {"a": "res://x"}, "autorisees": ["res://core"]})
	if int(r.get("refuses", []).size()) != 1 or int(r.get("plan", {}).size()) != 0:
		return false
	return true

func test_simulation() -> bool:
	var k: MovePlan = _k()
	k.run({"action": "moveplan_plan", "deplacements": {"a": "res://core"}, "autorisees": ["res://core"]})
	var r: Dictionary = k.run({"action": "moveplan_apply", "simulate": true})
	if String(r.get("mode", "")) != "simulation" or k.appliques.size() != 0:
		return false
	return true

func test_application() -> bool:
	var k: MovePlan = _k()
	k.run({"action": "moveplan_plan", "deplacements": {"a": "res://core"}, "autorisees": ["res://core"]})
	var r: Dictionary = k.run({"action": "moveplan_apply", "simulate": false})
	if String(r.get("mode", "")) != "application" or k.appliques.size() != 1:
		return false
	return true

func test_rollback_journal() -> bool:
	var k: MovePlan = _k()
	k.run({"action": "moveplan_plan", "deplacements": {"a": "res://core"}, "autorisees": ["res://core"]})
	k.run({"action": "moveplan_apply", "simulate": false})
	if k.journal.size() != 1:
		return false
	if not String(rapport()).contains("journal : 1"):
		return false
	return true

func test_apply_sans_plan() -> bool:
	var k: MovePlan = _k()
	var r: Dictionary = k.run({"action": "moveplan_apply", "simulate": true})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_moveplankit/persist.json"
	var k1: MovePlan = MovePlan.new(chemin_etat, Callable())
	k1.run({"action": "moveplan_plan", "deplacements": {"a": "res://core"}, "autorisees": ["res://core"]})
	var k2: MovePlan = MovePlan.new(chemin_etat, Callable())
	if int(k2.plan.size()) != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: MovePlan = MovePlan.new("user://t_moveplankit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: MovePlan = MovePlan.new("user://t_moveplankit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "moveplan_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: MovePlan = MovePlan.new("user://t_moveplankit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "moveplan_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "moveplan_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: MovePlan = MovePlan.new("user://t_moveplankit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "moveplan_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "moveplan_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
