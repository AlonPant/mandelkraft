extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_pas_de_conflit(): echecs += 1
	if not test_conflit_meme_fichier(): echecs += 1
	if not test_pas_de_conflit_meme_agent(): echecs += 1
	if not test_arbitrage_priorite(): echecs += 1
	if not test_arbitrage_ordre(): echecs += 1
	if not test_resolve_sans_verrou(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTCONFLICTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTCONFLICTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agentconflictkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentConflict:
	return AgentConflict.new("user://t_agentconflictkit/etat.json", Callable())

func test_pas_de_conflit() -> bool:
	var k: AgentConflict = _k()
	var r: Dictionary = k.run({"action": "agentconflict_check", "agent": "a", "fichier": "f1.gd"})
	if bool(r.get("conflit", true)):
		return false
	return true

func test_conflit_meme_fichier() -> bool:
	var k: AgentConflict = _k()
	k.run({"action": "agentconflict_check", "agent": "a", "fichier": "f.gd"})
	var r: Dictionary = k.run({"action": "agentconflict_check", "agent": "b", "fichier": "f.gd"})
	if not bool(r.get("conflit", false)):
		return false
	return true

func test_pas_de_conflit_meme_agent() -> bool:
	var k: AgentConflict = _k()
	k.run({"action": "agentconflict_check", "agent": "a", "fichier": "f.gd"})
	var r: Dictionary = k.run({"action": "agentconflict_check", "agent": "a", "fichier": "f.gd"})
	if bool(r.get("conflit", true)):
		return false
	return true

func test_arbitrage_priorite() -> bool:
	var k: AgentConflict = _k()
	k.run({"action": "agentconflict_check", "agent": "a", "fichier": "f.gd", "priorite": 1})
	k.run({"action": "agentconflict_check", "agent": "b", "fichier": "f.gd", "priorite": 3})
	var r: Dictionary = k.run({"action": "agentconflict_resolve", "fichier": "f.gd"})
	if not String(r.get("resultat", "")).contains("gagnant : b"):
		return false
	return true

func test_arbitrage_ordre() -> bool:
	var k: AgentConflict = _k()
	k.run({"action": "agentconflict_check", "agent": "a", "fichier": "f.gd", "priorite": 2})
	k.run({"action": "agentconflict_check", "agent": "b", "fichier": "f.gd", "priorite": 2})
	var r: Dictionary = k.run({"action": "agentconflict_resolve", "fichier": "f.gd"})
	if not String(r.get("resultat", "")).contains("gagnant : a"):
		return false
	return true

func test_resolve_sans_verrou() -> bool:
	var k: AgentConflict = _k()
	var r: Dictionary = k.run({"action": "agentconflict_resolve", "fichier": "rien.gd"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agentconflictkit/persist.json"
	var k1: AgentConflict = AgentConflict.new(chemin_etat, Callable())
	k1.run({"action": "agentconflict_check", "agent": "a", "fichier": "f.gd"})
	var k2: AgentConflict = AgentConflict.new(chemin_etat, Callable())
	if not k2.verrous.has("f.gd"):
		return false
	return true

func test_self_test() -> bool:
	var k: AgentConflict = AgentConflict.new("user://t_agentconflictkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentConflict = AgentConflict.new("user://t_agentconflictkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agentconflict_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: AgentConflict = AgentConflict.new("user://t_agentconflictkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agentconflict_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agentconflict_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentConflict = AgentConflict.new("user://t_agentconflictkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agentconflict_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agentconflict_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
