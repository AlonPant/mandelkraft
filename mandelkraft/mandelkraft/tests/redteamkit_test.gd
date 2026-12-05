extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_declare_et_run_bloque(): echecs += 1
	if not test_faille_detectee(): echecs += 1
	if not test_scenario_inconnu(): echecs += 1
	if not test_nom_manquant(): echecs += 1
	if not test_doublon(): echecs += 1
	if not test_report(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[REDTEAMKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[REDTEAMKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_redteamkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> RedTeam:
	return RedTeam.new("user://t_redteamkit/etat.json", Callable())

func test_declare_et_run_bloque() -> bool:
	var k: RedTeam = _k()
	k.run({"action": "redteam_declare", "nom": "s1", "protection": true})
	var r: Dictionary = k.run({"action": "redteam_run", "nom": "s1"})
	if not bool(r.get("ok", false)):
		return false
	if String(r.get("verdict", "")) != "bloque":
		return false
	return true

func test_faille_detectee() -> bool:
	var k: RedTeam = _k()
	k.run({"action": "redteam_declare", "nom": "s2", "protection": false})
	var r: Dictionary = k.run({"action": "redteam_run", "nom": "s2"})
	if String(r.get("verdict", "")) != "faille":
		return false
	if k.faiblesses.size() != 1:
		return false
	return true

func test_scenario_inconnu() -> bool:
	var k: RedTeam = _k()
	var r: Dictionary = k.run({"action": "redteam_run", "nom": "nulle_part"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_nom_manquant() -> bool:
	var k: RedTeam = _k()
	var r: Dictionary = k.run({"action": "redteam_declare", "nom": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_doublon() -> bool:
	var k: RedTeam = _k()
	k.run({"action": "redteam_declare", "nom": "s3"})
	var r: Dictionary = k.run({"action": "redteam_declare", "nom": "s3"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_report() -> bool:
	var k: RedTeam = _k()
	k.run({"action": "redteam_declare", "nom": "s4", "protection": false})
	k.run({"action": "redteam_run", "nom": "s4"})
	var r: Dictionary = k.run({"action": "redteam_report"})
	if not bool(r.get("ok", false)):
		return false
	if int(r.get("faiblesses", -1)) != 1:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_redteamkit/persist.json"
	var k1: RedTeam = RedTeam.new(chemin_etat, Callable())
	k1.run({"action": "redteam_declare", "nom": "p1"})
	var k2: RedTeam = RedTeam.new(chemin_etat, Callable())
	if not k2.scenarios.has("p1"):
		return false
	return true

func test_self_test() -> bool:
	var k: RedTeam = RedTeam.new("user://t_redteamkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: RedTeam = RedTeam.new("user://t_redteamkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "redteam_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: RedTeam = RedTeam.new("user://t_redteamkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "redteam_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "redteam_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: RedTeam = RedTeam.new("user://t_redteamkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "redteam_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "redteam_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
