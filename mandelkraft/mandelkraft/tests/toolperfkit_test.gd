extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_moyenne(): echecs += 1
	if not test_top_lents(): echecs += 1
	if not test_duree_negative(): echecs += 1
	if not test_tool_manquant(): echecs += 1
	if not test_report_vide(): echecs += 1
	if not test_appels_comptes(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[TOOLPERFKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[TOOLPERFKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_toolperfkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> ToolPerf:
	return ToolPerf.new("user://t_toolperfkit/etat.json", Callable())

func test_moyenne() -> bool:
	var k: ToolPerf = _k()
	k.run({"action": "toolperf_record", "tool": "a", "duree": 100})
	k.run({"action": "toolperf_record", "tool": "a", "duree": 200})
	var r: Dictionary = k.run({"action": "toolperf_report"})
	if not String(r.get("resultat", "")).contains("a : 150 ms"):
		return false
	return true

func test_top_lents() -> bool:
	var k: ToolPerf = _k()
	k.run({"action": "toolperf_record", "tool": "rapide", "duree": 10})
	k.run({"action": "toolperf_record", "tool": "lent", "duree": 900})
	var r: Dictionary = k.run({"action": "toolperf_report"})
	var lignes: PackedStringArray = String(r.get("resultat", "")).split("\n")
	if not lignes[0].begins_with("lent :"):
		return false
	return true

func test_duree_negative() -> bool:
	var k: ToolPerf = _k()
	var r: Dictionary = k.run({"action": "toolperf_record", "tool": "a", "duree": -5})
	if bool(r.get("ok", true)):
		return false
	return true

func test_tool_manquant() -> bool:
	var k: ToolPerf = _k()
	var r: Dictionary = k.run({"action": "toolperf_record", "tool": "", "duree": 10})
	if bool(r.get("ok", true)):
		return false
	return true

func test_report_vide() -> bool:
	var k: ToolPerf = _k()
	var r: Dictionary = k.run({"action": "toolperf_report"})
	if not String(r.get("resultat", "")).contains("aucune mesure"):
		return false
	return true

func test_appels_comptes() -> bool:
	var k: ToolPerf = _k()
	k.run({"action": "toolperf_record", "tool": "a", "duree": 10})
	k.run({"action": "toolperf_record", "tool": "a", "duree": 20})
	k.run({"action": "toolperf_record", "tool": "a", "duree": 30})
	var r: Dictionary = k.run({"action": "toolperf_report"})
	if not String(r.get("resultat", "")).contains("3 appel(s)"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_toolperfkit/persist.json"
	var k1: ToolPerf = ToolPerf.new(chemin_etat, Callable())
	k1.run({"action": "toolperf_record", "tool": "p", "duree": 55})
	var k2: ToolPerf = ToolPerf.new(chemin_etat, Callable())
	if k2.mesures.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: ToolPerf = ToolPerf.new("user://t_toolperfkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: ToolPerf = ToolPerf.new("user://t_toolperfkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "toolperf_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: ToolPerf = ToolPerf.new("user://t_toolperfkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "toolperf_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "toolperf_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: ToolPerf = ToolPerf.new("user://t_toolperfkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "toolperf_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "toolperf_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
