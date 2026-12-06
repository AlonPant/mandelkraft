extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_cle_connue(): echecs += 1
	if not test_cle_inconnue(): echecs += 1
	if not test_defaut_inutile(): echecs += 1
	if not test_section_orpheline(): echecs += 1
	if not test_section_vivante(): echecs += 1
	if not test_audit_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[PROJECTSETTINGSKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[PROJECTSETTINGSKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_projectsettingskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ProjectSettingsKit:
	return ProjectSettingsKit.new("user://t_projectsettingskit/etat.json", Callable())

func test_cle_connue() -> bool:
	var k: ProjectSettingsKit = _k()
	var r: Dictionary = k.run({"action": "projectsettings_audit", "cles": {"a/b": "1"}, "connues": ["a/b"], "defauts": {}})
	if int(r.get("inconnues", []).size()) != 0:
		return false
	return true

func test_cle_inconnue() -> bool:
	var k: ProjectSettingsKit = _k()
	var r: Dictionary = k.run({"action": "projectsettings_audit", "cles": {"x/y": "1"}, "connues": [], "defauts": {}})
	if int(r.get("inconnues", []).size()) != 1:
		return false
	return true

func test_defaut_inutile() -> bool:
	var k: ProjectSettingsKit = _k()
	var r: Dictionary = k.run({"action": "projectsettings_audit", "cles": {"a/b": "v"}, "connues": ["a/b"], "defauts": {"a/b": "v"}})
	if not str(r.get("resultat", "")).contains("defaut inutiles : 1"):
		return false
	return true

func test_section_orpheline() -> bool:
	var k: ProjectSettingsKit = _k()
	var r: Dictionary = k.run({"action": "projectsettings_audit", "cles": {"zone/cle": "1"}, "connues": [], "defauts": {}})
	if int(r.get("orphelines", []).size()) != 1:
		return false
	return true

func test_section_vivante() -> bool:
	var k: ProjectSettingsKit = _k()
	var r: Dictionary = k.run({"action": "projectsettings_audit", "cles": {"zone/cle": "1"}, "connues": ["zone/cle"], "defauts": {}})
	if int(r.get("orphelines", []).size()) != 0:
		return false
	return true

func test_audit_vide() -> bool:
	var k: ProjectSettingsKit = _k()
	var r: Dictionary = k.run({"action": "projectsettings_audit", "cles": {}, "connues": [], "defauts": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_projectsettingskit/persist.json"
	var k1: ProjectSettingsKit = ProjectSettingsKit.new(chemin_etat, Callable())
	k1.run({"action": "projectsettings_audit", "cles": {"a/b": "1"}, "connues": [], "defauts": {}})
	var k2: ProjectSettingsKit = ProjectSettingsKit.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: ProjectSettingsKit = ProjectSettingsKit.new("user://t_projectsettingskit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ProjectSettingsKit = ProjectSettingsKit.new("user://t_projectsettingskit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "projectsettings_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: ProjectSettingsKit = ProjectSettingsKit.new("user://t_projectsettingskit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "projectsettings_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "projectsettings_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ProjectSettingsKit = ProjectSettingsKit.new("user://t_projectsettingskit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "projectsettings_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "projectsettings_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
