extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_sonde_valide(): echecs += 1
	if not test_port_invalide(): echecs += 1
	if not test_latence_hors_plafond(): echecs += 1
	if not test_moyenne(): echecs += 1
	if not test_pertes(): echecs += 1
	if not test_plafond(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[NETDIAGKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[NETDIAGKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_netdiagkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> NetDiag:
	return NetDiag.new("user://t_netdiagkit/etat.json", Callable())

func test_sonde_valide() -> bool:
	var k: NetDiag = _k()
	var r: Dictionary = k.run({"action": "netdiag_run", "port": 11434, "latence": 8, "perte": 0})
	if not bool(r.get("ok", false)):
		return false
	return true

func test_port_invalide() -> bool:
	var k: NetDiag = _k()
	var r: Dictionary = k.run({"action": "netdiag_run", "port": 0, "latence": 5})
	if bool(r.get("ok", true)):
		return false
	return true

func test_latence_hors_plafond() -> bool:
	var k: NetDiag = _k()
	var r: Dictionary = k.run({"action": "netdiag_run", "port": 80, "latence": NetDiag.LATENCE_MAX_MS + 1})
	if bool(r.get("ok", true)):
		return false
	return true

func test_moyenne() -> bool:
	var k: NetDiag = _k()
	k.run({"action": "netdiag_run", "port": 80, "latence": 10})
	k.run({"action": "netdiag_run", "port": 80, "latence": 20})
	if not k.rapport().contains("latence moyenne : 15 ms"):
		return false
	return true

func test_pertes() -> bool:
	var k: NetDiag = _k()
	k.run({"action": "netdiag_run", "port": 80, "latence": 10, "perte": 1})
	k.run({"action": "netdiag_run", "port": 80, "latence": 20})
	if not k.rapport().contains("pertes : 1/2"):
		return false
	return true

func test_plafond() -> bool:
	var k: NetDiag = _k()
	for i: int in range(NetDiag.PLAFOND_SONDES + 10):
		k.run({"action": "netdiag_run", "port": 80, "latence": 1})
	if k.sondes.size() != NetDiag.PLAFOND_SONDES:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_netdiagkit/persist.json"
	var k1: NetDiag = NetDiag.new(chemin_etat, Callable())
	k1.run({"action": "netdiag_run", "port": 443, "latence": 33})
	var k2: NetDiag = NetDiag.new(chemin_etat, Callable())
	if k2.sondes.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: NetDiag = NetDiag.new("user://t_netdiagkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: NetDiag = NetDiag.new("user://t_netdiagkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "netdiag_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: NetDiag = NetDiag.new("user://t_netdiagkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "netdiag_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "netdiag_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: NetDiag = NetDiag.new("user://t_netdiagkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "netdiag_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "netdiag_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
