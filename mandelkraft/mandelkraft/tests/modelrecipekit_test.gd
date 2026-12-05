extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_save_et_pick(): echecs += 1
	if not test_pick_inconnu(): echecs += 1
	if not test_versionnement(): echecs += 1
	if not test_save_incomplet(): echecs += 1
	if not test_outils_comptes(): echecs += 1
	if not test_report(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[MODELRECIPEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[MODELRECIPEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_modelrecipekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ModelRecipe:
	return ModelRecipe.new("user://t_modelrecipekit/etat.json", Callable())

func test_save_et_pick() -> bool:
	var k: ModelRecipe = _k()
	k.run({"action": "modelrecipe_save", "tache": "patch", "modele": "m1", "sampling": "temp=0.1"})
	var r: Dictionary = k.run({"action": "modelrecipe_pick", "tache": "patch"})
	if String(r.get("resultat", "")).find("m1") == -1:
		return false
	return true

func test_pick_inconnu() -> bool:
	var k: ModelRecipe = _k()
	var r: Dictionary = k.run({"action": "modelrecipe_pick", "tache": "zz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_versionnement() -> bool:
	var k: ModelRecipe = _k()
	k.run({"action": "modelrecipe_save", "tache": "t", "modele": "m1", "sampling": "s"})
	var r: Dictionary = k.run({"action": "modelrecipe_save", "tache": "t", "modele": "m2", "sampling": "s"})
	if int(r.get("version", 0)) != 2:
		return false
	return true

func test_save_incomplet() -> bool:
	var k: ModelRecipe = _k()
	var r: Dictionary = k.run({"action": "modelrecipe_save", "tache": "t", "modele": "m", "sampling": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_outils_comptes() -> bool:
	var k: ModelRecipe = _k()
	k.run({"action": "modelrecipe_save", "tache": "t", "modele": "m", "sampling": "s", "outils": ["a", "b", "c"]})
	var r: Dictionary = k.run({"action": "modelrecipe_pick", "tache": "t"})
	if not String(r.get("resultat", "")).contains("3 outil(s)"):
		return false
	return true

func test_report() -> bool:
	var k: ModelRecipe = _k()
	k.run({"action": "modelrecipe_save", "tache": "a", "modele": "m1", "sampling": "s"})
	k.run({"action": "modelrecipe_save", "tache": "b", "modele": "m2", "sampling": "s"})
	var r: Dictionary = k.run({"action": "modelrecipe_report"})
	if not String(r.get("resultat", "")).contains("a : m1 v1"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_modelrecipekit/persist.json"
	var k1: ModelRecipe = ModelRecipe.new(chemin_etat, Callable())
	k1.run({"action": "modelrecipe_save", "tache": "p", "modele": "m", "sampling": "s"})
	var k2: ModelRecipe = ModelRecipe.new(chemin_etat, Callable())
	if not k2.recettes.has("p"):
		return false
	return true

func test_self_test() -> bool:
	var k: ModelRecipe = ModelRecipe.new("user://t_modelrecipekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ModelRecipe = ModelRecipe.new("user://t_modelrecipekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "modelrecipe_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ModelRecipe = ModelRecipe.new("user://t_modelrecipekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "modelrecipe_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "modelrecipe_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ModelRecipe = ModelRecipe.new("user://t_modelrecipekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "modelrecipe_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "modelrecipe_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
