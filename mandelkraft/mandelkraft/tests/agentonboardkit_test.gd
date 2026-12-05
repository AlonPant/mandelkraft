extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_brief_complet(): echecs += 1
	if not test_brief_minimal(): echecs += 1
	if not test_taille(): echecs += 1
	if not test_etat_manquant(): echecs += 1
	if not test_tache_manquante(): echecs += 1
	if not test_plafond(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTONBOARDKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTONBOARDKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agentonboardkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentOnboard:
	return AgentOnboard.new("user://t_agentonboardkit/etat.json", Callable())

func test_brief_complet() -> bool:
	var k: AgentOnboard = _k()
	var r: Dictionary = k.run({"action": "agentonboard_brief", "etat": "ok", "conventions": ["c1"], "tache": "t"})
	var texte: String = String(r.get("resultat", ""))
	if not texte.contains("etat : ok") or not texte.contains("conventions : c1") or not texte.contains("tache : t"):
		return false
	return true

func test_brief_minimal() -> bool:
	var k: AgentOnboard = _k()
	var r: Dictionary = k.run({"action": "agentonboard_brief", "etat": "ok", "tache": "t"})
	if not String(r.get("resultat", "")).contains("[BRIEF]"):
		return false
	return true

func test_taille() -> bool:
	var k: AgentOnboard = _k()
	var r: Dictionary = k.run({"action": "agentonboard_brief", "etat": "ok", "tache": "t"})
	if int(r.get("taille", 0)) <= 0:
		return false
	return true

func test_etat_manquant() -> bool:
	var k: AgentOnboard = _k()
	var r: Dictionary = k.run({"action": "agentonboard_brief", "etat": "", "tache": "t"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_tache_manquante() -> bool:
	var k: AgentOnboard = _k()
	var r: Dictionary = k.run({"action": "agentonboard_brief", "etat": "ok", "tache": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_plafond() -> bool:
	var k: AgentOnboard = _k()
	var gros: String = ""
	for i: int in range(300):
		gros += "x"
	var r: Dictionary = k.run({"action": "agentonboard_brief", "etat": gros, "tache": gros})
	if String(r.get("alerte", "x")) == "":
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agentonboardkit/persist.json"
	var k1: AgentOnboard = AgentOnboard.new(chemin_etat, Callable())
	k1.run({"action": "agentonboard_brief", "etat": "ok", "tache": "t"})
	var k2: AgentOnboard = AgentOnboard.new(chemin_etat, Callable())
	if k2.dernier_brief == "":
		return false
	return true

func test_self_test() -> bool:
	var k: AgentOnboard = AgentOnboard.new("user://t_agentonboardkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentOnboard = AgentOnboard.new("user://t_agentonboardkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agentonboard_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: AgentOnboard = AgentOnboard.new("user://t_agentonboardkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agentonboard_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agentonboard_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentOnboard = AgentOnboard.new("user://t_agentonboardkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agentonboard_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agentonboard_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
