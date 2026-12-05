extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_conflit_simple(): echecs += 1
	if not test_dossiers_separes(): echecs += 1
	if not test_meme_nom_sans_conflit(): echecs += 1
	if not test_scan_vide(): echecs += 1
	if not test_jamais_automatique(): echecs += 1
	if not test_tri_conflits(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[CASECONFLICTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[CASECONFLICTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_caseconflictkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> CaseConflict:
	return CaseConflict.new("user://t_caseconflictkit/etat.json", Callable())

func test_conflit_simple() -> bool:
	var k: CaseConflict = _k()
	var r: Dictionary = k.run({"action": "caseconflict_scan", "chemins": ["src/A.txt", "src/a.txt"]})
	if int(r.get("conflits", []).size()) != 1:
		return false
	return true

func test_dossiers_separes() -> bool:
	var k: CaseConflict = _k()
	var r: Dictionary = k.run({"action": "caseconflict_scan", "chemins": ["src/a.txt", "dst/a.txt"]})
	if int(r.get("conflits", []).size()) != 0:
		return false
	return true

func test_meme_nom_sans_conflit() -> bool:
	var k: CaseConflict = _k()
	var r: Dictionary = k.run({"action": "caseconflict_scan", "chemins": ["src/a.txt", "src/a.txt"]})
	if int(r.get("conflits", []).size()) != 0:
		return false
	return true

func test_scan_vide() -> bool:
	var k: CaseConflict = _k()
	var r: Dictionary = k.run({"action": "caseconflict_scan", "chemins": []})
	if bool(r.get("ok", true)):
		return false
	return true

func test_jamais_automatique() -> bool:
	var k: CaseConflict = _k()
	var r: Dictionary = k.run({"action": "caseconflict_scan", "chemins": ["s/X.txt", "s/x.txt"]})
	if not String(r.get("resultat", "")).contains("jamais automatique"):
		return false
	return true

func test_tri_conflits() -> bool:
	var k: CaseConflict = _k()
	var r: Dictionary = k.run({"action": "caseconflict_scan", "chemins": ["z/A.txt", "z/a.txt", "a/B.txt", "a/b.txt"]})
	var conflits: Array = r.get("conflits", [])
	if conflits.size() != 2 or String(conflits[0]["cle"]).begins_with("z/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_caseconflictkit/persist.json"
	var k1: CaseConflict = CaseConflict.new(chemin_etat, Callable())
	k1.run({"action": "caseconflict_scan", "chemins": ["a/X", "a/x"]})
	var k2: CaseConflict = CaseConflict.new(chemin_etat, Callable())
	if k2.dernier_rapport == "":
		return false
	return true

func test_self_test() -> bool:
	var k: CaseConflict = CaseConflict.new("user://t_caseconflictkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: CaseConflict = CaseConflict.new("user://t_caseconflictkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "caseconflict_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: CaseConflict = CaseConflict.new("user://t_caseconflictkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "caseconflict_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "caseconflict_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: CaseConflict = CaseConflict.new("user://t_caseconflictkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "caseconflict_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "caseconflict_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
