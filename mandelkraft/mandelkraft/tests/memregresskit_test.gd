extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_snapshot(): echecs += 1
	if not test_compare_sous_seuil(): echecs += 1
	if not test_compare_alerte(): echecs += 1
	if not test_version_inconnue(): echecs += 1
	if not test_empreinte_invalide(): echecs += 1
	if not test_set_seuil(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[MEMREGRESSKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[MEMREGRESSKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_memregresskit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> MemRegress:
	return MemRegress.new("user://t_memregresskit/etat.json", Callable())

func test_snapshot() -> bool:
	var k: MemRegress = _k()
	var r: Dictionary = k.run({"action": "memregress_snapshot", "version": "v1", "empreinte": 500})
	if not bool(r.get("ok", false)):
		return false
	if k.instantanes.size() != 1:
		return false
	return true

func test_compare_sous_seuil() -> bool:
	var k: MemRegress = _k()
	k.run({"action": "memregress_snapshot", "version": "a", "empreinte": 1000})
	k.run({"action": "memregress_snapshot", "version": "b", "empreinte": 1050})
	var r: Dictionary = k.run({"action": "memregress_compare", "v1": "a", "v2": "b"})
	if not bool(r.get("ok", false)):
		return false
	if bool(r.get("alerte", true)):
		return false
	if int(r.get("ecart", 999)) != 50:
		return false
	return true

func test_compare_alerte() -> bool:
	var k: MemRegress = _k()
	k.run({"action": "memregress_snapshot", "version": "a", "empreinte": 1000})
	k.run({"action": "memregress_snapshot", "version": "b", "empreinte": 1200})
	var r: Dictionary = k.run({"action": "memregress_compare", "v1": "a", "v2": "b"})
	if not bool(r.get("alerte", true)):
		return false
	return true

func test_version_inconnue() -> bool:
	var k: MemRegress = _k()
	k.run({"action": "memregress_snapshot", "version": "a", "empreinte": 100})
	var r: Dictionary = k.run({"action": "memregress_compare", "v1": "a", "v2": "zz"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_empreinte_invalide() -> bool:
	var k: MemRegress = _k()
	var r: Dictionary = k.run({"action": "memregress_snapshot", "version": "v", "empreinte": -1})
	if bool(r.get("ok", true)):
		return false
	return true

func test_set_seuil() -> bool:
	var k: MemRegress = _k()
	var r: Dictionary = k.run({"action": "memregress_set", "seuil_hausse": 25})
	if not bool(r.get("ok", false)):
		return false
	if int(k.config.get("seuil_hausse", -1)) != 25:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_memregresskit/persist.json"
	var k1: MemRegress = MemRegress.new(chemin_etat, Callable())
	k1.run({"action": "memregress_snapshot", "version": "p", "empreinte": 77})
	var k2: MemRegress = MemRegress.new(chemin_etat, Callable())
	if not k2.instantanes.has("p"):
		return false
	return true

func test_self_test() -> bool:
	var k: MemRegress = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: MemRegress = MemRegress.new("user://t_memregresskit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "memregress_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: MemRegress = MemRegress.new("user://t_memregresskit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "memregress_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "memregress_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: MemRegress = MemRegress.new("user://t_memregresskit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "memregress_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "memregress_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
