extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_motif_nombre(): echecs += 1
	if not test_motifs_combines(): echecs += 1
	if not test_motif_inconnu(): echecs += 1
	if not test_explication(): echecs += 1
	if not test_exemples_ok_et_non(): echecs += 1
	if not test_regex_invalide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[REGEXBUILDERKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[REGEXBUILDERKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_regexbuilderkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> RegexBuilder:
	return RegexBuilder.new("user://t_regexbuilderkit/etat.json", Callable())

func test_motif_nombre() -> bool:
	var k: RegexBuilder = _k()
	var r: Dictionary = k.run({"action": "regexbuilder_build", "motifs": ["nombre"]})
	if String(r.get("regex", "")) != "^[0-9]+$":
		return false
	return true

func test_motifs_combines() -> bool:
	var k: RegexBuilder = _k()
	var r: Dictionary = k.run({"action": "regexbuilder_build", "motifs": ["nombre", "chemin"]})
	if String(r.get("regex", "")) != "^[0-9]+[a-zA-Z0-9_/]+$":
		return false
	return true

func test_motif_inconnu() -> bool:
	var k: RegexBuilder = _k()
	var r: Dictionary = k.run({"action": "regexbuilder_build", "motifs": ["zz"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_explication() -> bool:
	var k: RegexBuilder = _k()
	var r: Dictionary = k.run({"action": "regexbuilder_build", "motifs": ["date"]})
	if not String(r.get("resultat", "")).contains("date -> [0-9]"):
		return false
	return true

func test_exemples_ok_et_non() -> bool:
	var k: RegexBuilder = _k()
	var r: Dictionary = k.run({"action": "regexbuilder_test", "regex": "^[0-9]+$", "exemples": ["7", "x"]})
	var texte: String = String(r.get("resultat", ""))
	if not texte.contains("7 : ok") or not texte.contains("x : non"):
		return false
	return true

func test_regex_invalide() -> bool:
	var k: RegexBuilder = _k()
	var r: Dictionary = k.run({"action": "regexbuilder_test", "regex": "*", "exemples": ["a"]})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_regexbuilderkit/persist.json"
	var k1: RegexBuilder = RegexBuilder.new(chemin_etat, Callable())
	k1.run({"action": "regexbuilder_build", "motifs": ["nombre"]})
	var k2: RegexBuilder = RegexBuilder.new(chemin_etat, Callable())
	if k2.motifs_batis.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: RegexBuilder = RegexBuilder.new("user://t_regexbuilderkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: RegexBuilder = RegexBuilder.new("user://t_regexbuilderkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "regexbuilder_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: RegexBuilder = RegexBuilder.new("user://t_regexbuilderkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "regexbuilder_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "regexbuilder_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: RegexBuilder = RegexBuilder.new("user://t_regexbuilderkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "regexbuilder_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "regexbuilder_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
