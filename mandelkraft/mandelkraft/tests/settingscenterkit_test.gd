extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_set_valide(): echecs += 1
	if not test_set_non_valide(): echecs += 1
	if not test_inventaire(): echecs += 1
	if not test_recherche(): echecs += 1
	if not test_cle_manquante(): echecs += 1
	if not test_journal(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[SETTINGSCENTERKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[SETTINGSCENTERKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_settingscenterkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> SettingsCenter:
	return SettingsCenter.new("user://t_settingscenterkit/etat.json", Callable())

func test_set_valide() -> bool:
	var k: SettingsCenter = _k()
	var r: Dictionary = k.run({"action": "settingscenter_set", "cle": "c", "valeur": "v", "valide": true})
	if not String(r.get("resultat", "")).contains("c = v"):
		return false
	return true

func test_set_non_valide() -> bool:
	var k: SettingsCenter = _k()
	var r: Dictionary = k.run({"action": "settingscenter_set", "cle": "c", "valeur": "v"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_inventaire() -> bool:
	var k: SettingsCenter = _k()
	k.run({"action": "settingscenter_set", "cle": "a", "valeur": "1", "valide": true})
	var r: Dictionary = k.run({"action": "settingscenter_list"})
	if not String(r.get("resultat", "")).contains("a = 1"):
		return false
	return true

func test_recherche() -> bool:
	var k: SettingsCenter = _k()
	k.run({"action": "settingscenter_set", "cle": "delai_max", "valeur": "5", "valide": true})
	k.run({"action": "settingscenter_set", "cle": "theme", "valeur": "sombre", "valide": true})
	var r: Dictionary = k.run({"action": "settingscenter_list", "filtre": "delai"})
	var texte: String = String(r.get("resultat", ""))
	if not texte.contains("delai_max = 5") or texte.contains("theme"):
		return false
	return true

func test_cle_manquante() -> bool:
	var k: SettingsCenter = _k()
	var r: Dictionary = k.run({"action": "settingscenter_set", "cle": "", "valeur": "v", "valide": true})
	if bool(r.get("ok", true)):
		return false
	return true

func test_journal() -> bool:
	var k: SettingsCenter = _k()
	k.run({"action": "settingscenter_set", "cle": "c", "valeur": "1", "valide": true})
	k.run({"action": "settingscenter_set", "cle": "c", "valeur": "2", "valide": true})
	if not String(k.rapport()).contains("journal : 2/"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_settingscenterkit/persist.json"
	var k1: SettingsCenter = SettingsCenter.new(chemin_etat, Callable())
	k1.run({"action": "settingscenter_set", "cle": "c", "valeur": "v", "valide": true})
	var k2: SettingsCenter = SettingsCenter.new(chemin_etat, Callable())
	if not k2.reglages.has("c"):
		return false
	return true

func test_self_test() -> bool:
	var k: SettingsCenter = SettingsCenter.new("user://t_settingscenterkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: SettingsCenter = SettingsCenter.new("user://t_settingscenterkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "settingscenter_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: SettingsCenter = SettingsCenter.new("user://t_settingscenterkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "settingscenter_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "settingscenter_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: SettingsCenter = SettingsCenter.new("user://t_settingscenterkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "settingscenter_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "settingscenter_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
