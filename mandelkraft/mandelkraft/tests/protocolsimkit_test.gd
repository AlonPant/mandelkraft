extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_session_conforme(): echecs += 1
	if not test_sans_connexion(): echecs += 1
	if not test_sans_arret(): echecs += 1
	if not test_type_inconnu(): echecs += 1
	if not test_scenario_reutilise(): echecs += 1
	if not test_scenario_inconnu(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[PROTOCOLSIMKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[PROTOCOLSIMKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_protocolsimkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ProtocolSim:
	return ProtocolSim.new("user://t_protocolsimkit/etat.json", Callable())

func test_session_conforme() -> bool:
	var k: ProtocolSim = _k()
	var r: Dictionary = k.run({"action": "protocolsim_run", "scenario": "s", "etapes": [{"type": "connexion", "nom": "c"}, {"type": "tool", "nom": "aide"}, {"type": "verdict", "nom": "v"}, {"type": "arret", "nom": "a"}]})
	if not bool(r.get("conforme", false)):
		return false
	return true

func test_sans_connexion() -> bool:
	var k: ProtocolSim = _k()
	var r: Dictionary = k.run({"action": "protocolsim_run", "scenario": "s", "etapes": [{"type": "tool", "nom": "aide"}, {"type": "arret", "nom": "a"}]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_sans_arret() -> bool:
	var k: ProtocolSim = _k()
	var r: Dictionary = k.run({"action": "protocolsim_run", "scenario": "s", "etapes": [{"type": "connexion", "nom": "c"}, {"type": "tool", "nom": "aide"}]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_type_inconnu() -> bool:
	var k: ProtocolSim = _k()
	var r: Dictionary = k.run({"action": "protocolsim_run", "scenario": "s", "etapes": [{"type": "connexion", "nom": "c"}, {"type": "musique", "nom": "x"}, {"type": "arret", "nom": "a"}]})
	if not bool(r.get("ok", false)) or bool(r.get("conforme", true)):
		return false
	return true

func test_scenario_reutilise() -> bool:
	var k: ProtocolSim = _k()
	k.run({"action": "protocolsim_run", "scenario": "s", "etapes": [{"type": "connexion", "nom": "c"}, {"type": "arret", "nom": "a"}]})
	var r: Dictionary = k.run({"action": "protocolsim_run", "scenario": "s"})
	if not bool(r.get("ok", false)) or not bool(r.get("conforme", false)):
		return false
	return true

func test_scenario_inconnu() -> bool:
	var k: ProtocolSim = _k()
	var r: Dictionary = k.run({"action": "protocolsim_run", "scenario": "fantome"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_protocolsimkit/persist.json"
	var k1: ProtocolSim = ProtocolSim.new(chemin_etat, Callable())
	k1.run({"action": "protocolsim_run", "scenario": "p", "etapes": [{"type": "connexion", "nom": "c"}, {"type": "arret", "nom": "a"}]})
	var k2: ProtocolSim = ProtocolSim.new(chemin_etat, Callable())
	if not k2.scenarios.has("p"):
		return false
	return true

func test_self_test() -> bool:
	var k: ProtocolSim = ProtocolSim.new("user://t_protocolsimkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ProtocolSim = ProtocolSim.new("user://t_protocolsimkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "protocolsim_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ProtocolSim = ProtocolSim.new("user://t_protocolsimkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "protocolsim_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "protocolsim_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ProtocolSim = ProtocolSim.new("user://t_protocolsimkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "protocolsim_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "protocolsim_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
