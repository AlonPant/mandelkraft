extends SceneTree

var echecs: int = 0
var chemin: String = "user://t_streamloadkit/essai.txt"

func _init() -> void:
	_preparer()
	if not test_lecture_simple(): echecs += 1
	if not test_tranches_successives(): echecs += 1
	if not test_plafond_tranche(): echecs += 1
	if not test_chemin_manquant(): echecs += 1
	if not test_fichier_absent(): echecs += 1
	if not test_offset_negatif(): echecs += 1
	if not test_persistence(): echecs += 1
	if not test_self_test(): echecs += 1
	if not test_export_import(): echecs += 1
	if not test_import_invalide(): echecs += 1
	if echecs == 0:
		print("[STREAMLOADKIT] tests : 10/10 OK")
		quit(0)
	else:
		print("[STREAMLOADKIT] tests : " + str(echecs) + " echec(s)")
		quit(1)

func _preparer() -> void:
	var dossier: String = "user://t_streamloadkit"
	if DirAccess.dir_exists_absolute(dossier):
		for f: String in DirAccess.get_files_at(dossier):
			DirAccess.remove_absolute(dossier + "/" + f)
	var contenu: String = ""
	for i: int in range(100):
		contenu += "ligne " + str(i) + "\n"
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(contenu)
	f.close()

func _k() -> StreamLoad:
	return StreamLoad.new("user://t_streamloadkit/etat.json", Callable())

func test_lecture_simple() -> bool:
	var k: StreamLoad = _k()
	var r: Dictionary = k.run({"action": "streamload_read", "chemin": chemin})
	if not bool(r.get("ok", false)):
		return false
	if int(r.get("octets_lus", -1)) != 4096:
		return false
	return true

func test_tranches_successives() -> bool:
	var k: StreamLoad = _k()
	var r: Dictionary = k.run({"action": "streamload_read", "chemin": chemin, "offset": 0})
	var suivant: int = int(r.get("suivant", -1))
	if suivant != 4096:
		return false
	var total: int = int(r.get("octets_lus", 0))
	var garde: int = 0
	while suivant >= 0 and garde < 100:
		garde += 1
		r = k.run({"action": "streamload_read", "chemin": chemin, "offset": suivant})
		if not bool(r.get("ok", false)):
			return false
		total += int(r.get("octets_lus", 0))
		suivant = int(r.get("suivant", -1))
	if total <= 0:
		return false
	return true

func test_plafond_tranche() -> bool:
	var k: StreamLoad = _k()
	k.run({"action": "streamload_set", "taille_tranche": 16})
	var r: Dictionary = k.run({"action": "streamload_read", "chemin": chemin, "offset": 0})
	if int(r.get("octets_lus", -1)) != 16:
		return false
	return true

func test_chemin_manquant() -> bool:
	var k: StreamLoad = _k()
	var r: Dictionary = k.run({"action": "streamload_read", "chemin": ""})
	if bool(r.get("ok", true)):
		return false
	return true

func test_fichier_absent() -> bool:
	var k: StreamLoad = _k()
	var r: Dictionary = k.run({"action": "streamload_read", "chemin": "user://t_streamloadkit/inexistant.txt"})
	if bool(r.get("ok", true)):
		return false
	return true

func test_offset_negatif() -> bool:
	var k: StreamLoad = _k()
	var r: Dictionary = k.run({"action": "streamload_read", "chemin": chemin, "offset": -5})
	if bool(r.get("ok", true)):
		return false
	return true

func test_persistence() -> bool:
	var chemin_etat: String = "user://t_streamloadkit/persist.json"
	var k1: StreamLoad = StreamLoad.new(chemin_etat, Callable())
	k1.run({"action": "streamload_set", "taille_tranche": 512})
	var k2: StreamLoad = StreamLoad.new(chemin_etat, Callable())
	if int(k2.config.get("taille_tranche", -1)) != 512:
		return false
	return true

func test_self_test() -> bool:
	var k: StreamLoad = _k()
	var r: Dictionary = k.self_test()
	if not bool(r.get("ok", false)):
		return false
	return true
func test_export_import() -> bool:
	var k1: StreamLoad = StreamLoad.new("user://t_streamloadkit/roundtrip.json", Callable())
	var r1: Dictionary = k1.run({"action": "streamload_export"})
	if not bool(r1.get("ok", false)):
		return false
	var instantane: String = String(r1.get("resultat", ""))
	var k2: StreamLoad = StreamLoad.new("user://t_streamloadkit/roundtrip2.json", Callable())
	if not bool(k2.run({"action": "streamload_import", "instantane": instantane}).get("ok", false)):
		return false
	var r3: Dictionary = k2.run({"action": "streamload_export"})
	if String(r3.get("resultat", "")) != instantane:
		return false
	return true

func test_import_invalide() -> bool:
	var k: StreamLoad = StreamLoad.new("user://t_streamloadkit/invalide.json", Callable())
	var r1: Dictionary = k.run({"action": "streamload_import", "instantane": "pas du json"})
	if bool(r1.get("ok", true)):
		return false
	var r2: Dictionary = k.run({"action": "streamload_import", "instantane": "{\"marqueur\":\"etranger-v1-2\"}"})
	if bool(r2.get("ok", true)):
		return false
	return true
