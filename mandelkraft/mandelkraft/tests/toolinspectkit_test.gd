extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_show_dernier(): echecs += 1
	if not test_replay_arguments(): echecs += 1
	if not test_show_inconnu(): echecs += 1
	if not test_replay_inconnu(): echecs += 1
	if not test_plafond(): echecs += 1
	if not test_tool_manquant(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TOOLINSPECTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TOOLINSPECTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_toolinspectkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ToolInspect:
	return ToolInspect.new("user://t_toolinspectkit/etat.json", Callable())

func test_show_dernier() -> bool:
	var k: ToolInspect = _k()
	k.enregistrer_appel("t", {"a": 1}, "OK: r1", 5)
	k.enregistrer_appel("t", {"a": 2}, "OK: r2", 6)
	var r: Dictionary = k.run({"action": "toolinspect_show", "tool": "t"})
	if not String(r.get("resultat", "")).contains("r2"):
		return false
	return true

func test_replay_arguments() -> bool:
	var k: ToolInspect = _k()
	k.enregistrer_appel("t", {"fichier": "x"}, "OK", 1)
	var r: Dictionary = k.run({"action": "toolinspect_replay", "tool": "t"})
	if String(r.get("arguments", {}).get("fichier", "")) != "x":
		return false
	return true

func test_show_inconnu() -> bool:
	var k: ToolInspect = _k()
	var r: Dictionary = k.run({"action": "toolinspect_show", "tool": "zzz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_replay_inconnu() -> bool:
	var k: ToolInspect = _k()
	var r: Dictionary = k.run({"action": "toolinspect_replay", "tool": "zzz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_plafond() -> bool:
	var k: ToolInspect = _k()
	for i: int in range(140):
		k.enregistrer_appel("t", {"i": i}, "OK", 1)
	if k.historique.size() != PLAFOND_HISTORIQUE:
		return false
	var r: Dictionary = k.run({"action": "toolinspect_show", "tool": "t"})
	if not String(r.get("resultat", "")).contains("139"):
		return false
	return true

func test_tool_manquant() -> bool:
	var k: ToolInspect = _k()
	var r: Dictionary = k.run({"action": "toolinspect_show", "tool": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_toolinspectkit/persist.json"
	var k1: ToolInspect = ToolInspect.new(chemin_etat, Callable())
	k1.enregistrer_appel("t", {"a": 1}, "OK", 3)
	var k2: ToolInspect = ToolInspect.new(chemin_etat, Callable())
	if k2.historique.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: ToolInspect = ToolInspect.new("user://t_toolinspectkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ToolInspect = ToolInspect.new("user://t_toolinspectkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "toolinspect_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ToolInspect = ToolInspect.new("user://t_toolinspectkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "toolinspect_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "toolinspect_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ToolInspect = ToolInspect.new("user://t_toolinspectkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "toolinspect_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "toolinspect_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
