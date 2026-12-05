extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_vision_valide(): echecs += 1
	if not test_vision_inconnue(): echecs += 1
	if not test_palette_courte(): echecs += 1
	if not test_hex_invalide(): echecs += 1
	if not test_couleurs_identiques(): echecs += 1
	if not test_couleurs_lointaines(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[CBVISKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[CBVISKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_cbviskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> CbVis:
	return CbVis.new("user://t_cbviskit/etat.json", Callable())

func test_vision_valide() -> bool:
	var k: CbVis = _k()
	var r: Dictionary = k.run({"action": "cbvis_check", "vision": "deuteranopie", "couleurs": ["ff0000", "0000ff"]})
	if not String(r.get("resultat", "")).contains("vision : deuteranopie"):
		return false
	return true

func test_vision_inconnue() -> bool:
	var k: CbVis = _k()
	var r: Dictionary = k.run({"action": "cbvis_check", "vision": "x", "couleurs": ["ff0000", "00ff00"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_palette_courte() -> bool:
	var k: CbVis = _k()
	var r: Dictionary = k.run({"action": "cbvis_check", "vision": "protanopie", "couleurs": ["ff0000"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_hex_invalide() -> bool:
	var k: CbVis = _k()
	var r: Dictionary = k.run({"action": "cbvis_check", "vision": "protanopie", "couleurs": ["ff00", "00ff00"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_couleurs_identiques() -> bool:
	var k: CbVis = _k()
	var r: Dictionary = k.run({"action": "cbvis_check", "vision": "protanopie", "couleurs": ["ff0000", "ff0000"]})
	if bool(r.get("lisible", true)):
		return false
	return true

func test_couleurs_lointaines() -> bool:
	var k: CbVis = _k()
	var r: Dictionary = k.run({"action": "cbvis_check", "vision": "protanopie", "couleurs": ["000000", "ffffff"]})
	if not bool(r.get("lisible", false)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_cbviskit/persist.json"
	var k1: CbVis = CbVis.new(chemin_etat, Callable())
	k1.run({"action": "cbvis_check", "vision": "protanopie", "couleurs": ["000000", "ffffff"]})
	var k2: CbVis = CbVis.new(chemin_etat, Callable())
	if k2.palettes.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: CbVis = CbVis.new("user://t_cbviskit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: CbVis = CbVis.new("user://t_cbviskit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "cbvis_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: CbVis = CbVis.new("user://t_cbviskit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "cbvis_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "cbvis_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: CbVis = CbVis.new("user://t_cbviskit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "cbvis_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "cbvis_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
