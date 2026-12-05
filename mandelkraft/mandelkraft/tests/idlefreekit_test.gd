extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_enqueue(): echecs += 1
	if not test_tick_actif_sans_purge(): echecs += 1
	if not test_tick_inactif(): echecs += 1
	if not test_plafond_par_frame(): echecs += 1
	if not test_nom_manquant(): echecs += 1
	if not test_stats(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[IDLEFREEKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[IDLEFREEKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_idlefreekit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> IdleFree:
	return IdleFree.new("user://t_idlefreekit/etat.json", Callable())

func test_enqueue() -> bool:
	var k: IdleFree = _k()
	var r: Dictionary = k.run({"action": "idlefree_enqueue", "nom": "cache1"})
	if not bool(r.get("ok", false)):
		return false
	if k.file.size() != 1:
		return false
	return true

func test_tick_actif_sans_purge() -> bool:
	var k: IdleFree = _k()
	k.run({"action": "idlefree_enqueue", "nom": "cache1"})
	var r: Dictionary = k.run({"action": "idlefree_tick", "inactif": false})
	if int(r.get("purgees", -1)) != 0:
		return false
	if k.file.size() != 1:
		return false
	return true

func test_tick_inactif() -> bool:
	var k: IdleFree = _k()
	k.run({"action": "idlefree_enqueue", "nom": "cache1"})
	k.run({"action": "idlefree_enqueue", "nom": "index1"})
	var r: Dictionary = k.run({"action": "idlefree_tick", "inactif": true})
	if int(r.get("purgees", -1)) != 2:
		return false
	if k.file.size() != 0:
		return false
	return true

func test_plafond_par_frame() -> bool:
	var k: IdleFree = _k()
	k.run({"action": "idlefree_set", "plafond_par_frame": 2})
	for i: int in range(5):
		k.run({"action": "idlefree_enqueue", "nom": "op" + str(i)})
	var r: Dictionary = k.run({"action": "idlefree_tick", "inactif": true})
	if int(r.get("purgees", -1)) != 2:
		return false
	if k.file.size() != 3:
		return false
	return true

func test_nom_manquant() -> bool:
	var k: IdleFree = _k()
	var r: Dictionary = k.run({"action": "idlefree_enqueue", "nom": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_stats() -> bool:
	var k: IdleFree = _k()
	k.run({"action": "idlefree_enqueue", "nom": "cache1"})
	var r: Dictionary = k.run({"action": "idlefree_stats"})
	if not bool(r.get("ok", false)):
		return false
	if not String(r.get("resultat", "")).contains("file : 1"):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_idlefreekit/persist.json"
	var k1: IdleFree = IdleFree.new(chemin_etat, Callable())
	k1.run({"action": "idlefree_enqueue", "nom": "persist1"})
	var k2: IdleFree = IdleFree.new(chemin_etat, Callable())
	if k2.file.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: IdleFree = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: IdleFree = IdleFree.new("user://t_idlefreekit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "idlefree_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: IdleFree = IdleFree.new("user://t_idlefreekit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "idlefree_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "idlefree_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: IdleFree = IdleFree.new("user://t_idlefreekit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "idlefree_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "idlefree_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
