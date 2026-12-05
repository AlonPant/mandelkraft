extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_save_et_apply(): echecs += 1
	if not test_ordre_sections(): echecs += 1
	if not test_apply_inconnu(): echecs += 1
	if not test_sections_vides(): echecs += 1
	if not test_empreinte_stable(): echecs += 1
	if not test_usages_comptes(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[CONTEXTREUSEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[CONTEXTREUSEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_contextreusekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ContextReuse:
	return ContextReuse.new("user://t_contextreusekit/etat.json", Callable())

func test_save_et_apply() -> bool:
	var k: ContextReuse = _k()
	k.run({"action": "contextreuse_save", "type": "patch", "sections": ["objectif", "contraintes"]})
	var r: Dictionary = k.run({"action": "contextreuse_apply", "type": "patch"})
	if (r.get("sections", []) as Array).size() != 2:
		return false
	return true

func test_ordre_sections() -> bool:
	var k: ContextReuse = _k()
	k.run({"action": "contextreuse_save", "type": "t", "sections": ["a", "b", "c"]})
	var r: Dictionary = k.run({"action": "contextreuse_apply", "type": "t"})
	if ", ".join(r.get("sections", [])) != "a, b, c":
		return false
	return true

func test_apply_inconnu() -> bool:
	var k: ContextReuse = _k()
	var r: Dictionary = k.run({"action": "contextreuse_apply", "type": "zz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_sections_vides() -> bool:
	var k: ContextReuse = _k()
	var r: Dictionary = k.run({"action": "contextreuse_save", "type": "t", "sections": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_empreinte_stable() -> bool:
	var k: ContextReuse = _k()
	var r1: Dictionary = k.run({"action": "contextreuse_save", "type": "t", "sections": ["a", "b"]})
	var r2: Dictionary = k.run({"action": "contextreuse_save", "type": "t", "sections": ["a", "b"]})
	if String(r1.get("empreinte", "")) != String(r2.get("empreinte", "")):
		return false
	return true

func test_usages_comptes() -> bool:
	var k: ContextReuse = _k()
	k.run({"action": "contextreuse_save", "type": "t", "sections": ["a"]})
	k.run({"action": "contextreuse_apply", "type": "t"})
	k.run({"action": "contextreuse_apply", "type": "t"})
	var r: Dictionary = k.run({"action": "contextreuse_report"})
	if not String(r.get("resultat", "")).contains("2 usage(s)"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_contextreusekit/persist.json"
	var k1: ContextReuse = ContextReuse.new(chemin_etat, Callable())
	k1.run({"action": "contextreuse_save", "type": "p", "sections": ["s1"]})
	var k2: ContextReuse = ContextReuse.new(chemin_etat, Callable())
	if not k2.gabarits.has("p"):
		return false
	return true

func test_self_test() -> bool:
	var k: ContextReuse = ContextReuse.new("user://t_contextreusekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ContextReuse = ContextReuse.new("user://t_contextreusekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "contextreuse_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ContextReuse = ContextReuse.new("user://t_contextreusekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "contextreuse_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "contextreuse_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ContextReuse = ContextReuse.new("user://t_contextreusekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "contextreuse_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "contextreuse_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
