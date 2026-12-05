extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_alloc_par_classe(): echecs += 1
	if not test_free(): echecs += 1
	if not test_taille_invalide(): echecs += 1
	if not test_cle_inconnue(): echecs += 1
	if not test_realloc_meme_cle(): echecs += 1
	if not test_defrag(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[SLABKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[SLABKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_slabkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> Slab:
	return Slab.new("user://t_slabkit/etat.json", Callable())

func test_alloc_par_classe() -> bool:
	var k: Slab = _k()
	var r1: Dictionary = k.run({"action": "slab_alloc", "cle": "a", "taille": 32})
	var r2: Dictionary = k.run({"action": "slab_alloc", "cle": "b", "taille": 500})
	var r3: Dictionary = k.run({"action": "slab_alloc", "cle": "c", "taille": 9000})
	if not (bool(r1.get("ok", false)) and bool(r2.get("ok", false)) and bool(r3.get("ok", false))):
		return false
	if String(r1.get("classe", "")) != "petit" or String(r2.get("classe", "")) != "moyen" or String(r3.get("classe", "")) != "gros":
		return false
	return true

func test_free() -> bool:
	var k: Slab = _k()
	k.run({"action": "slab_alloc", "cle": "a", "taille": 32})
	var r: Dictionary = k.run({"action": "slab_free", "cle": "a"})
	if not bool(r.get("ok", false)):
		return false
	if k.allocations.has("a"):
		return false
	return true

func test_taille_invalide() -> bool:
	var k: Slab = _k()
	var r: Dictionary = k.run({"action": "slab_alloc", "cle": "x", "taille": -3})
	if bool(r.get("ok", true)):
		return false
	return true

func test_cle_inconnue() -> bool:
	var k: Slab = _k()
	var r: Dictionary = k.run({"action": "slab_free", "cle": "inconnue"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_realloc_meme_cle() -> bool:
	var k: Slab = _k()
	k.run({"action": "slab_alloc", "cle": "a", "taille": 32})
	k.run({"action": "slab_alloc", "cle": "a", "taille": 500})
	if k.allocations.size() != 1:
		return false
	if int(k.occupation["petit"]) != 0:
		return false
	if int(k.occupation["moyen"]) != 500:
		return false
	return true

func test_defrag() -> bool:
	var k: Slab = _k()
	var avant: int = k.defrags
	var r: Dictionary = k.run({"action": "slab_defrag"})
	if not bool(r.get("ok", false)):
		return false
	if k.defrags != avant + 1:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_slabkit/persist.json"
	var k1: Slab = Slab.new(chemin_etat, Callable())
	k1.run({"action": "slab_alloc", "cle": "p", "taille": 32})
	var k2: Slab = Slab.new(chemin_etat, Callable())
	if not k2.allocations.has("p"):
		return false
	return true

func test_self_test() -> bool:
	var k: Slab = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: Slab = Slab.new("user://t_slabkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "slab_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: Slab = Slab.new("user://t_slabkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "slab_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "slab_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: Slab = Slab.new("user://t_slabkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "slab_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "slab_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
