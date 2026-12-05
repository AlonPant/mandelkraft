extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_delai_fixe(): echecs += 1
	if not test_coupure(): echecs += 1
	if not test_determinisme(): echecs += 1
	if not test_delai_negatif(): echecs += 1
	if not test_etapes_vides(): echecs += 1
	if not test_total_cumule(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[LATENCYSIMKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[LATENCYSIMKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_latencysimkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> LatencySim:
	return LatencySim.new("user://t_latencysimkit/etat.json", Callable())

func test_delai_fixe() -> bool:
	var k: LatencySim = _k()
	var r: Dictionary = k.run({"action": "latencysim_run", "etapes": [{"type": "fixe", "delai": 50}]})
	if int(r.get("total", 0)) != 50:
		return false
	return true

func test_coupure() -> bool:
	var k: LatencySim = _k()
	var r: Dictionary = k.run({"action": "latencysim_run", "etapes": [{"type": "coupure"}]})
	if int(r.get("coupures", 0)) != 1:
		return false
	return true

func test_determinisme() -> bool:
	var k: LatencySim = _k()
	var etapes: Array = [{"type": "variable", "delai": 100, "amplitude": 50}, {"type": "variable", "delai": 100, "amplitude": 50}]
	var r1: Dictionary = k.run({"action": "latencysim_run", "etapes": etapes})
	var r2: Dictionary = k.run({"action": "latencysim_run", "etapes": etapes})
	if int(r1.get("total", 0)) != int(r2.get("total", -1)):
		return false
	return true

func test_delai_negatif() -> bool:
	var k: LatencySim = _k()
	var r: Dictionary = k.run({"action": "latencysim_run", "etapes": [{"type": "fixe", "delai": -5}]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_etapes_vides() -> bool:
	var k: LatencySim = _k()
	var r: Dictionary = k.run({"action": "latencysim_run", "etapes": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_total_cumule() -> bool:
	var k: LatencySim = _k()
	var r: Dictionary = k.run({"action": "latencysim_run", "etapes": [{"type": "fixe", "delai": 10}, {"type": "fixe", "delai": 20}, {"type": "fixe", "delai": 30}]})
	if int(r.get("total", 0)) != 60:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_latencysimkit/persist.json"
	var k1: LatencySim = LatencySim.new(chemin_etat, Callable())
	k1.run({"action": "latencysim_run", "etapes": [{"type": "fixe", "delai": 42}]})
	var k2: LatencySim = LatencySim.new(chemin_etat, Callable())
	if not k2.dernier_resultat.contains("42 ms"):
		return false
	return true

func test_self_test() -> bool:
	var k: LatencySim = LatencySim.new("user://t_latencysimkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: LatencySim = LatencySim.new("user://t_latencysimkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "latencysim_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: LatencySim = LatencySim.new("user://t_latencysimkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "latencysim_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "latencysim_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: LatencySim = LatencySim.new("user://t_latencysimkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "latencysim_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "latencysim_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
