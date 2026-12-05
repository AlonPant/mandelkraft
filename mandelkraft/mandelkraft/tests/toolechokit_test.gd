extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_echo_conforme(): echecs += 1
	if not test_cle_manquante(): echecs += 1
	if not test_sans_effet_reel(): echecs += 1
	if not test_tool_manquant(): echecs += 1
	if not test_attendus_vides(): echecs += 1
	if not test_journal_plafond(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TOOLECHOKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TOOLECHOKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_toolechokit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ToolEcho:
	return ToolEcho.new("user://t_toolechokit/etat.json", Callable())

func test_echo_conforme() -> bool:
	var k: ToolEcho = _k()
	var r: Dictionary = k.run({"action": "toolecho_call", "tool": "patch", "arguments": {"fichier": "a"}, "attendus": ["fichier"]})
	var rep: Dictionary = r.get("reponse", {}) as Dictionary
	if not bool(rep.get("ok", false)) or String(rep.get("resultat", "")) != "echo de patch":
		return false
	return true

func test_cle_manquante() -> bool:
	var k: ToolEcho = _k()
	var r: Dictionary = k.run({"action": "toolecho_call", "tool": "patch", "arguments": {}, "attendus": ["fichier"]})
	var rep: Dictionary = r.get("reponse", {}) as Dictionary
	if bool(rep.get("ok", true)) or not String(rep.get("error", "")).contains("fichier"):
		return false
	return true

func test_sans_effet_reel() -> bool:
	var k: ToolEcho = _k()
	var avant: int = k.journal.size()
	k.run({"action": "toolecho_call", "tool": "patch", "arguments": {}, "attendus": []})
	var r: Dictionary = k.run({"action": "toolecho_call", "tool": "patch", "arguments": {}, "attendus": []})
	if not bool(r.get("sans_effet", false)):
		return false
	if k.journal.size() != avant + 2:
		return false
	return true

func test_tool_manquant() -> bool:
	var k: ToolEcho = _k()
	var r: Dictionary = k.run({"action": "toolecho_call", "tool": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_attendus_vides() -> bool:
	var k: ToolEcho = _k()
	var r: Dictionary = k.run({"action": "toolecho_call", "tool": "x", "arguments": {}, "attendus": []})
	if not String(r.get("resultat", "")).contains("conforme"):
		return false
	return true

func test_journal_plafond() -> bool:
	var k: ToolEcho = _k()
	for i: int in range(70):
		k.run({"action": "toolecho_call", "tool": "t" + str(i), "arguments": {}, "attendus": []})
	if k.journal.size() != PLAFOND_JOURNAL:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_toolechokit/persist.json"
	var k1: ToolEcho = ToolEcho.new(chemin_etat, Callable())
	k1.run({"action": "toolecho_call", "tool": "p", "arguments": {}, "attendus": []})
	var k2: ToolEcho = ToolEcho.new(chemin_etat, Callable())
	if k2.journal.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: ToolEcho = ToolEcho.new("user://t_toolechokit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ToolEcho = ToolEcho.new("user://t_toolechokit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "toolecho_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ToolEcho = ToolEcho.new("user://t_toolechokit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "toolecho_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "toolecho_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ToolEcho = ToolEcho.new("user://t_toolechokit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "toolecho_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "toolecho_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
