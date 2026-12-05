extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_record(): echecs += 1
	if not test_cumul(): echecs += 1
	if not test_source_vide(): echecs += 1
	if not test_tableau_vide(): echecs += 1
	if not test_tri_decroissant(): echecs += 1
	if not test_defaut_valeur(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[STATSCENTERKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[STATSCENTERKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_statscenterkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> StatsCenter:
	return StatsCenter.new("user://t_statscenterkit/etat.json", Callable())

func test_record() -> bool:
	var k: StatsCenter = _k()
	var r: Dictionary = k.run({"action": "statscenter_record", "source": "s", "valeur": 2})
	if not String(r.get("resultat", "")).contains("s = 2"):
		return false
	return true

func test_cumul() -> bool:
	var k: StatsCenter = _k()
	k.run({"action": "statscenter_record", "source": "s", "valeur": 1})
	var r: Dictionary = k.run({"action": "statscenter_record", "source": "s", "valeur": 2})
	if not String(r.get("resultat", "")).contains("s = 3"):
		return false
	return true

func test_source_vide() -> bool:
	var k: StatsCenter = _k()
	var r: Dictionary = k.run({"action": "statscenter_record", "source": "", "valeur": 1})
	if bool(r.get("ok", true)):
		return false
	return true

func test_tableau_vide() -> bool:
	var k: StatsCenter = _k()
	var r: Dictionary = k.run({"action": "statscenter_show"})
	if not String(r.get("resultat", "")).contains("aucune statistique"):
		return false
	return true

func test_tri_decroissant() -> bool:
	var k: StatsCenter = _k()
	k.run({"action": "statscenter_record", "source": "petit", "valeur": 1})
	k.run({"action": "statscenter_record", "source": "grand", "valeur": 9})
	var r: Dictionary = k.run({"action": "statscenter_show"})
	var texte: String = String(r.get("resultat", ""))
	if texte.begins_with("grand :") == false:
		return false
	return true

func test_defaut_valeur() -> bool:
	var k: StatsCenter = _k()
	var r: Dictionary = k.run({"action": "statscenter_record", "source": "s"})
	if not String(r.get("resultat", "")).contains("s = 1"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_statscenterkit/persist.json"
	var k1: StatsCenter = StatsCenter.new(chemin_etat, Callable())
	k1.run({"action": "statscenter_record", "source": "s", "valeur": 5})
	var k2: StatsCenter = StatsCenter.new(chemin_etat, Callable())
	if int(k2.compteurs.get("s", 0)) != 5:
		return false
	return true

func test_self_test() -> bool:
	var k: StatsCenter = StatsCenter.new("user://t_statscenterkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: StatsCenter = StatsCenter.new("user://t_statscenterkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "statscenter_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: StatsCenter = StatsCenter.new("user://t_statscenterkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "statscenter_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "statscenter_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: StatsCenter = StatsCenter.new("user://t_statscenterkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "statscenter_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "statscenter_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
