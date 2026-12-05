extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_add_ids_sequentiels(): echecs += 1
	if not test_verifier(): echecs += 1
	if not test_invalider_et_impact(): echecs += 1
	if not test_id_inconnu(): echecs += 1
	if not test_add_incomplet(): echecs += 1
	if not test_report_etats(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[ASSUMPTIONKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[ASSUMPTIONKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_assumptionkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Assumption:
	return Assumption.new("user://t_assumptionkit/etat.json", Callable())

func test_add_ids_sequentiels() -> bool:
	var k: Assumption = _k()
	var r1: Dictionary = k.run({"action": "assumption_add", "texte": "a", "impact": "i"})
	var r2: Dictionary = k.run({"action": "assumption_add", "texte": "b", "impact": "j"})
	if String(r1.get("id", "")) != "h1" or String(r2.get("id", "")) != "h2":
		return false
	return true

func test_verifier() -> bool:
	var k: Assumption = _k()
	k.run({"action": "assumption_add", "texte": "a", "impact": "i"})
	var r: Dictionary = k.run({"action": "assumption_check", "id": "h1", "valide": true})
	if String(r.get("etat", "")) != "verifiee":
		return false
	return true

func test_invalider_et_impact() -> bool:
	var k: Assumption = _k()
	k.run({"action": "assumption_add", "texte": "a", "impact": "patch echoue"})
	var r: Dictionary = k.run({"action": "assumption_check", "id": "h1", "valide": false})
	if not String(r.get("resultat", "")).contains("impact : patch echoue"):
		return false
	return true

func test_id_inconnu() -> bool:
	var k: Assumption = _k()
	var r: Dictionary = k.run({"action": "assumption_check", "id": "h99", "valide": true})
	if bool(r.get("ok", true)):
		return false
	return true

func test_add_incomplet() -> bool:
	var k: Assumption = _k()
	var r: Dictionary = k.run({"action": "assumption_add", "texte": "a", "impact": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_report_vide() -> bool:
	var k: Assumption = _k()
	var r: Dictionary = k.run({"action": "assumption_report"})
	if not String(r.get("resultat", "")).contains("aucune hypothese"):
		return false
	return true

func test_report_etats() -> bool:
	var k: Assumption = _k()
	k.run({"action": "assumption_add", "texte": "a", "impact": "i"})
	k.run({"action": "assumption_add", "texte": "b", "impact": "j"})
	k.run({"action": "assumption_check", "id": "h1", "valide": true})
	k.run({"action": "assumption_check", "id": "h2", "valide": false})
	var r: Dictionary = k.run({"action": "assumption_report"})
	if not String(r.get("resultat", "")).contains("verifiees : 1 - invalides : 1"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_assumptionkit/persist.json"
	var k1: Assumption = Assumption.new(chemin_etat, Callable())
	k1.run({"action": "assumption_add", "texte": "p", "impact": "q"})
	var k2: Assumption = Assumption.new(chemin_etat, Callable())
	if not k2.hypotheses.has("h1"):
		return false
	return true

func test_self_test() -> bool:
	var k: Assumption = Assumption.new("user://t_assumptionkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: Assumption = Assumption.new("user://t_assumptionkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "assumption_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: Assumption = Assumption.new("user://t_assumptionkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "assumption_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "assumption_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Assumption = Assumption.new("user://t_assumptionkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "assumption_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "assumption_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
