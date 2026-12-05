extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_conforme(): echecs += 1
	if not test_probleme_detecte(): echecs += 1
	if not test_action_proposee(): echecs += 1
	if not test_gravite_inconnue(): echecs += 1
	if not test_livrable_manquant(): echecs += 1
	if not test_sans_criteres(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[SELFCRITIQUEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[SELFCRITIQUEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_selfcritiquekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> SelfCritique:
	return SelfCritique.new("user://t_selfcritiquekit/etat.json", Callable())

func test_conforme() -> bool:
	var k: SelfCritique = _k()
	k.run({"action": "selfcritique_define", "critere": "tests", "motcle": "tests:"})
	var r: Dictionary = k.run({"action": "selfcritique_run", "livrable": "patch tests: ok"})
	if not String(r.get("resultat", "")).contains("conforme"):
		return false
	return true

func test_probleme_detecte() -> bool:
	var k: SelfCritique = _k()
	k.run({"action": "selfcritique_define", "critere": "tests", "motcle": "tests:", "gravite": "majeur"})
	var r: Dictionary = k.run({"action": "selfcritique_run", "livrable": "patch sans tests"})
	if not String(r.get("resultat", "")).contains("tests (majeur)"):
		return false
	return true

func test_action_proposee() -> bool:
	var k: SelfCritique = _k()
	k.run({"action": "selfcritique_define", "critere": "docs", "motcle": "docs:"})
	var r: Dictionary = k.run({"action": "selfcritique_run", "livrable": "code seul"})
	if not String(r.get("resultat", "")).contains("action proposee : completer docs"):
		return false
	return true

func test_gravite_inconnue() -> bool:
	var k: SelfCritique = _k()
	var r: Dictionary = k.run({"action": "selfcritique_define", "critere": "c", "motcle": "m", "gravite": "grave"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_livrable_manquant() -> bool:
	var k: SelfCritique = _k()
	var r: Dictionary = k.run({"action": "selfcritique_run", "livrable": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_sans_criteres() -> bool:
	var k: SelfCritique = _k()
	var r: Dictionary = k.run({"action": "selfcritique_run", "livrable": "x"})
	if not String(r.get("resultat", "")).contains("aucun critere"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_selfcritiquekit/persist.json"
	var k1: SelfCritique = SelfCritique.new(chemin_etat, Callable())
	k1.run({"action": "selfcritique_define", "critere": "c", "motcle": "m"})
	var k2: SelfCritique = SelfCritique.new(chemin_etat, Callable())
	if not k2.criteres.has("c"):
		return false
	return true

func test_self_test() -> bool:
	var k: SelfCritique = SelfCritique.new("user://t_selfcritiquekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: SelfCritique = SelfCritique.new("user://t_selfcritiquekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "selfcritique_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: SelfCritique = SelfCritique.new("user://t_selfcritiquekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "selfcritique_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "selfcritique_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: SelfCritique = SelfCritique.new("user://t_selfcritiquekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "selfcritique_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "selfcritique_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
