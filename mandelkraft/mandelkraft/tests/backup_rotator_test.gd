extends RefCounted
## tests de BackupRotator : snapshot et copie, nom invalide refuse, dossier
## absent refuse, exclusions, rotation, list triee, restore, prune et
## rapport. aucun reseau.

const TMP_DIR: String = "user://mk_backupkit_test"

var _rot: RefCounted = null

func _mod() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/backup_rotator.gd").new()

func _rmpath(chemin: String) -> void:
	var d: DirAccess = DirAccess.open(chemin)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		var cible: String = chemin.path_join(nom)
		if d.current_is_dir():
			_rmpath(cible)
		else:
			DirAccess.remove_absolute(cible)
		nom = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP_DIR)
	DirAccess.make_dir_recursive_absolute(TMP_DIR)

func _projet() -> String:
	var p: String = TMP_DIR + "/projet"
	DirAccess.make_dir_recursive_absolute(p)
	var f: FileAccess = FileAccess.open(p + "/main.gd", FileAccess.WRITE)
	f.store_string("extends Node" + "\n")
	f.close()
	var f2: FileAccess = FileAccess.open(p + "/notes.txt", FileAccess.WRITE)
	f2.store_string("notes")
	f2.close()
	var f3: FileAccess = FileAccess.open(p + "/main.gd.bak", FileAccess.WRITE)
	f3.store_string("vieux")
	f3.close()
	DirAccess.make_dir_recursive_absolute(p + "/.godot")
	var f4: FileAccess = FileAccess.open(p + "/.godot/cache.txt", FileAccess.WRITE)
	f4.store_string("cache")
	f4.close()
	return p

func _rotateur() -> RefCounted:
	var r: RefCounted = _mod()
	r.set("racine", TMP_DIR + "/backups")
	return r

func test_snapshot_et_copie() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	var p: String = _projet()
	var res: Dictionary = r.call("snapshot", p, "projet")
	if not bool(res.get("ok", false)):
		return "le snapshot devrait reussir"
	if int(res.get("total", 0)) != 2:
		return "2 fichiers attendus (main.gd + notes.txt), obtenu : " + str(int(res.get("total", 0)))
	var stamp: String = str(res.get("stamp", ""))
	if stamp.length() != 26:
		return "le stamp devrait faire 26 caracteres"
	var fa: FileAccess = FileAccess.open(TMP_DIR + "/backups/projet/" + stamp + "/main.gd", FileAccess.READ)
	if fa == null:
		return "le fichier copie devrait exister"
	if fa.get_as_text() != "extends Node" + "\n":
		return "le contenu copie devrait correspondre"
	fa.close()
	_wipe()
	return ""

func test_nom_invalide() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	var res: Dictionary = r.call("snapshot", _projet(), "")
	if bool(res.get("ok", true)):
		return "un nom vide devrait etre refuse"
	if not str(res.get("error", "")).contains("invalide"):
		return "l erreur devrait etre explicite"
	_wipe()
	return ""

func test_dossier_absent_ou_vide() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	var res: Dictionary = r.call("snapshot", TMP_DIR + "/inexistant", "projet")
	if bool(res.get("ok", true)):
		return "un dossier absent devrait etre refuse"
	DirAccess.make_dir_recursive_absolute(TMP_DIR + "/vide")
	var res2: Dictionary = r.call("snapshot", TMP_DIR + "/vide", "projet")
	if bool(res2.get("ok", true)):
		return "un dossier vide devrait etre refuse"
	if not str(res2.get("error", "")).contains("vide"):
		return "l erreur de dossier vide devrait etre explicite"
	_wipe()
	return ""

func test_exclusions() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	var p: String = _projet()
	var res: Dictionary = r.call("snapshot", p, "projet")
	var stamp: String = str(res.get("stamp", ""))
	var d: DirAccess = DirAccess.open(TMP_DIR + "/backups/projet/" + stamp)
	if d == null:
		return "le snapshot devrait exister"
	d.list_dir_begin()
	var noms: Array = []
	var s: String = d.get_next()
	while s != "":
		noms.append(s)
		s = d.get_next()
	d.list_dir_end()
	if noms.has(".godot"):
		return "le dossier .godot devrait etre exclu"
	if noms.has("main.gd.bak"):
		return "les .bak devraient etre exclus"
	if not noms.has("manifeste.json"):
		return "le manifeste devrait etre ecrit"
	_wipe()
	return ""

func test_rotation() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	var p: String = _projet()
	var prem: String = ""
	for i: int in range(12):
		var res: Dictionary = r.call("snapshot", p, "projet")
		if i == 0:
			prem = str(res.get("stamp", ""))
	var snaps: Array = r.call("list", "projet")
	if snaps.size() != 10:
		return "la rotation devrait garder 10 snapshots, obtenu : " + str(snaps.size())
	if snaps.has(prem):
		return "le plus ancien snapshot devrait avoir ete supprime"
	_wipe()
	return ""

func test_list_triee() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	r.call("snapshot", _projet(), "projet")
	var snaps: Array = r.call("list", "projet")
	if snaps.size() != 1:
		return "un snapshot devrait etre liste"
	if snaps.size() > 1:
		if str(snaps[0]) < str(snaps[1]):
			return "le plus recent devrait venir en premier"
	var vide: Array = r.call("list", "inconnu")
	if not vide.is_empty():
		return "un nom inconnu devrait donner une liste vide"
	_wipe()
	return ""

func test_restore() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	var p: String = _projet()
	var res: Dictionary = r.call("snapshot", p, "projet")
	var stamp: String = str(res.get("stamp", ""))
	var dest: String = TMP_DIR + "/restaure"
	var res2: Dictionary = r.call("restore", "projet", stamp, dest)
	if not bool(res2.get("ok", false)):
		return "la restauration devrait reussir"
	if int(res2.get("total", 0)) != 2:
		return "2 fichiers restaures attendus (manifeste exclu)"
	var fa: FileAccess = FileAccess.open(dest + "/notes.txt", FileAccess.READ)
	if fa == null:
		return "le fichier restaure devrait exister"
	fa.close()
	var res3: Dictionary = r.call("restore", "projet", "20000101_000000", dest)
	if bool(res3.get("ok", true)):
		return "un stamp inconnu devrait etre refuse"
	_wipe()
	return ""

func test_prune_et_rapport() -> String:
	_wipe()
	var r: RefCounted = _rotateur()
	var p: String = _projet()
	for i: int in range(5):
		r.call("snapshot", p, "projet")
	var supprimes: int = int(r.call("prune", "projet", 2))
	if supprimes != 3:
		return "prune devrait supprimer 3 snapshots, obtenu : " + str(supprimes)
	if r.call("list", "projet").size() != 2:
		return "2 snapshots devraient rester"
	var txt: String = str(r.call("report"))
	if not txt.contains("projet"):
		return "le rapport devrait citer le nom de sauvegarde"
	_wipe()
	return ""
