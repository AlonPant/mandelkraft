extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_bump_premiere_version(): echecs += 1
	if not test_bump_successif(): echecs += 1
	if not test_changelog(): echecs += 1
	if not test_signature(): echecs += 1
	if not test_show_inconnu(): echecs += 1
	if not test_tool_manquant(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TOOLVERSIONKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TOOLVERSIONKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_toolversionkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ToolVersion:
	return ToolVersion.new("user://t_toolversionkit/etat.json", Callable())

func test_bump_premiere_version() -> bool:
	var k: ToolVersion = _k()
	var r: Dictionary = k.run({"action": "toolversion_bump", "tool": "a", "note": "init"})
	if not String(r.get("resultat", "")).contains("v0 -> v1"):
		return false
	return true

func test_bump_successif() -> bool:
	var k: ToolVersion = _k()
	k.run({"action": "toolversion_bump", "tool": "a"})
	k.run({"action": "toolversion_bump", "tool": "a"})
	var r: Dictionary = k.run({"action": "toolversion_show", "tool": "a"})
	if not String(r.get("resultat", "")).contains("v2"):
		return false
	return true

func test_changelog() -> bool:
	var k: ToolVersion = _k()
	k.run({"action": "toolversion_bump", "tool": "a", "note": "creation"})
	var r: Dictionary = k.run({"action": "toolversion_show", "tool": "a"})
	if not String(r.get("resultat", "")).contains("creation"):
		return false
	return true

func test_signature() -> bool:
	var k: ToolVersion = _k()
	k.run({"action": "toolversion_bump", "tool": "a", "signature": "x:int"})
	var r: Dictionary = k.run({"action": "toolversion_show", "tool": "a"})
	if not String(r.get("resultat", "")).contains("x:int"):
		return false
	return true

func test_show_inconnu() -> bool:
	var k: ToolVersion = _k()
	var r: Dictionary = k.run({"action": "toolversion_show", "tool": "zzz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_tool_manquant() -> bool:
	var k: ToolVersion = _k()
	var r: Dictionary = k.run({"action": "toolversion_bump", "tool": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_toolversionkit/persist.json"
	var k1: ToolVersion = ToolVersion.new(chemin_etat, Callable())
	k1.run({"action": "toolversion_bump", "tool": "p", "note": "n1"})
	var k2: ToolVersion = ToolVersion.new(chemin_etat, Callable())
	if int(k2.versions.get("p", 0)) != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: ToolVersion = ToolVersion.new("user://t_toolversionkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ToolVersion = ToolVersion.new("user://t_toolversionkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "toolversion_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ToolVersion = ToolVersion.new("user://t_toolversionkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "toolversion_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "toolversion_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ToolVersion = ToolVersion.new("user://t_toolversionkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "toolversion_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "toolversion_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
