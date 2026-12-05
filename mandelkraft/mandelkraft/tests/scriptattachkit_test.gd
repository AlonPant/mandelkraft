extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_attache_valide(): echecs += 1
	if not test_script_inconnu(): echecs += 1
	if not test_script_orphelin(): echecs += 1
	if not test_orphelin_avec_attaches(): echecs += 1
	if not test_attendu_manquant(): echecs += 1
	if not test_attendu_present(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[SCRIPTATTACHKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[SCRIPTATTACHKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_scriptattachkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ScriptAttach:
	return ScriptAttach.new("user://t_scriptattachkit/etat.json", Callable())

func test_attache_valide() -> bool:
	var k: ScriptAttach = _k()
	var r: Dictionary = k.run({"action": "scriptattach_scan", "attaches": {"N": "res://a.gd"}, "scripts": ["res://a.gd"], "attendus": {}})
	if int(r.get("invalides", []).size()) != 0:
		return false
	return true

func test_script_inconnu() -> bool:
	var k: ScriptAttach = _k()
	var r: Dictionary = k.run({"action": "scriptattach_scan", "attaches": {"N": "res://x.gd"}, "scripts": [], "attendus": {}})
	if int(r.get("invalides", []).size()) != 1:
		return false
	return true

func test_script_orphelin() -> bool:
	var k: ScriptAttach = _k()
	var r: Dictionary = k.run({"action": "scriptattach_scan", "attaches": {}, "scripts": ["res://a.gd"], "attendus": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_orphelin_avec_attaches() -> bool:
	var k: ScriptAttach = _k()
	var r: Dictionary = k.run({"action": "scriptattach_scan", "attaches": {"N": "res://a.gd"}, "scripts": ["res://a.gd", "res://b.gd"], "attendus": {}})
	if int(r.get("orphelins", []).size()) != 1:
		return false
	return true

func test_attendu_manquant() -> bool:
	var k: ScriptAttach = _k()
	var r: Dictionary = k.run({"action": "scriptattach_scan", "attaches": {}, "scripts": ["res://a.gd"], "attendus": {"Root": "res://a.gd"}})
	if not String(r.get("resultat", "")).contains("attendus manquants : 1"):
		return false
	return true

func test_attendu_present() -> bool:
	var k: ScriptAttach = _k()
	var r: Dictionary = k.run({"action": "scriptattach_scan", "attaches": {"Root": "res://a.gd"}, "scripts": ["res://a.gd"], "attendus": {"Root": "res://a.gd"}})
	if not String(r.get("resultat", "")).contains("attendus manquants : 0"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_scriptattachkit/persist.json"
	var k1: ScriptAttach = ScriptAttach.new(chemin_etat, Callable())
	k1.run({"action": "scriptattach_scan", "attaches": {"N": "res://a.gd"}, "scripts": ["res://a.gd"], "attendus": {}})
	var k2: ScriptAttach = ScriptAttach.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: ScriptAttach = ScriptAttach.new("user://t_scriptattachkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ScriptAttach = ScriptAttach.new("user://t_scriptattachkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "scriptattach_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ScriptAttach = ScriptAttach.new("user://t_scriptattachkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "scriptattach_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "scriptattach_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ScriptAttach = ScriptAttach.new("user://t_scriptattachkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "scriptattach_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "scriptattach_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
