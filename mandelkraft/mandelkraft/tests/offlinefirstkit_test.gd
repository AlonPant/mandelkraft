extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_declaration(): echecs += 1
	if not test_chemin_invalide(): echecs += 1
	if not test_couverture(): echecs += 1
	if not test_couverture_pleine(): echecs += 1
	if not test_audit_vide(): echecs += 1
	if not test_fonctionnalite_vide(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[OFFLINEFIRSTKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[OFFLINEFIRSTKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_offlinefirstkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> OfflineFirst:
	return OfflineFirst.new("user://t_offlinefirstkit/etat.json", Callable())

func test_declaration() -> bool:
	var k: OfflineFirst = _k()
	var r: Dictionary = k.run({"action": "offlinefirst_audit", "fonctionnalite": "chat", "chemin": "local"})
	if not String(r.get("resultat", "")).contains("chat : local"):
		return false
	return true

func test_chemin_invalide() -> bool:
	var k: OfflineFirst = _k()
	var r: Dictionary = k.run({"action": "offlinefirst_audit", "fonctionnalite": "x", "chemin": "nuage"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_couverture() -> bool:
	var k: OfflineFirst = _k()
	k.run({"action": "offlinefirst_audit", "fonctionnalite": "a", "chemin": "local"})
	k.run({"action": "offlinefirst_audit", "fonctionnalite": "b", "chemin": "degrade"})
	k.run({"action": "offlinefirst_audit", "fonctionnalite": "c", "chemin": "refuse"})
	var r: Dictionary = k.run({"action": "offlinefirst_audit"})
	var texte: String = String(r.get("resultat", ""))
	if not texte.contains("local : 1, degrade : 1, refuse : 1"):
		return false
	return true

func test_couverture_pleine() -> bool:
	var k: OfflineFirst = _k()
	k.run({"action": "offlinefirst_audit", "fonctionnalite": "a", "chemin": "local"})
	var r: Dictionary = k.run({"action": "offlinefirst_audit"})
	if not String(r.get("resultat", "")).contains("100%"):
		return false
	return true

func test_audit_vide() -> bool:
	var k: OfflineFirst = _k()
	var r: Dictionary = k.run({"action": "offlinefirst_audit"})
	if not String(r.get("resultat", "")).contains("aucune fonctionnalite declaree"):
		return false
	return true

func test_fonctionnalite_vide() -> bool:
	var k: OfflineFirst = _k()
	var r: Dictionary = k.run({"action": "offlinefirst_audit", "fonctionnalite": "", "chemin": "local"})
	if bool(r.get("ok", true)) or r.has("couverture") == false and String(r.get("resultat", "")).contains("chat"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_offlinefirstkit/persist.json"
	var k1: OfflineFirst = OfflineFirst.new(chemin_etat, Callable())
	k1.run({"action": "offlinefirst_audit", "fonctionnalite": "chat", "chemin": "local"})
	var k2: OfflineFirst = OfflineFirst.new(chemin_etat, Callable())
	if String(k2.fonctionnalites.get("chat", "")) != "local":
		return false
	return true

func test_self_test() -> bool:
	var k: OfflineFirst = OfflineFirst.new("user://t_offlinefirstkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: OfflineFirst = OfflineFirst.new("user://t_offlinefirstkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "offlinefirst_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: OfflineFirst = OfflineFirst.new("user://t_offlinefirstkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "offlinefirst_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "offlinefirst_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: OfflineFirst = OfflineFirst.new("user://t_offlinefirstkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "offlinefirst_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "offlinefirst_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
