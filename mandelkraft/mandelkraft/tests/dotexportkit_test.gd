extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_rendu_simple(): echecs += 1
	if not test_arete(): echecs += 1
	if not test_graphe_vide(): echecs += 1
	if not test_arete_invalide(): echecs += 1
	if not test_plafond_noeuds(): echecs += 1
	if not test_compteur_rendus(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[DOTEXPORTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[DOTEXPORTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_dotexportkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> DotExport:
	return DotExport.new("user://t_dotexportkit/etat.json", Callable())

func test_rendu_simple() -> bool:
	var k: DotExport = _k()
	var r: Dictionary = k.run({"action": "dotexport_render", "noeuds": ["a"], "aretes": []})
	var texte: String = String(r.get("resultat", ""))
	if not texte.contains("digraph G {") or not texte.contains("  a;") or not texte.contains("}"):
		return false
	return true

func test_arete() -> bool:
	var k: DotExport = _k()
	var r: Dictionary = k.run({"action": "dotexport_render", "noeuds": ["a", "b"], "aretes": ["a->b"]})
	if not String(r.get("resultat", "")).contains("a -> b;"):
		return false
	return true

func test_graphe_vide() -> bool:
	var k: DotExport = _k()
	var r: Dictionary = k.run({"action": "dotexport_render", "noeuds": [], "aretes": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_arete_invalide() -> bool:
	var k: DotExport = _k()
	var r: Dictionary = k.run({"action": "dotexport_render", "noeuds": ["a"], "aretes": ["ab"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_plafond_noeuds() -> bool:
	var k: DotExport = _k()
	var gros: Array = []
	for i: int in range(101):
		gros.append("n" + str(i))
	var r: Dictionary = k.run({"action": "dotexport_render", "noeuds": gros, "aretes": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_compteur_rendus() -> bool:
	var k: DotExport = _k()
	k.run({"action": "dotexport_render", "noeuds": ["a"], "aretes": []})
	k.run({"action": "dotexport_render", "noeuds": ["b"], "aretes": []})
	if not String(k.rapport()).contains("rendus : 2"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_dotexportkit/persist.json"
	var k1: DotExport = DotExport.new(chemin_etat, Callable())
	k1.run({"action": "dotexport_render", "noeuds": ["a"], "aretes": []})
	var k2: DotExport = DotExport.new(chemin_etat, Callable())
	if k2.rendus.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: DotExport = DotExport.new("user://t_dotexportkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: DotExport = DotExport.new("user://t_dotexportkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "dotexport_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: DotExport = DotExport.new("user://t_dotexportkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "dotexport_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "dotexport_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: DotExport = DotExport.new("user://t_dotexportkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "dotexport_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "dotexport_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
