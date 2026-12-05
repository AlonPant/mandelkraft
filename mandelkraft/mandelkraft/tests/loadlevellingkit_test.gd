extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_plan(): echecs += 1
	if not test_execute_dans_debit(): echecs += 1
	if not test_depassement_debit(): echecs += 1
	if not test_fenetre_inconnue(): echecs += 1
	if not test_cout_invalide(): echecs += 1
	if not test_reset_fenetre(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[LOADLEVELLINGKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[LOADLEVELLINGKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_loadlevellingkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> LoadLevelling:
	return LoadLevelling.new("user://t_loadlevellingkit/etat.json", Callable())

func test_plan() -> bool:
	var k: LoadLevelling = _k()
	var r: Dictionary = k.run({"action": "loadlevelling_plan", "nom": "nuit", "debit": 500})
	if not bool(r.get("ok", false)):
		return false
	if k.fenetres.size() != 1:
		return false
	return true

func test_execute_dans_debit() -> bool:
	var k: LoadLevelling = _k()
	k.run({"action": "loadlevelling_plan", "nom": "nuit", "debit": 500})
	var r: Dictionary = k.run({"action": "loadlevelling_execute", "nom": "nuit", "cout": 300})
	if not bool(r.get("ok", false)):
		return false
	if int((k.fenetres["nuit"] as Dictionary).get("consomme", -1)) != 300:
		return false
	return true

func test_depassement_debit() -> bool:
	var k: LoadLevelling = _k()
	k.run({"action": "loadlevelling_plan", "nom": "nuit", "debit": 100})
	var r: Dictionary = k.run({"action": "loadlevelling_execute", "nom": "nuit", "cout": 200})
	if bool(r.get("ok", true)):
		return false
	return true

func test_fenetre_inconnue() -> bool:
	var k: LoadLevelling = _k()
	var r: Dictionary = k.run({"action": "loadlevelling_execute", "nom": "zz", "cout": 10})
	if bool(r.get("ok", true)):
		return false
	return true

func test_cout_invalide() -> bool:
	var k: LoadLevelling = _k()
	k.run({"action": "loadlevelling_plan", "nom": "nuit", "debit": 100})
	var r: Dictionary = k.run({"action": "loadlevelling_execute", "nom": "nuit", "cout": 0})
	if bool(r.get("ok", true)):
		return false
	return true

func test_reset_fenetre() -> bool:
	var k: LoadLevelling = _k()
	k.run({"action": "loadlevelling_plan", "nom": "nuit", "debit": 100})
	k.run({"action": "loadlevelling_execute", "nom": "nuit", "cout": 50})
	var r: Dictionary = k.run({"action": "loadlevelling_reset_fenetre", "nom": "nuit"})
	if not bool(r.get("ok", false)):
		return false
	if int((k.fenetres["nuit"] as Dictionary).get("consomme", -1)) != 0:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_loadlevellingkit/persist.json"
	var k1: LoadLevelling = LoadLevelling.new(chemin_etat, Callable())
	k1.run({"action": "loadlevelling_plan", "nom": "p", "debit": 42})
	var k2: LoadLevelling = LoadLevelling.new(chemin_etat, Callable())
	if not k2.fenetres.has("p"):
		return false
	return true

func test_self_test() -> bool:
	var k: LoadLevelling = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: LoadLevelling = LoadLevelling.new("user://t_loadlevellingkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "loadlevelling_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: LoadLevelling = LoadLevelling.new("user://t_loadlevellingkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "loadlevelling_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "loadlevelling_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: LoadLevelling = LoadLevelling.new("user://t_loadlevellingkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "loadlevelling_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "loadlevelling_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
