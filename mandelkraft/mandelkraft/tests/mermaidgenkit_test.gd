extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_entete(): echecs += 1
	if not test_arete(): echecs += 1
	if not test_vide(): echecs += 1
	if not test_arete_invalide(): echecs += 1
	if not test_plafond(): echecs += 1
	if not test_compteur(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[MERMAIDGENKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[MERMAIDGENKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_mermaidgenkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> MermaidGen:
	return MermaidGen.new("user://t_mermaidgenkit/etat.json", Callable())

func test_entete() -> bool:
	var k: MermaidGen = _k()
	var r: Dictionary = k.run({"action": "mermaidgen_render", "noeuds": ["A"], "aretes": []})
	if not String(r.get("resultat", "")).begins_with("graph TD"):
		return false
	return true

func test_arete() -> bool:
	var k: MermaidGen = _k()
	var r: Dictionary = k.run({"action": "mermaidgen_render", "noeuds": ["A", "B"], "aretes": ["A->B"]})
	if not String(r.get("resultat", "")).contains("A --> B"):
		return false
	return true

func test_vide() -> bool:
	var k: MermaidGen = _k()
	var r: Dictionary = k.run({"action": "mermaidgen_render", "noeuds": [], "aretes": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_arete_invalide() -> bool:
	var k: MermaidGen = _k()
	var r: Dictionary = k.run({"action": "mermaidgen_render", "noeuds": ["A"], "aretes": ["AB"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_plafond() -> bool:
	var k: MermaidGen = _k()
	var gros: Array = []
	for i: int in range(101):
		gros.append("n" + str(i))
	var r: Dictionary = k.run({"action": "mermaidgen_render", "noeuds": gros, "aretes": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_compteur() -> bool:
	var k: MermaidGen = _k()
	k.run({"action": "mermaidgen_render", "noeuds": ["A"], "aretes": []})
	k.run({"action": "mermaidgen_render", "noeuds": ["B"], "aretes": []})
	if not String(k.rapport()).contains("rendus : 2"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_mermaidgenkit/persist.json"
	var k1: MermaidGen = MermaidGen.new(chemin_etat, Callable())
	k1.run({"action": "mermaidgen_render", "noeuds": ["A"], "aretes": []})
	var k2: MermaidGen = MermaidGen.new(chemin_etat, Callable())
	if k2.rendus.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: MermaidGen = MermaidGen.new("user://t_mermaidgenkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: MermaidGen = MermaidGen.new("user://t_mermaidgenkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "mermaidgen_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: MermaidGen = MermaidGen.new("user://t_mermaidgenkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "mermaidgen_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "mermaidgen_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: MermaidGen = MermaidGen.new("user://t_mermaidgenkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "mermaidgen_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "mermaidgen_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
