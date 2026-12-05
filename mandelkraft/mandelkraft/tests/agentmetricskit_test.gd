extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_rapport_simple(): echecs += 1
	if not test_meilleur(): echecs += 1
	if not test_score_negatif(): echecs += 1
	if not test_rapport_vide(): echecs += 1
	if not test_comparaison(): echecs += 1
	if not test_plafond(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTMETRICSKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTMETRICSKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agentmetricskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentMetrics:
	return AgentMetrics.new("user://t_agentmetricskit/etat.json", Callable())

func test_rapport_simple() -> bool:
	var k: AgentMetrics = _k()
	var r: Dictionary = k.run({"action": "agentmetrics_report", "metriques": {"a": {"tours": 1, "outils": 1, "erreurs": 0, "succes": 1, "duree_ms": 10}}})
	if not String(r.get("resultat", "")).contains("a : 1 tours"):
		return false
	return true

func test_meilleur() -> bool:
	var k: AgentMetrics = _k()
	var r: Dictionary = k.run({"action": "agentmetrics_report", "metriques": {"a": {"succes": 5, "erreurs": 0}, "b": {"succes": 1, "erreurs": 0}}})
	if String(r.get("meilleur", "")) != "a":
		return false
	return true

func test_score_negatif() -> bool:
	var k: AgentMetrics = _k()
	var r: Dictionary = k.run({"action": "agentmetrics_report", "metriques": {"a": {"succes": 1, "erreurs": 5}, "b": {"succes": 0, "erreurs": 1}}})
	if String(r.get("meilleur", "")) != "b":
		return false
	return true

func test_rapport_vide() -> bool:
	var k: AgentMetrics = _k()
	var r: Dictionary = k.run({"action": "agentmetrics_report", "metriques": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_comparaison() -> bool:
	var k: AgentMetrics = _k()
	var r: Dictionary = k.run({"action": "agentmetrics_report", "metriques": {"a": {"succes": 1, "erreurs": 0}, "b": {"succes": 1, "erreurs": 0}}})
	if not String(r.get("resultat", "")).contains("agents : 2/"):
		return false
	return true

func test_plafond() -> bool:
	var k: AgentMetrics = _k()
	var m: Dictionary = {}
	for i: int in range(50):
		m["a" + str(i)] = {"succes": 1, "erreurs": 0}
	var r: Dictionary = k.run({"action": "agentmetrics_report", "metriques": m})
	if not String(r.get("resultat", "")).contains("agents : " + str(PLAFOND_AGENTS) + "/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agentmetricskit/persist.json"
	var k1: AgentMetrics = AgentMetrics.new(chemin_etat, Callable())
	k1.run({"action": "agentmetrics_report", "metriques": {"a": {"succes": 1, "erreurs": 0}}})
	var k2: AgentMetrics = AgentMetrics.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: AgentMetrics = AgentMetrics.new("user://t_agentmetricskit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentMetrics = AgentMetrics.new("user://t_agentmetricskit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agentmetrics_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: AgentMetrics = AgentMetrics.new("user://t_agentmetricskit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agentmetrics_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agentmetrics_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentMetrics = AgentMetrics.new("user://t_agentmetricskit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agentmetrics_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agentmetrics_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
