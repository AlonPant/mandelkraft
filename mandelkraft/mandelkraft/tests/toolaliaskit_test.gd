extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_add_et_resolve(): echecs += 1
	if not test_ambiguite_refusee(): echecs += 1
	if not test_readdition_idempotente(): echecs += 1
	if not test_resolve_sans_alias(): echecs += 1
	if not test_champ_manquant(): echecs += 1
	if not test_alias_manquant(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TOOLALIASKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TOOLALIASKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_toolaliaskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ToolAlias:
	return ToolAlias.new("user://t_toolaliaskit/etat.json", Callable())

func test_add_et_resolve() -> bool:
	var k: ToolAlias = _k()
	k.run({"action": "toolalias_add", "alias": "pk", "canonique": "patchkit"})
	var r: Dictionary = k.run({"action": "toolalias_resolve", "alias": "pk"})
	if String(r.get("canonique", "")) != "patchkit":
		return false
	return true

func test_ambiguite_refusee() -> bool:
	var k: ToolAlias = _k()
	k.run({"action": "toolalias_add", "alias": "pk", "canonique": "patchkit"})
	var r: Dictionary = k.run({"action": "toolalias_add", "alias": "pk", "canonique": "packkit"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_readdition_idempotente() -> bool:
	var k: ToolAlias = _k()
	k.run({"action": "toolalias_add", "alias": "pk", "canonique": "patchkit"})
	var r: Dictionary = k.run({"action": "toolalias_add", "alias": "pk", "canonique": "patchkit"})
	if not bool(r.get("ok", false)):
		return false
	return true

func test_resolve_sans_alias() -> bool:
	var k: ToolAlias = _k()
	var r: Dictionary = k.run({"action": "toolalias_resolve", "alias": "inconnu"})
	if not bool(r.get("ok", false)) or String(r.get("canonique", "")) != "inconnu":
		return false
	return true

func test_champ_manquant() -> bool:
	var k: ToolAlias = _k()
	var r: Dictionary = k.run({"action": "toolalias_add", "alias": "", "canonique": "c"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_alias_manquant() -> bool:
	var k: ToolAlias = _k()
	var r: Dictionary = k.run({"action": "toolalias_resolve", "alias": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_toolaliaskit/persist.json"
	var k1: ToolAlias = ToolAlias.new(chemin_etat, Callable())
	k1.run({"action": "toolalias_add", "alias": "p", "canonique": "patchkit"})
	var k2: ToolAlias = ToolAlias.new(chemin_etat, Callable())
	if String(k2.alias.get("p", "")) != "patchkit":
		return false
	return true

func test_self_test() -> bool:
	var k: ToolAlias = ToolAlias.new("user://t_toolaliaskit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ToolAlias = ToolAlias.new("user://t_toolaliaskit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "toolalias_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ToolAlias = ToolAlias.new("user://t_toolaliaskit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "toolalias_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "toolalias_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ToolAlias = ToolAlias.new("user://t_toolaliaskit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "toolalias_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "toolalias_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
