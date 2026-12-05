extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_visiter_et_scan(): echecs += 1
	if not test_scan_sans_angle_mort(): echecs += 1
	if not test_scan_plafond_propositions(): echecs += 1
	if not test_chemin_manquant(): echecs += 1
	if not test_inventaire_vide(): echecs += 1
	if not test_compteur_visites(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[BLINDSPOTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[BLINDSPOTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_blindspotkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> BlindSpot:
	return BlindSpot.new("user://t_blindspotkit/etat.json", Callable())

func test_visiter_et_scan() -> bool:
	var k: BlindSpot = _k()
	k.run({"action": "blindspot_visiter", "chemin": "res://a.gd"})
	var r: Dictionary = k.run({"action": "blindspot_scan", "inventaire": ["res://a.gd", "res://b.gd"]})
	if String(r.get("resultat", "")) != "propositions d exploration : res://b.gd":
		return false
	return true

func test_scan_sans_angle_mort() -> bool:
	var k: BlindSpot = _k()
	k.run({"action": "blindspot_visiter", "chemin": "res://a.gd"})
	var r: Dictionary = k.run({"action": "blindspot_scan", "inventaire": ["res://a.gd"]})
	if not String(r.get("resultat", "")).contains("aucun angle mort"):
		return false
	return true

func test_scan_plafond_propositions() -> bool:
	var k: BlindSpot = _k()
	var inv: Array = ["f1", "f2", "f3", "f4", "f5", "f6", "f7"]
	var r: Dictionary = k.run({"action": "blindspot_scan", "inventaire": inv})
	if (r.get("jamais_visites", []) as Array).size() != PROPOSITIONS_MAX:
		return false
	return true

func test_chemin_manquant() -> bool:
	var k: BlindSpot = _k()
	var r: Dictionary = k.run({"action": "blindspot_visiter", "chemin": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_inventaire_vide() -> bool:
	var k: BlindSpot = _k()
	var r: Dictionary = k.run({"action": "blindspot_scan", "inventaire": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_compteur_visites() -> bool:
	var k: BlindSpot = _k()
	k.run({"action": "blindspot_visiter", "chemin": "res://a.gd"})
	k.run({"action": "blindspot_visiter", "chemin": "res://a.gd"})
	var r: Dictionary = k.run({"action": "blindspot_report"})
	if not String(r.get("resultat", "")).contains("res://a.gd : 2 visite(s)"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_blindspotkit/persist.json"
	var k1: BlindSpot = BlindSpot.new(chemin_etat, Callable())
	k1.run({"action": "blindspot_visiter", "chemin": "res://p.gd"})
	var k2: BlindSpot = BlindSpot.new(chemin_etat, Callable())
	if int(k2.visites.get("res://p.gd", 0)) != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: BlindSpot = BlindSpot.new("user://t_blindspotkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: BlindSpot = BlindSpot.new("user://t_blindspotkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "blindspot_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: BlindSpot = BlindSpot.new("user://t_blindspotkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "blindspot_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "blindspot_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: BlindSpot = BlindSpot.new("user://t_blindspotkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "blindspot_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "blindspot_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
