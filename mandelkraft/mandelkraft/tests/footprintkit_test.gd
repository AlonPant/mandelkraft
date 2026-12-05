extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_set_budgets(): echecs += 1
	if not test_usage_par_domaine(): echecs += 1
	if not test_alerte_budget(): echecs += 1
	if not test_sans_alerte(): echecs += 1
	if not test_domaine_manquant(): echecs += 1
	if not test_valeur_negative(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[FOOTPRINTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[FOOTPRINTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_footprintkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Footprint:
	return Footprint.new("user://t_footprintkit/etat.json", Callable())

func test_set_budgets() -> bool:
	var k: Footprint = _k()
	var r: Dictionary = k.run({"action": "footprint_set", "budget_ram": 2000, "budget_vram": 1000})
	if not bool(r.get("ok", false)):
		return false
	if int(k.config.get("budget_ram", -1)) != 2000:
		return false
	return true

func test_usage_par_domaine() -> bool:
	var k: Footprint = _k()
	k.run({"action": "footprint_usage", "domaine": "ia", "ram": 100, "vram": 50})
	k.run({"action": "footprint_usage", "domaine": "ui", "ram": 30, "vram": 20})
	var r: Dictionary = k.run({"action": "footprint_status"})
	if int(r.get("total_ram", -1)) != 130:
		return false
	if int(r.get("total_vram", -1)) != 70:
		return false
	return true

func test_alerte_budget() -> bool:
	var k: Footprint = _k()
	k.run({"action": "footprint_set", "budget_ram": 1000, "budget_vram": 1000})
	k.run({"action": "footprint_usage", "domaine": "ia", "ram": 950, "vram": 0})
	var r: Dictionary = k.run({"action": "footprint_status"})
	var alertes: Array = r.get("alertes", []) as Array
	if alertes.is_empty():
		return false
	return true

func test_sans_alerte() -> bool:
	var k: Footprint = _k()
	k.run({"action": "footprint_set", "budget_ram": 100000, "budget_vram": 100000})
	k.run({"action": "footprint_usage", "domaine": "ia", "ram": 100, "vram": 100})
	var r: Dictionary = k.run({"action": "footprint_status"})
	var alertes: Array = r.get("alertes", []) as Array
	if not alertes.is_empty():
		return false
	return true

func test_domaine_manquant() -> bool:
	var k: Footprint = _k()
	var r: Dictionary = k.run({"action": "footprint_usage", "domaine": "", "ram": 1, "vram": 1})
	if bool(r.get("ok", true)):
		return false
	return true

func test_valeur_negative() -> bool:
	var k: Footprint = _k()
	var r: Dictionary = k.run({"action": "footprint_usage", "domaine": "x", "ram": -5, "vram": 0})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_footprintkit/persist.json"
	var k1: Footprint = Footprint.new(chemin_etat, Callable())
	k1.run({"action": "footprint_usage", "domaine": "ia", "ram": 111, "vram": 22})
	var k2: Footprint = Footprint.new(chemin_etat, Callable())
	if not k2.consommation.has("ia"):
		return false
	return true

func test_self_test() -> bool:
	var k: Footprint = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: Footprint = Footprint.new("user://t_footprintkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "footprint_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: Footprint = Footprint.new("user://t_footprintkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "footprint_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "footprint_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Footprint = Footprint.new("user://t_footprintkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "footprint_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "footprint_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
