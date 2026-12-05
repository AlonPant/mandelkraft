extends SceneTree

var echecs: int = 0

func _init() -> void:
	_preparer()
	if not test_aller_retour(): echecs += 1
	if not test_format_invalide(): echecs += 1
	if not test_store_et_load(): echecs += 1
	if not test_cle_inconnue(): echecs += 1
	if not test_donnees_vides(): echecs += 1
	if not test_plafond_taille(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[COMPRESSMEMKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[COMPRESSMEMKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_compressmemkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)

func _k() -> CompressMem:
	return CompressMem.new("user://t_compressmemkit/etat.json", Callable())

func test_aller_retour() -> bool:
	var k: CompressMem = _k()
	var original: String = "aaaaaaaaaabbbcccccccdddddd"
	var c: String = k.compresser(original)
	if String(k.decompresser(c)) != original:
		return false
	if c.length() >= original.length():
		return false
	return true

func test_format_invalide() -> bool:
	var k: CompressMem = _k()
	if k.decompresser("xyz") != "":
		return false
	if k.decompresser("") != "":
		return false
	return true

func test_store_et_load() -> bool:
	var k: CompressMem = _k()
	k.run({"action": "compressmem_store", "cle": "cle1", "donnees": "aaaabbbb"})
	var r: Dictionary = k.run({"action": "compressmem_load", "cle": "cle1"})
	if not bool(r.get("ok", false)):
		return false
	if String(r.get("donnees", "")) != "aaaabbbb":
		return false
	return true

func test_cle_inconnue() -> bool:
	var k: CompressMem = _k()
	var r: Dictionary = k.run({"action": "compressmem_load", "cle": "inconnue"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_donnees_vides() -> bool:
	var k: CompressMem = _k()
	var r: Dictionary = k.run({"action": "compressmem_store", "cle": "vide", "donnees": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_plafond_taille() -> bool:
	var k: CompressMem = _k()
	k.run({"action": "compressmem_set", "plafond_taille": 256})
	var gros: String = ""
	for i: int in range(300):
		gros += "x"
	var r: Dictionary = k.run({"action": "compressmem_store", "cle": "gros", "donnees": gros})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_compressmemkit/persist.json"
	var k1: CompressMem = CompressMem.new(chemin_etat, Callable())
	k1.run({"action": "compressmem_store", "cle": "clep", "donnees": "aaaabb"})
	var k2: CompressMem = CompressMem.new(chemin_etat, Callable())
	if not k2.buffers.has("clep"):
		return false
	return true

func test_self_test() -> bool:
	var k: CompressMem = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: CompressMem = CompressMem.new("user://t_compressmemkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "compressmem_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: CompressMem = CompressMem.new("user://t_compressmemkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "compressmem_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "compressmem_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: CompressMem = CompressMem.new("user://t_compressmemkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "compressmem_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "compressmem_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
