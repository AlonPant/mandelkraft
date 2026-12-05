extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_define_et_status(): echecs += 1
	if not test_montee_apres_echecs(): echecs += 1
	if not test_plafond_niveau_max(): echecs += 1
	if not test_define_hors_bornes(): echecs += 1
	if not test_domaine_inconnu(): echecs += 1
	if not test_journal(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[ESCALATIONKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[ESCALATIONKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_escalationkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Escalation:
	return Escalation.new("user://t_escalationkit/etat.json", Callable())

func test_define_et_status() -> bool:
	var k: Escalation = _k()
	k.run({"action": "escalation_define", "domaine": "d", "niveau_max": 3, "echecs_requis": 2})
	var r: Dictionary = k.run({"action": "escalation_status"})
	if not String(r.get("resultat", "")).contains("d : niveau 1/3"):
		return false
	return true

func test_montee_apres_echecs() -> bool:
	var k: Escalation = _k()
	k.run({"action": "escalation_define", "domaine": "d", "niveau_max": 3, "echecs_requis": 2})
	var r1: Dictionary = k.run({"action": "escalation_raise", "domaine": "d"})
	if bool(r1.get("montee", true)):
		return false
	var r2: Dictionary = k.run({"action": "escalation_raise", "domaine": "d"})
	if not bool(r2.get("montee", false)):
		return false
	if int(r2.get("niveau", 0)) != 2:
		return false
	return true

func test_plafond_niveau_max() -> bool:
	var k: Escalation = _k()
	k.run({"action": "escalation_define", "domaine": "d", "niveau_max": 2, "echecs_requis": 1})
	k.run({"action": "escalation_raise", "domaine": "d"})
	k.run({"action": "escalation_raise", "domaine": "d"})
	var r: Dictionary = k.run({"action": "escalation_status"})
	if not String(r.get("resultat", "")).contains("d : niveau 2/2"):
		return false
	return true

func test_define_hors_bornes() -> bool:
	var k: Escalation = _k()
	var r1: Dictionary = k.run({"action": "escalation_define", "domaine": "a", "niveau_max": 0})
	var r2: Dictionary = k.run({"action": "escalation_define", "domaine": "b", "echecs_requis": 11})
	if bool(r1.get("ok", true)) or bool(r2.get("ok", true)):
		return false
	return true

func test_domaine_inconnu() -> bool:
	var k: Escalation = _k()
	var r: Dictionary = k.run({"action": "escalation_raise", "domaine": "zz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_status_vide() -> bool:
	var k: Escalation = _k()
	var r: Dictionary = k.run({"action": "escalation_status"})
	if not String(r.get("resultat", "")).contains("aucune escalade"):
		return false
	return true

func test_journal() -> bool:
	var k: Escalation = _k()
	k.run({"action": "escalation_define", "domaine": "d", "niveau_max": 3, "echecs_requis": 1})
	k.run({"action": "escalation_raise", "domaine": "d"})
	if k.journal.size() != 1:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_escalationkit/persist.json"
	var k1: Escalation = Escalation.new(chemin_etat, Callable())
	k1.run({"action": "escalation_define", "domaine": "p", "niveau_max": 4, "echecs_requis": 2})
	var k2: Escalation = Escalation.new(chemin_etat, Callable())
	if not k2.niveaux.has("p"):
		return false
	return true

func test_self_test() -> bool:
	var k: Escalation = Escalation.new("user://t_escalationkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Escalation = Escalation.new("user://t_escalationkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "escalation_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: Escalation = Escalation.new("user://t_escalationkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "escalation_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "escalation_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Escalation = Escalation.new("user://t_escalationkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "escalation_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "escalation_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
