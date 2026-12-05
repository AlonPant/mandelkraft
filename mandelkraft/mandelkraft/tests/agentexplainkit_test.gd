extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_explication_complete(): echecs += 1
	if not test_decision_seule(): echecs += 1
	if not test_decision_manquante(): echecs += 1
	if not test_troncature(): echecs += 1
	if not test_pas_de_troncature(): echecs += 1
	if not test_journal(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTEXPLAINKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTEXPLAINKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agentexplainkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentExplain:
	return AgentExplain.new("user://t_agentexplainkit/etat.json", Callable())

func test_explication_complete() -> bool:
	var k: AgentExplain = _k()
	var r: Dictionary = k.run({"action": "agentexplain_why", "decision": "d", "outil": "o", "fichier": "f"})
	var texte: String = String(r.get("resultat", ""))
	if not texte.contains("POURQUOI : d") or not texte.contains("outil : o") or not texte.contains("fichier : f"):
		return false
	return true

func test_decision_seule() -> bool:
	var k: AgentExplain = _k()
	var r: Dictionary = k.run({"action": "agentexplain_why", "decision": "d"})
	var texte: String = String(r.get("resultat", ""))
	if texte.contains("outil :") or texte.contains("fichier :"):
		return false
	return true

func test_decision_manquante() -> bool:
	var k: AgentExplain = _k()
	var r: Dictionary = k.run({"action": "agentexplain_why", "decision": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_troncature() -> bool:
	var k: AgentExplain = _k()
	var gros: String = ""
	for i: int in range(200):
		gros += "x"
	var r: Dictionary = k.run({"action": "agentexplain_why", "decision": gros})
	if not bool(r.get("tronque", false)):
		return false
	return true

func test_pas_de_troncature() -> bool:
	var k: AgentExplain = _k()
	var r: Dictionary = k.run({"action": "agentexplain_why", "decision": "court"})
	if bool(r.get("tronque", true)):
		return false
	return true

func test_journal() -> bool:
	var k: AgentExplain = _k()
	k.run({"action": "agentexplain_why", "decision": "d1"})
	k.run({"action": "agentexplain_why", "decision": "d2"})
	if not String(rapport()).contains("journal : 2/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agentexplainkit/persist.json"
	var k1: AgentExplain = AgentExplain.new(chemin_etat, Callable())
	k1.run({"action": "agentexplain_why", "decision": "d"})
	var k2: AgentExplain = AgentExplain.new(chemin_etat, Callable())
	if k2.journal.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: AgentExplain = AgentExplain.new("user://t_agentexplainkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentExplain = AgentExplain.new("user://t_agentexplainkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agentexplain_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: AgentExplain = AgentExplain.new("user://t_agentexplainkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agentexplain_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agentexplain_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentExplain = AgentExplain.new("user://t_agentexplainkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agentexplain_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agentexplain_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
