extends SceneTree

var echecs: int = 0
var chemin: String = "user://t_lazypackkit/ressource.res"

func _init() -> void:
	_preparer()
	if not test_probe_sans_contenu(): echecs += 1
	if not test_load_apres_probe(): echecs += 1
	if not test_load_sans_probe(): echecs += 1
	if not test_probe_fichier_absent(): echecs += 1
	if not test_chemin_manquant(): echecs += 1
	if not test_double_probe(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[LAZYPACKKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[LAZYPACKKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_lazypackkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string("0123456789abcdef0123456789abcdef")
	f.close()

func _k() -> LazyPack:
	return LazyPack.new("user://t_lazypackkit/etat.json", Callable())

func test_probe_sans_contenu() -> bool:
	var k: LazyPack = _k()
	var r: Dictionary = k.run({"action": "lazypack_probe", "chemin": chemin})
	if not bool(r.get("ok", false)):
		return false
	var e: Dictionary = r.get("ressource", {}) as Dictionary
	if String(e.get("etat", "")) != "partielle":
		return false
	if int(e.get("taille", -1)) != 32:
		return false
	return true

func test_load_apres_probe() -> bool:
	var k: LazyPack = _k()
	k.run({"action": "lazypack_probe", "chemin": chemin})
	var r: Dictionary = k.run({"action": "lazypack_load", "chemin": chemin})
	if not bool(r.get("ok", false)):
		return false
	if String((k.registre[chemin] as Dictionary).get("etat", "")) != "chargee":
		return false
	return true

func test_load_sans_probe() -> bool:
	var k: LazyPack = _k()
	var r: Dictionary = k.run({"action": "lazypack_load", "chemin": chemin})
	if bool(r.get("ok", true)):
		return false
	return true

func test_probe_fichier_absent() -> bool:
	var k: LazyPack = _k()
	var r: Dictionary = k.run({"action": "lazypack_probe", "chemin": "user://t_lazypackkit/absent.res"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_chemin_manquant() -> bool:
	var k: LazyPack = _k()
	var r: Dictionary = k.run({"action": "lazypack_probe", "chemin": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_double_probe() -> bool:
	var k: LazyPack = _k()
	k.run({"action": "lazypack_probe", "chemin": chemin})
	var r: Dictionary = k.run({"action": "lazypack_probe", "chemin": chemin})
	if not bool(r.get("ok", false)):
		return false
	if k.registre.size() != 1:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_lazypackkit/persist.json"
	var k1: LazyPack = LazyPack.new(chemin_etat, Callable())
	k1.run({"action": "lazypack_probe", "chemin": chemin})
	var k2: LazyPack = LazyPack.new(chemin_etat, Callable())
	if not k2.registre.has(chemin):
		return false
	return true

func test_self_test() -> bool:
	var k: LazyPack = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: LazyPack = LazyPack.new("user://t_lazypackkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "lazypack_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: LazyPack = LazyPack.new("user://t_lazypackkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "lazypack_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "lazypack_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: LazyPack = LazyPack.new("user://t_lazypackkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "lazypack_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "lazypack_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
