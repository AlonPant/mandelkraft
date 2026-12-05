extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_define_simple(): echecs += 1
	if not test_heures_invalides(): echecs += 1
	if not test_shift_actif(): echecs += 1
	if not test_shift_inactif(): echecs += 1
	if not test_shift_chevauchant_minuit(): echecs += 1
	if not test_rotation(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTSHIFTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTSHIFTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agentshiftkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentShift:
	return AgentShift.new("user://t_agentshiftkit/etat.json", Callable())

func test_define_simple() -> bool:
	var k: AgentShift = _k()
	var r: Dictionary = k.run({"action": "agentshift_define", "nom": "jour", "debut": 8, "fin": 18, "plafond": 1})
	if not bool(r.get("ok", false)):
		return false
	return true

func test_heures_invalides() -> bool:
	var k: AgentShift = _k()
	var r: Dictionary = k.run({"action": "agentshift_define", "nom": "x", "debut": 24, "fin": 2})
	if bool(r.get("ok", true)):
		return false
	return true

func test_shift_actif() -> bool:
	var k: AgentShift = _k()
	k.run({"action": "agentshift_define", "nom": "jour", "debut": 8, "fin": 18, "plafond": 1})
	var r: Dictionary = k.run({"action": "agentshift_status", "heure": 12})
	if int(r.get("actifs", []).size()) != 1:
		return false
	return true

func test_shift_inactif() -> bool:
	var k: AgentShift = _k()
	k.run({"action": "agentshift_define", "nom": "jour", "debut": 8, "fin": 18, "plafond": 1})
	var r: Dictionary = k.run({"action": "agentshift_status", "heure": 3})
	if int(r.get("actifs", []).size()) != 0:
		return false
	return true

func test_shift_chevauchant_minuit() -> bool:
	var k: AgentShift = _k()
	k.run({"action": "agentshift_define", "nom": "nuit", "debut": 22, "fin": 6, "plafond": 1})
	var r: Dictionary = k.run({"action": "agentshift_status", "heure": 2})
	if int(r.get("actifs", []).size()) != 1:
		return false
	return true

func test_rotation() -> bool:
	var k: AgentShift = _k()
	k.run({"action": "agentshift_define", "nom": "a", "debut": 0, "fin": 23, "plafond": 1})
	k.run({"action": "agentshift_define", "nom": "b", "debut": 0, "fin": 23, "plafond": 1})
	k.run({"action": "agentshift_status", "heure": 10})
	var r: Dictionary = k.run({"action": "agentshift_status", "heure": 10})
	if not String(r.get("resultat", "")).contains("agent de fond :"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agentshiftkit/persist.json"
	var k1: AgentShift = AgentShift.new(chemin_etat, Callable())
	k1.run({"action": "agentshift_define", "nom": "jour", "debut": 8, "fin": 18, "plafond": 1})
	var k2: AgentShift = AgentShift.new(chemin_etat, Callable())
	if not k2.shifts.has("jour"):
		return false
	return true

func test_self_test() -> bool:
	var k: AgentShift = AgentShift.new("user://t_agentshiftkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentShift = AgentShift.new("user://t_agentshiftkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agentshift_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: AgentShift = AgentShift.new("user://t_agentshiftkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agentshift_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agentshift_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentShift = AgentShift.new("user://t_agentshiftkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agentshift_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agentshift_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
