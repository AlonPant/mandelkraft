extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_code(): echecs += 1
	if not test_scene(): echecs += 1
	if not test_asset(): echecs += 1
	if not test_doc_et_config(): echecs += 1
	if not test_autre(): echecs += 1
	if not test_scan_plafond(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[FILECLASSKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[FILECLASSKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_fileclasskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> FileClass:
	return FileClass.new("user://t_fileclasskit/etat.json", Callable())

func test_code() -> bool:
	var k: FileClass = _k()
	if k._classer("scripts/joueur.gd") != "code":
		return false
	return true

func test_scene() -> bool:
	var k: FileClass = _k()
	if k._classer("scenes/joueur.tscn") != "scene":
		return false
	return true

func test_asset() -> bool:
	var k: FileClass = _k()
	if k._classer("art/logo.png") != "asset":
		return false
	return true

func test_doc_et_config() -> bool:
	var k: FileClass = _k()
	if k._classer("lisezmoi.md") != "doc" or k._classer("prefs.json") != "config":
		return false
	return true

func test_autre() -> bool:
	var k: FileClass = _k()
	if k._classer("donnees.bin") != "autre":
		return false
	return true

func test_scan_plafond() -> bool:
	var k: FileClass = _k()
	var chemins: Array = []
	for i: int in range(600):
		chemins.append("f" + str(i) + ".gd")
	k.run({"action": "fileclass_scan", "chemins": chemins})
	if k.classes.size() != FileClass.PLAFOND_FICHIERS:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_fileclasskit/persist.json"
	var k1: FileClass = FileClass.new(chemin_etat, Callable())
	k1.run({"action": "fileclass_scan", "chemins": ["a.gd"]})
	var k2: FileClass = FileClass.new(chemin_etat, Callable())
	if not k2.classes.has("a.gd"):
		return false
	return true

func test_self_test() -> bool:
	var k: FileClass = FileClass.new("user://t_fileclasskit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: FileClass = FileClass.new("user://t_fileclasskit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "fileclass_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: FileClass = FileClass.new("user://t_fileclasskit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "fileclass_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "fileclass_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: FileClass = FileClass.new("user://t_fileclasskit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "fileclass_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "fileclass_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
