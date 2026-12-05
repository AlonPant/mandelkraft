extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_signal_coherent(): echecs += 1
	if not test_jamais_emis(): echecs += 1
	if not test_sans_declaration(): echecs += 1
	if not test_convention_majuscule(): echecs += 1
	if not test_convention_ok(): echecs += 1
	if not test_scan_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[SIGNALDECLKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[SIGNALDECLKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_signaldeclkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> SignalDecl:
	return SignalDecl.new("user://t_signaldeclkit/etat.json", Callable())

func test_signal_coherent() -> bool:
	var k: SignalDecl = _k()
	var r: Dictionary = k.run({"action": "signaldecl_scan", "declares": {"a": ["ok"]}, "emissions": {"a": ["ok"]}})
	if int(r.get("jamais_emis", []).size()) != 0 or int(r.get("sans_declaration", []).size()) != 0:
		return false
	return true

func test_jamais_emis() -> bool:
	var k: SignalDecl = _k()
	var r: Dictionary = k.run({"action": "signaldecl_scan", "declares": {"a": ["x"]}, "emissions": {"a": []}})
	if int(r.get("jamais_emis", []).size()) != 1:
		return false
	return true

func test_sans_declaration() -> bool:
	var k: SignalDecl = _k()
	var r: Dictionary = k.run({"action": "signaldecl_scan", "declares": {"a": []}, "emissions": {"a": ["x"]}})
	if int(r.get("sans_declaration", []).size()) != 1:
		return false
	return true

func test_convention_majuscule() -> bool:
	var k: SignalDecl = _k()
	var r: Dictionary = k.run({"action": "signaldecl_scan", "declares": {"a": ["MonSignal"]}, "emissions": {"a": ["MonSignal"]}})
	if int(r.get("conventions", []).size()) != 1:
		return false
	return true

func test_convention_ok() -> bool:
	var k: SignalDecl = _k()
	var r: Dictionary = k.run({"action": "signaldecl_scan", "declares": {"a": ["mon_signal"]}, "emissions": {"a": ["mon_signal"]}})
	if int(r.get("conventions", []).size()) != 0:
		return false
	return true

func test_scan_vide() -> bool:
	var k: SignalDecl = _k()
	var r: Dictionary = k.run({"action": "signaldecl_scan", "declares": {}, "emissions": {}})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_signaldeclkit/persist.json"
	var k1: SignalDecl = SignalDecl.new(chemin_etat, Callable())
	k1.run({"action": "signaldecl_scan", "declares": {"a": ["x"]}, "emissions": {"a": ["x"]}})
	var k2: SignalDecl = SignalDecl.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: SignalDecl = SignalDecl.new("user://t_signaldeclkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: SignalDecl = SignalDecl.new("user://t_signaldeclkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "signaldecl_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: SignalDecl = SignalDecl.new("user://t_signaldeclkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "signaldecl_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "signaldecl_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: SignalDecl = SignalDecl.new("user://t_signaldeclkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "signaldecl_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "signaldecl_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
