extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_une_page(): echecs += 1
	if not test_plusieurs_pages(): echecs += 1
	if not test_page_demandee(): echecs += 1
	if not test_recherche_trouvee(): echecs += 1
	if not test_recherche_absente(): echecs += 1
	if not test_recherche_sans_texte(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[PAGERKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[PAGERKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_pagerkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Pager:
	return Pager.new("user://t_pagerkit/etat.json", Callable())

func test_une_page() -> bool:
	var k: Pager = _k()
	var r: Dictionary = k.run({"action": "pager_open", "texte": "a\nb"})
	if not String(r.get("resultat", "")).contains("page 1/1"):
		return false
	return true

func test_plusieurs_pages() -> bool:
	var k: Pager = _k()
	var gros: String = ""
	for i: int in range(45):
		gros += "l" + str(i) + "\n"
	var r: Dictionary = k.run({"action": "pager_open", "texte": gros})
	if not String(r.get("resultat", "")).contains("page 1/3"):
		return false
	return true

func test_page_demandee() -> bool:
	var k: Pager = _k()
	var gros: String = ""
	for i: int in range(45):
		gros += "l" + str(i) + "\n"
	var r: Dictionary = k.run({"action": "pager_open", "texte": gros, "page": 1})
	if not String(r.get("resultat", "")).contains("page 2/3"):
		return false
	return true

func test_recherche_trouvee() -> bool:
	var k: Pager = _k()
	k.run({"action": "pager_open", "texte": "alpha\nbeta"})
	var r: Dictionary = k.run({"action": "pager_search", "motif": "beta"})
	if not String(r.get("resultat", "")).contains("lignes : 2"):
		return false
	return true

func test_recherche_absente() -> bool:
	var k: Pager = _k()
	k.run({"action": "pager_open", "texte": "alpha"})
	var r: Dictionary = k.run({"action": "pager_search", "motif": "omega"})
	if not String(r.get("resultat", "")).contains("aucune occurrence"):
		return false
	return true

func test_recherche_sans_texte() -> bool:
	var k: Pager = Pager.new("user://t_pagerkit/sanstexte.json", Callable())
	var r: Dictionary = k.run({"action": "pager_search", "motif": "x"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_pagerkit/persist.json"
	var k1: Pager = Pager.new(chemin_etat, Callable())
	k1.run({"action": "pager_open", "texte": "a\nb"})
	var k2: Pager = Pager.new(chemin_etat, Callable())
	if k2.texte.size() != 2:
		return false
	return true

func test_self_test() -> bool:
	var k: Pager = Pager.new("user://t_pagerkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Pager = Pager.new("user://t_pagerkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "pager_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: Pager = Pager.new("user://t_pagerkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "pager_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "pager_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Pager = Pager.new("user://t_pagerkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "pager_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "pager_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
