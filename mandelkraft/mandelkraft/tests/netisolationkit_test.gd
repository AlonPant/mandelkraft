extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_declaration(): echecs += 1
	if not test_fuite_detectee(): echecs += 1
	if not test_pas_de_fuite_hors_isole(): echecs += 1
	if not test_point_inconnu(): echecs += 1
	if not test_point_manquant(): echecs += 1
	if not test_rapport(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[NETISOLATIONKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[NETISOLATIONKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_netisolationkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> NetIsolation:
	return NetIsolation.new("user://t_netisolationkit/etat.json", Callable())

func test_declaration() -> bool:
	var k: NetIsolation = _k()
	var r: Dictionary = k.run({"action": "netisolation_check", "point": "p1", "autorise": true})
	if not String(r.get("resultat", "")).contains("autorise"):
		return false
	return true

func test_fuite_detectee() -> bool:
	var k: NetIsolation = _k()
	k.run({"action": "netisolation_check", "point": "web", "autorise": false})
	k.mode_isole = true
	var r: Dictionary = k.run({"action": "netisolation_check", "point": "web"})
	if not bool(r.get("fuite", false)):
		return false
	return true

func test_pas_de_fuite_hors_isole() -> bool:
	var k: NetIsolation = _k()
	k.run({"action": "netisolation_check", "point": "web", "autorise": false})
	var r: Dictionary = k.run({"action": "netisolation_check", "point": "web"})
	if bool(r.get("fuite", true)):
		return false
	return true

func test_point_inconnu() -> bool:
	var k: NetIsolation = _k()
	var r: Dictionary = k.run({"action": "netisolation_check", "point": "zzz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_point_manquant() -> bool:
	var k: NetIsolation = _k()
	var r: Dictionary = k.run({"action": "netisolation_check", "point": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_rapport() -> bool:
	var k: NetIsolation = _k()
	k.run({"action": "netisolation_check", "point": "p", "autorise": true})
	if not k.rapport().contains("points declares : 1/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_netisolationkit/persist.json"
	var k1: NetIsolation = NetIsolation.new(chemin_etat, Callable())
	k1.run({"action": "netisolation_check", "point": "p", "autorise": true})
	var k2: NetIsolation = NetIsolation.new(chemin_etat, Callable())
	if not k2.points.has("p"):
		return false
	return true

func test_self_test() -> bool:
	var k: NetIsolation = NetIsolation.new("user://t_netisolationkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: NetIsolation = NetIsolation.new("user://t_netisolationkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "netisolation_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: NetIsolation = NetIsolation.new("user://t_netisolationkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "netisolation_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "netisolation_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: NetIsolation = NetIsolation.new("user://t_netisolationkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "netisolation_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "netisolation_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
