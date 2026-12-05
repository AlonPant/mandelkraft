extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_sain(): echecs += 1
	if not test_degrade(): echecs += 1
	if not test_aucune_donnee(): echecs += 1
	if not test_endpoint_manquant(): echecs += 1
	if not test_rapport(): echecs += 1
	if not test_rapport_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[ENDPOINTHEALTHKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[ENDPOINTHEALTHKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_endpointhealthkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> EndpointHealth:
	return EndpointHealth.new("user://t_endpointhealthkit/etat.json", Callable())

func test_sain() -> bool:
	var k: EndpointHealth = _k()
	k.sonder("ep", true, 10)
	k.sonder("ep", true, 20)
	var r: Dictionary = k.run({"action": "endpointhealth_status", "endpoint": "ep"})
	if not bool(r.get("sain", false)):
		return false
	return true

func test_degrade() -> bool:
	var k: EndpointHealth = _k()
	k.sonder("ep", false, 10)
	k.sonder("ep", false, 20)
	var r: Dictionary = k.run({"action": "endpointhealth_status", "endpoint": "ep"})
	if bool(r.get("sain", true)):
		return false
	return true

func test_aucune_donnee() -> bool:
	var k: EndpointHealth = _k()
	var r: Dictionary = k.run({"action": "endpointhealth_status", "endpoint": "inconnu"})
	if not String(r.get("resultat", "")).contains("aucune donnee"):
		return false
	return true

func test_endpoint_manquant() -> bool:
	var k: EndpointHealth = _k()
	var r: Dictionary = k.run({"action": "endpointhealth_status", "endpoint": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_rapport() -> bool:
	var k: EndpointHealth = _k()
	k.sonder("a", true, 5)
	k.sonder("b", true, 5)
	var r: Dictionary = k.run({"action": "endpointhealth_report"})
	var texte: String = String(r.get("resultat", ""))
	if not texte.contains("a :") or not texte.contains("b :"):
		return false
	return true

func test_rapport_vide() -> bool:
	var k: EndpointHealth = _k()
	var r: Dictionary = k.run({"action": "endpointhealth_report"})
	if not String(r.get("resultat", "")).contains("aucun endpoint sonde"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_endpointhealthkit/persist.json"
	var k1: EndpointHealth = EndpointHealth.new(chemin_etat, Callable())
	k1.sonder("ep", true, 15)
	var k2: EndpointHealth = EndpointHealth.new(chemin_etat, Callable())
	if k2.historique.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: EndpointHealth = EndpointHealth.new("user://t_endpointhealthkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: EndpointHealth = EndpointHealth.new("user://t_endpointhealthkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "endpointhealth_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: EndpointHealth = EndpointHealth.new("user://t_endpointhealthkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "endpointhealth_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "endpointhealth_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: EndpointHealth = EndpointHealth.new("user://t_endpointhealthkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "endpointhealth_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "endpointhealth_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
