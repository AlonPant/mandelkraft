extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_objectif_atteint(): echecs += 1
	if not test_ecart(): echecs += 1
	if not test_propositions_plafonnees(): echecs += 1
	if not test_aucun_ecart(): echecs += 1
	if not test_objectif_vide(): echecs += 1
	if not test_maj_objectif(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[VISIONREFRESHKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[VISIONREFRESHKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_visionrefreshkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> VisionRefresh:
	return VisionRefresh.new("user://t_visionrefreshkit/etat.json", Callable())

func test_objectif_atteint() -> bool:
	var k: VisionRefresh = _k()
	var r: Dictionary = k.run({"action": "visionrefresh_run", "objectif": "o", "atteint": true})
	if not String(r.get("resultat", "")).contains("atteints : 1"):
		return false
	return true

func test_ecart() -> bool:
	var k: VisionRefresh = _k()
	var r: Dictionary = k.run({"action": "visionrefresh_run", "objectif": "o", "atteint": false})
	if not String(r.get("resultat", "")).contains("ecarts : o"):
		return false
	return true

func test_propositions_plafonnees() -> bool:
	var k: VisionRefresh = _k()
	for i: int in range(8):
		k.run({"action": "visionrefresh_run", "objectif": "o" + str(i), "atteint": false})
	var r: Dictionary = k.run({"action": "visionrefresh_run", "objectif": "oz", "atteint": false})
	if not String(r.get("resultat", "")).contains("propositions (5)"):
		return false
	return true

func test_aucun_ecart() -> bool:
	var k: VisionRefresh = _k()
	k.run({"action": "visionrefresh_run", "objectif": "o", "atteint": true})
	var r: Dictionary = k.run({"action": "visionrefresh_run", "objectif": "p", "atteint": true})
	if not String(r.get("resultat", "")).contains("aucun ecart"):
		return false
	return true

func test_objectif_vide() -> bool:
	var k: VisionRefresh = _k()
	var r: Dictionary = k.run({"action": "visionrefresh_run", "objectif": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_maj_objectif() -> bool:
	var k: VisionRefresh = _k()
	k.run({"action": "visionrefresh_run", "objectif": "o", "atteint": false})
	var r: Dictionary = k.run({"action": "visionrefresh_run", "objectif": "o", "atteint": true})
	if not String(r.get("resultat", "")).contains("aucun ecart"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_visionrefreshkit/persist.json"
	var k1: VisionRefresh = VisionRefresh.new(chemin_etat, Callable())
	k1.run({"action": "visionrefresh_run", "objectif": "o", "atteint": true})
	var k2: VisionRefresh = VisionRefresh.new(chemin_etat, Callable())
	if not k2.objectifs.has("o"):
		return false
	return true

func test_self_test() -> bool:
	var k: VisionRefresh = VisionRefresh.new("user://t_visionrefreshkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: VisionRefresh = VisionRefresh.new("user://t_visionrefreshkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "visionrefresh_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: VisionRefresh = VisionRefresh.new("user://t_visionrefreshkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "visionrefresh_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "visionrefresh_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: VisionRefresh = VisionRefresh.new("user://t_visionrefreshkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "visionrefresh_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "visionrefresh_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
