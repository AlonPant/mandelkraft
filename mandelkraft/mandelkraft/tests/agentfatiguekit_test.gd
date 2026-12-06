extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_tour_compte(): echecs += 1
	if not test_erreur_comptee(): echecs += 1
	if not test_pause_au_seuil(): echecs += 1
	if not test_pas_de_pause_avant(): echecs += 1
	if not test_bloque_en_pause(): echecs += 1
	if not test_reprise(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTFATIGUEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTFATIGUEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agentfatiguekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentFatigue:
	return AgentFatigue.new("user://t_agentfatiguekit/etat.json", Callable())

func test_tour_compte() -> bool:
	var k: AgentFatigue = _k()
	var r: Dictionary = k.run({"action": "agentfatigue_track", "erreur": false})
	if int(r.get("tours", 0)) != 1:
		return false
	return true

func test_erreur_comptee() -> bool:
	var k: AgentFatigue = _k()
	k.run({"action": "agentfatigue_track", "erreur": true})
	k.run({"action": "agentfatigue_track", "erreur": true})
	if int(k.erreurs) != 2:
		return false
	return true

func test_pause_au_seuil() -> bool:
	var k: AgentFatigue = _k()
	var pause: bool = false
	for i: int in range(AgentFatigue.SEUIL_PAUSE):
		var r: Dictionary = k.run({"action": "agentfatigue_track", "erreur": false})
		pause = bool(r.get("pause", false))
	if not pause or not k.en_pause:
		return false
	return true

func test_pas_de_pause_avant() -> bool:
	var k: AgentFatigue = _k()
	var r: Dictionary = k.run({"action": "agentfatigue_track", "erreur": false})
	if bool(r.get("pause", true)):
		return false
	return true

func test_bloque_en_pause() -> bool:
	var k: AgentFatigue = _k()
	for i: int in range(AgentFatigue.SEUIL_PAUSE):
		k.run({"action": "agentfatigue_track", "erreur": false})
	var r: Dictionary = k.run({"action": "agentfatigue_track", "erreur": false})
	if bool(r.get("ok", true)):
		return false
	return true

func test_reprise() -> bool:
	var k: AgentFatigue = _k()
	for i: int in range(AgentFatigue.SEUIL_PAUSE):
		k.run({"action": "agentfatigue_track", "erreur": false})
	var r: Dictionary = k.run({"action": "agentfatigue_track", "reprise": true})
	if not bool(r.get("ok", false)) or k.en_pause or int(k.tours) != 0:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agentfatiguekit/persist.json"
	var k1: AgentFatigue = AgentFatigue.new(chemin_etat, Callable())
	k1.run({"action": "agentfatigue_track", "erreur": true})
	var k2: AgentFatigue = AgentFatigue.new(chemin_etat, Callable())
	if int(k2.tours) != 1 or int(k2.erreurs) != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: AgentFatigue = AgentFatigue.new("user://t_agentfatiguekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentFatigue = AgentFatigue.new("user://t_agentfatiguekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agentfatigue_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: AgentFatigue = AgentFatigue.new("user://t_agentfatiguekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agentfatigue_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agentfatigue_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentFatigue = AgentFatigue.new("user://t_agentfatiguekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agentfatigue_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agentfatigue_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
