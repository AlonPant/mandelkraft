extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_bornes(): echecs += 1
	if not test_milieu(): echecs += 1
	if not test_deterministe(): echecs += 1
	if not test_hex_invalide(): echecs += 1
	if not test_nombre_hors_plafond(): echecs += 1
	if not test_nombre_minimum(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[COLORSCALEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[COLORSCALEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_colorscalekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ColorScale:
	return ColorScale.new("user://t_colorscalekit/etat.json", Callable())

func test_bornes() -> bool:
	var k: ColorScale = _k()
	var r: Dictionary = k.run({"action": "colorscale_sample", "depart": "000000", "arrivee": "ffffff", "nombre": 3})
	var c: Array = r.get("couleurs", [])
	if c.size() != 3 or String(c[0]) != "000000" or String(c[2]) != "ffffff":
		return false
	return true

func test_milieu() -> bool:
	var k: ColorScale = _k()
	var r: Dictionary = k.run({"action": "colorscale_sample", "depart": "000000", "arrivee": "ffffff", "nombre": 3})
	var c: Array = r.get("couleurs", [])
	if String(c[1]) != "808080":
		return false
	return true

func test_deterministe() -> bool:
	var k: ColorScale = _k()
	var r1: Dictionary = k.run({"action": "colorscale_sample", "depart": "ff0000", "arrivee": "00ff00", "nombre": 5})
	var r2: Dictionary = k.run({"action": "colorscale_sample", "depart": "ff0000", "arrivee": "00ff00", "nombre": 5})
	if String(r1.get("resultat", "")) != String(r2.get("resultat", "")):
		return false
	return true

func test_hex_invalide() -> bool:
	var k: ColorScale = _k()
	var r: Dictionary = k.run({"action": "colorscale_sample", "depart": "zzz", "arrivee": "ffffff", "nombre": 3})
	if bool(r.get("ok", true)):
		return false
	return true

func test_nombre_hors_plafond() -> bool:
	var k: ColorScale = _k()
	var r: Dictionary = k.run({"action": "colorscale_sample", "depart": "000000", "arrivee": "ffffff", "nombre": 100})
	if bool(r.get("ok", true)):
		return false
	return true

func test_nombre_minimum() -> bool:
	var k: ColorScale = _k()
	var r: Dictionary = k.run({"action": "colorscale_sample", "depart": "000000", "arrivee": "ffffff", "nombre": 2})
	var c: Array = r.get("couleurs", [])
	if c.size() != 2:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_colorscalekit/persist.json"
	var k1: ColorScale = ColorScale.new(chemin_etat, Callable())
	k1.run({"action": "colorscale_sample", "depart": "000000", "arrivee": "ffffff", "nombre": 3})
	var k2: ColorScale = ColorScale.new(chemin_etat, Callable())
	if k2.echelles.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: ColorScale = ColorScale.new("user://t_colorscalekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ColorScale = ColorScale.new("user://t_colorscalekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "colorscale_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ColorScale = ColorScale.new("user://t_colorscalekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "colorscale_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "colorscale_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ColorScale = ColorScale.new("user://t_colorscalekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "colorscale_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "colorscale_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
