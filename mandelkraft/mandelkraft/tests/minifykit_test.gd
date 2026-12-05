extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_espaces_reduits(): echecs += 1
	if not test_lignes_vides_retirees(): echecs += 1
	if not test_commentaires_conserves(): echecs += 1
	if not test_commentaires_retires(): echecs += 1
	if not test_gain_mesure(): echecs += 1
	if not test_texte_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[MINIFYKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[MINIFYKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_minifykit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Minify:
	return Minify.new("user://t_minifykit/etat.json", Callable())

func test_espaces_reduits() -> bool:
	var k: Minify = _k()
	var r: Dictionary = k.run({"action": "minify_run", "texte": "var  a  =  1"})
	if String(r.get("texte", "")) != "var a = 1":
		return false
	return true

func test_lignes_vides_retirees() -> bool:
	var k: Minify = _k()
	var r: Dictionary = k.run({"action": "minify_run", "texte": "a\n\n\nb"})
	if String(r.get("texte", "")) != "a\nb":
		return false
	return true

func test_commentaires_conserves() -> bool:
	var k: Minify = _k()
	var r: Dictionary = k.run({"action": "minify_run", "texte": "# note\na"})
	if not String(r.get("texte", "")).contains("# note"):
		return false
	return true

func test_commentaires_retires() -> bool:
	var k: Minify = _k()
	var r: Dictionary = k.run({"action": "minify_run", "texte": "# note\na", "retire_commentaires": true})
	if String(r.get("texte", "")).contains("#"):
		return false
	return true

func test_gain_mesure() -> bool:
	var k: Minify = _k()
	var r: Dictionary = k.run({"action": "minify_run", "texte": "a   b"})
	if int(r.get("gain", 0)) != 2:
		return false
	return true

func test_texte_vide() -> bool:
	var k: Minify = _k()
	var r: Dictionary = k.run({"action": "minify_run", "texte": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_minifykit/persist.json"
	var k1: Minify = Minify.new(chemin_etat, Callable())
	k1.run({"action": "minify_run", "texte": "a  b"})
	var k2: Minify = Minify.new(chemin_etat, Callable())
	if k2.gains.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: Minify = Minify.new("user://t_minifykit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Minify = Minify.new("user://t_minifykit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "minify_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: Minify = Minify.new("user://t_minifykit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "minify_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "minify_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Minify = Minify.new("user://t_minifykit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "minify_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "minify_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
