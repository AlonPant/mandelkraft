extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_ajoutes(): echecs += 1
	if not test_supprimes(): echecs += 1
	if not test_modifies(): echecs += 1
	if not test_inchange(): echecs += 1
	if not test_arbres_manquants(): echecs += 1
	if not test_rapport_tronque(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TREECOMPAREKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TREECOMPAREKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_treecomparekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> TreeCompare:
	return TreeCompare.new("user://t_treecomparekit/etat.json", Callable())

func test_ajoutes() -> bool:
	var k: TreeCompare = _k()
	var r: Dictionary = k.run({"action": "treecompare_run", "avant": {}, "apres": {"n.txt": "1"}})
	if not r.get("ajoutes", []).has("n.txt"):
		return false
	return true

func test_supprimes() -> bool:
	var k: TreeCompare = _k()
	var r: Dictionary = k.run({"action": "treecompare_run", "avant": {"v.txt": "1"}, "apres": {}})
	if not r.get("supprimes", []).has("v.txt"):
		return false
	return true

func test_modifies() -> bool:
	var k: TreeCompare = _k()
	var r: Dictionary = k.run({"action": "treecompare_run", "avant": {"m.txt": "1"}, "apres": {"m.txt": "2"}})
	if not r.get("modifies", []).has("m.txt"):
		return false
	return true

func test_inchange() -> bool:
	var k: TreeCompare = _k()
	var r: Dictionary = k.run({"action": "treecompare_run", "avant": {"i.txt": "1"}, "apres": {"i.txt": "1"}})
	if not (r.get("ajoutes", []).is_empty() and r.get("supprimes", []).is_empty() and r.get("modifies", []).is_empty()):
		return false
	return true

func test_arbres_manquants() -> bool:
	var k: TreeCompare = _k()
	var r: Dictionary = k.run({"action": "treecompare_run"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_rapport_tronque() -> bool:
	var k: TreeCompare = _k()
	var gros: Dictionary = {}
	for i: int in range(300):
		gros["f" + str(i) + ".txt"] = "e" + str(i)
	var r: Dictionary = k.run({"action": "treecompare_run", "avant": {}, "apres": gros})
	if not String(r.get("resultat", "")).contains("tronque"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_treecomparekit/persist.json"
	var k1: TreeCompare = TreeCompare.new(chemin_etat, Callable())
	k1.run({"action": "treecompare_run", "avant": {}, "apres": {"a": "1"}})
	var k2: TreeCompare = TreeCompare.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: TreeCompare = TreeCompare.new("user://t_treecomparekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: TreeCompare = TreeCompare.new("user://t_treecomparekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "treecompare_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: TreeCompare = TreeCompare.new("user://t_treecomparekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "treecompare_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "treecompare_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: TreeCompare = TreeCompare.new("user://t_treecomparekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "treecompare_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "treecompare_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
