extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_dossier_complet(): echecs += 1
	if not test_dossier_incomplet(): echecs += 1
	if not test_dossier_inconnu(): echecs += 1
	if not test_monolithe_manquant(): echecs += 1
	if not test_liste_manquantes(): echecs += 1
	if not test_maj_dossier(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[QUALIFICATIONKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[QUALIFICATIONKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_qualificationkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Qualification:
	return Qualification.new("user://t_qualificationkit/etat.json", Callable())

func test_dossier_complet() -> bool:
	var k: Qualification = _k()
	k.run({"action": "qualification_build", "monolithe": "m", "tests": 10, "verdict": "OK", "empreinte": "e1", "jules": true})
	var r: Dictionary = k.run({"action": "qualification_show", "monolithe": "m"})
	if not bool(r.get("conforme", false)):
		return false
	return true

func test_dossier_incomplet() -> bool:
	var k: Qualification = _k()
	k.run({"action": "qualification_build", "monolithe": "m", "tests": 0, "verdict": "", "empreinte": "", "jules": false})
	var r: Dictionary = k.run({"action": "qualification_show", "monolithe": "m"})
	if bool(r.get("conforme", true)):
		return false
	return true

func test_dossier_inconnu() -> bool:
	var k: Qualification = _k()
	var r: Dictionary = k.run({"action": "qualification_show", "monolithe": "zz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_monolithe_manquant() -> bool:
	var k: Qualification = _k()
	var r: Dictionary = k.run({"action": "qualification_build", "monolithe": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_liste_manquantes() -> bool:
	var k: Qualification = _k()
	k.run({"action": "qualification_build", "monolithe": "m"})
	var r: Dictionary = k.run({"action": "qualification_show", "monolithe": "m"})
	if not String(r.get("resultat", "")).contains("tests") or not String(r.get("resultat", "")).contains("jules"):
		return false
	return true

func test_maj_dossier() -> bool:
	var k: Qualification = _k()
	k.run({"action": "qualification_build", "monolithe": "m"})
	k.run({"action": "qualification_build", "monolithe": "m", "tests": 10, "verdict": "OK", "empreinte": "e", "jules": true})
	var r: Dictionary = k.run({"action": "qualification_show", "monolithe": "m"})
	if not bool(r.get("conforme", false)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_qualificationkit/persist.json"
	var k1: Qualification = Qualification.new(chemin_etat, Callable())
	k1.run({"action": "qualification_build", "monolithe": "m", "tests": 10})
	var k2: Qualification = Qualification.new(chemin_etat, Callable())
	if not k2.dossiers.has("m"):
		return false
	return true

func test_self_test() -> bool:
	var k: Qualification = Qualification.new("user://t_qualificationkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Qualification = Qualification.new("user://t_qualificationkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "qualification_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: Qualification = Qualification.new("user://t_qualificationkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "qualification_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "qualification_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Qualification = Qualification.new("user://t_qualificationkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "qualification_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "qualification_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
