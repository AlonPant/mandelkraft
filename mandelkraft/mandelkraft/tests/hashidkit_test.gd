extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_prefixe_fichier(): echecs += 1
	if not test_prefixe_mission(): echecs += 1
	if not test_prefixe_tool(): echecs += 1
	if not test_deterministe(): echecs += 1
	if not test_type_inconnu(): echecs += 1
	if not test_longueur(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[HASHIDKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[HASHIDKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_hashidkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> HashId:
	return HashId.new("user://t_hashidkit/etat.json", Callable())

func test_prefixe_fichier() -> bool:
	var k: HashId = _k()
	var r: Dictionary = k.run({"action": "hashid_make", "type": "fichier", "contenu": "a.gd"})
	if not String(r.get("id", "")).begins_with("f-"):
		return false
	return true

func test_prefixe_mission() -> bool:
	var k: HashId = _k()
	var r: Dictionary = k.run({"action": "hashid_make", "type": "mission", "contenu": "m1"})
	if not String(r.get("id", "")).begins_with("m-"):
		return false
	return true

func test_prefixe_tool() -> bool:
	var k: HashId = _k()
	var r: Dictionary = k.run({"action": "hashid_make", "type": "tool", "contenu": "t1"})
	if not String(r.get("id", "")).begins_with("t-"):
		return false
	return true

func test_deterministe() -> bool:
	var k: HashId = _k()
	var r1: Dictionary = k.run({"action": "hashid_make", "type": "fichier", "contenu": "a.gd"})
	var r2: Dictionary = k.run({"action": "hashid_make", "type": "fichier", "contenu": "a.gd"})
	if String(r1.get("id", "")) != String(r2.get("id", "")):
		return false
	return true

func test_type_inconnu() -> bool:
	var k: HashId = _k()
	var r: Dictionary = k.run({"action": "hashid_make", "type": "zz", "contenu": "x"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_longueur() -> bool:
	var k: HashId = _k()
	var r: Dictionary = k.run({"action": "hashid_make", "type": "fichier", "contenu": "a.gd"})
	if String(r.get("id", "")).length() != 2 + LONGUEUR_EMPREINTE:
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_hashidkit/persist.json"
	var k1: HashId = HashId.new(chemin_etat, Callable())
	k1.run({"action": "hashid_make", "type": "fichier", "contenu": "a.gd"})
	var k2: HashId = HashId.new(chemin_etat, Callable())
	if k2.ids.size() != 1:
		return false
	return true

func test_self_test() -> bool:
	var k: HashId = HashId.new("user://t_hashidkit/selftest.json", Callable())
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true

func test_export_import() -> bool:
	var k1: HashId = HashId.new("user://t_hashidkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "hashid_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: HashId = HashId.new("user://t_hashidkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "hashid_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "hashid_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: HashId = HashId.new("user://t_hashidkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "hashid_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "hashid_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
