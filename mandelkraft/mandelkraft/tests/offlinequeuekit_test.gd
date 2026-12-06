extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_enqueue_flush(): echecs += 1
	if not test_ordre_priorite(): echecs += 1
	if not test_file_vide(): echecs += 1
	if not test_charge_manquante(): echecs += 1
	if not test_priorite_invalide(): echecs += 1
	if not test_file_pleine(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[OFFLINEQUEUEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[OFFLINEQUEUEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_offlinequeuekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> OfflineQueue:
	return OfflineQueue.new("user://t_offlinequeuekit/etat.json", Callable())

func test_enqueue_flush() -> bool:
	var k: OfflineQueue = _k()
	k.run({"action": "offlinequeue_enqueue", "charge": "a"})
	var r: Dictionary = k.run({"action": "offlinequeue_flush"})
	if int(r.get("traitees", 0)) != 1:
		return false
	return true

func test_ordre_priorite() -> bool:
	var k: OfflineQueue = _k()
	k.run({"action": "offlinequeue_enqueue", "charge": "basse", "priorite": 9})
	k.run({"action": "offlinequeue_enqueue", "charge": "haute", "priorite": 0})
	var r: Dictionary = k.run({"action": "offlinequeue_flush"})
	if not str(r.get("resultat", "")).begins_with("vidange : haute"):
		return false
	return true

func test_file_vide() -> bool:
	var k: OfflineQueue = _k()
	var r: Dictionary = k.run({"action": "offlinequeue_flush"})
	if not str(r.get("resultat", "")).contains("file vide"):
		return false
	return true

func test_charge_manquante() -> bool:
	var k: OfflineQueue = _k()
	var r: Dictionary = k.run({"action": "offlinequeue_enqueue", "charge": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_priorite_invalide() -> bool:
	var k: OfflineQueue = _k()
	var r: Dictionary = k.run({"action": "offlinequeue_enqueue", "charge": "a", "priorite": 10})
	if bool(r.get("ok", true)):
		return false
	return true

func test_file_pleine() -> bool:
	var k: OfflineQueue = _k()
	for i: int in range(OfflineQueue.PLAFOND_FILE):
		k.run({"action": "offlinequeue_enqueue", "charge": "c" + str(i)})
	var r: Dictionary = k.run({"action": "offlinequeue_enqueue", "charge": "debord"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_offlinequeuekit/persist.json"
	var k1: OfflineQueue = OfflineQueue.new(chemin_etat, Callable())
	k1.run({"action": "offlinequeue_enqueue", "charge": "p1"})
	var k2: OfflineQueue = OfflineQueue.new(chemin_etat, Callable())
	if k2.file.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: OfflineQueue = OfflineQueue.new("user://t_offlinequeuekit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: OfflineQueue = OfflineQueue.new("user://t_offlinequeuekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "offlinequeue_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = str(r1.get("resultat", ""))
	var k2: OfflineQueue = OfflineQueue.new("user://t_offlinequeuekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "offlinequeue_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "offlinequeue_export"})
	if str(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: OfflineQueue = OfflineQueue.new("user://t_offlinequeuekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "offlinequeue_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "offlinequeue_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
