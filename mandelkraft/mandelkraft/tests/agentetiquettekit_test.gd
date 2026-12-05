extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_message_conforme(): echecs += 1
	if not test_longueur_depassee(): echecs += 1
	if not test_set_longueur(): echecs += 1
	if not test_set_langue(): echecs += 1
	if not test_regle_inconnue(): echecs += 1
	if not test_message_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[AGENTETIQUETTEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[AGENTETIQUETTEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_agentetiquettekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> AgentEtiquette:
	return AgentEtiquette.new("user://t_agentetiquettekit/etat.json", Callable())

func test_message_conforme() -> bool:
	var k: AgentEtiquette = _k()
	var r: Dictionary = k.run({"action": "agentetiquette_check", "message": "ok"})
	if int(r.get("violations", []).size()) != 0:
		return false
	return true

func test_longueur_depassee() -> bool:
	var k: AgentEtiquette = _k()
	k.run({"action": "agentetiquette_set", "regle": "longueur_max", "valeur": "10"})
	var r: Dictionary = k.run({"action": "agentetiquette_check", "message": "0123456789ABC"})
	if int(r.get("violations", []).size()) != 1:
		return false
	return true

func test_set_longueur() -> bool:
	var k: AgentEtiquette = _k()
	var r: Dictionary = k.run({"action": "agentetiquette_set", "regle": "longueur_max", "valeur": "100"})
	if not String(r.get("resultat", "")).contains("longueur_max = 100"):
		return false
	return true

func test_set_langue() -> bool:
	var k: AgentEtiquette = _k()
	var r: Dictionary = k.run({"action": "agentetiquette_set", "regle": "langue", "valeur": "en"})
	if not String(r.get("resultat", "")).contains("langue = en"):
		return false
	return true

func test_regle_inconnue() -> bool:
	var k: AgentEtiquette = _k()
	var r: Dictionary = k.run({"action": "agentetiquette_set", "regle": "x", "valeur": "1"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_message_vide() -> bool:
	var k: AgentEtiquette = _k()
	var r: Dictionary = k.run({"action": "agentetiquette_check", "message": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_agentetiquettekit/persist.json"
	var k1: AgentEtiquette = AgentEtiquette.new(chemin_etat, Callable())
	k1.run({"action": "agentetiquette_set", "regle": "langue", "valeur": "en"})
	var k2: AgentEtiquette = AgentEtiquette.new(chemin_etat, Callable())
	if String(k2.regles.get("langue", "")) != "en":
		return false
	return true

func test_self_test() -> bool:
	var k: AgentEtiquette = AgentEtiquette.new("user://t_agentetiquettekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: AgentEtiquette = AgentEtiquette.new("user://t_agentetiquettekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "agentetiquette_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: AgentEtiquette = AgentEtiquette.new("user://t_agentetiquettekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "agentetiquette_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "agentetiquette_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: AgentEtiquette = AgentEtiquette.new("user://t_agentetiquettekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "agentetiquette_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "agentetiquette_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
