extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_affichage(): echecs += 1
	if not test_statuts_comptes(): echecs += 1
	if not test_statut_inconnu(): echecs += 1
	if not test_tableau_vide(): echecs += 1
	if not test_plafond(): echecs += 1
	if not test_progres(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTTASKBOARDKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTTASKBOARDKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agenttaskboardkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentTaskBoard:
	return AgentTaskBoard.new("user://t_agenttaskboardkit/etat.json", Callable())

func test_affichage() -> bool:
	var k: AgentTaskBoard = _k()
	var r: Dictionary = k.run({"action": "agenttaskboard_show", "taches": [{"titre": "t", "agent": "a", "statut": "a_faire", "progres": 0}]})
	if not String(r.get("resultat", "")).contains("[a_faire] t (a) : 0%"):
		return false
	return true

func test_statuts_comptes() -> bool:
	var k: AgentTaskBoard = _k()
	var r: Dictionary = k.run({"action": "agenttaskboard_show", "taches": [{"titre": "1", "statut": "fait"}, {"titre": "2", "statut": "fait"}, {"titre": "3", "statut": "en_cours"}]})
	var c: Dictionary = r.get("compteur", {})
	if int(c.get("fait", 0)) != 2 or int(c.get("en_cours", 0)) != 1:
		return false
	return true

func test_statut_inconnu() -> bool:
	var k: AgentTaskBoard = _k()
	var r: Dictionary = k.run({"action": "agenttaskboard_show", "taches": [{"titre": "x", "statut": "zzz"}]})
	if not String(r.get("resultat", "")).contains("inconnu : 1"):
		return false
	return true

func test_tableau_vide() -> bool:
	var k: AgentTaskBoard = _k()
	var r: Dictionary = k.run({"action": "agenttaskboard_show", "taches": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_plafond() -> bool:
	var k: AgentTaskBoard = _k()
	var taches: Array = []
	for i: int in range(50):
		taches.append({"titre": "t" + str(i), "statut": "a_faire"})
	var r: Dictionary = k.run({"action": "agenttaskboard_show", "taches": taches})
	if not String(r.get("resultat", "")).contains("taches affichees : " + str(PLAFOND_AFFICHAGE) + "/"):
		return false
	return true

func test_progres() -> bool:
	var k: AgentTaskBoard = _k()
	var r: Dictionary = k.run({"action": "agenttaskboard_show", "taches": [{"titre": "t", "statut": "en_cours", "progres": 75}]})
	if not String(r.get("resultat", "")).contains(": 75%"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agenttaskboardkit/persist.json"
	var k1: AgentTaskBoard = AgentTaskBoard.new(chemin_etat, Callable())
	k1.run({"action": "agenttaskboard_show", "taches": [{"titre": "t", "statut": "fait"}]})
	var k2: AgentTaskBoard = AgentTaskBoard.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: AgentTaskBoard = AgentTaskBoard.new("user://t_agenttaskboardkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentTaskBoard = AgentTaskBoard.new("user://t_agenttaskboardkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agenttaskboard_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: AgentTaskBoard = AgentTaskBoard.new("user://t_agenttaskboardkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agenttaskboard_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agenttaskboard_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentTaskBoard = AgentTaskBoard.new("user://t_agenttaskboardkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agenttaskboard_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agenttaskboard_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
