extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_set_get(): echecs += 1
	if not test_cle_invalide(): echecs += 1
	if not test_port_hors_plage(): echecs += 1
	if not test_endpoint_invalide(): echecs += 1
	if not test_get_non_configuree(): echecs += 1
	if not test_validate_incomplet(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[NETCONFIGKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[NETCONFIGKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_netconfigkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> NetConfig:
	return NetConfig.new("user://t_netconfigkit/etat.json", Callable())

func test_set_get() -> bool:
	var k: NetConfig = _k()
	k.run({"action": "netconfig_set", "cle": "timeout_ms", "valeur": 30000})
	var r: Dictionary = k.run({"action": "netconfig_get", "cle": "timeout_ms"})
	if int(r.get("valeur", 0)) != 30000:
		return false
	return true

func test_cle_invalide() -> bool:
	var k: NetConfig = _k()
	var r: Dictionary = k.run({"action": "netconfig_set", "cle": "magie", "valeur": 1})
	if bool(r.get("ok", true)):
		return false
	return true

func test_port_hors_plage() -> bool:
	var k: NetConfig = _k()
	var r: Dictionary = k.run({"action": "netconfig_set", "cle": "port", "valeur": 70000})
	if bool(r.get("ok", true)):
		return false
	return true

func test_endpoint_invalide() -> bool:
	var k: NetConfig = _k()
	var r: Dictionary = k.run({"action": "netconfig_set", "cle": "endpoint", "valeur": "ftp://x"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_get_non_configuree() -> bool:
	var k: NetConfig = _k()
	var r: Dictionary = k.run({"action": "netconfig_get", "cle": "port"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_validate_incomplet() -> bool:
	var k: NetConfig = _k()
	var r: Dictionary = k.run({"action": "netconfig_validate"})
	if bool(r.get("valide", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_netconfigkit/persist.json"
	var k1: NetConfig = NetConfig.new(chemin_etat, Callable())
	k1.run({"action": "netconfig_set", "cle": "port", "valeur": 8080})
	var k2: NetConfig = NetConfig.new(chemin_etat, Callable())
	if int(k2.valeurs.get("port", 0)) != 8080:
		return false
	return true

func test_self_test() -> bool:
	var k: NetConfig = NetConfig.new("user://t_netconfigkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: NetConfig = NetConfig.new("user://t_netconfigkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "netconfig_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: NetConfig = NetConfig.new("user://t_netconfigkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "netconfig_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "netconfig_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: NetConfig = NetConfig.new("user://t_netconfigkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "netconfig_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "netconfig_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
