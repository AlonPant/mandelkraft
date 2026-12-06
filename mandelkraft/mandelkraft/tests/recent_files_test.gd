extends RefCounted
## tests de RecentFiles : push, dedoublonnage, plafond, retrait, vidage,
## persistance aller-retour, fichier corrompu, comptage. aucun reseau.

const TMP: String = "user://mk_recentkit_test/recent.json"

func _fresh() -> RefCounted:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_recentkit_test"):
		d.dir_remove("mk_recentkit_test")
	DirAccess.make_dir_recursive_absolute("user://mk_recentkit_test")
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/recent_files.gd").replace("class_name RecentFiles\n", "")
	g.reload()
	var r: RefCounted = g.new()
	r.set("chemin_fichier", TMP)
	return r

func _clean() -> void:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_recentkit_test"):
		d.dir_remove("mk_recentkit_test")

func test_push_et_ordre() -> String:
	var r: RefCounted = _fresh()
	r.call("push", "res://a.gd")
	r.call("push", "res://b.gd")
	var l: Array = r.call("list")
	if l.size() != 2 or str(l[0]) != "res://b.gd":
		return "le plus recent devrait etre en tete : " + str(l)
	_clean()
	return ""

func test_vide_refuse() -> String:
	var r: RefCounted = _fresh()
	if bool(r.call("push", "   ")):
		return "un chemin vide devrait etre refuse"
	_clean()
	return ""

func test_dedoublonnage() -> String:
	var r: RefCounted = _fresh()
	r.call("push", "res://a.gd")
	r.call("push", "res://b.gd")
	r.call("push", "res://a.gd")
	var l: Array = r.call("list")
	if l.size() != 2 or str(l[0]) != "res://a.gd":
		return "push devrait remonter sans dupliquer : " + str(l)
	_clean()
	return ""

func test_plafond_rotation() -> String:
	var r: RefCounted = _fresh()
	var i: int = 0
	while i < 55:
		r.call("push", "res://f" + str(i) + ".gd")
		i += 1
	if int(r.call("count")) != 50:
		return "la liste devrait etre plafonnee a 50"
	if str(r.call("list")[0]) != "res://f54.gd":
		return "le plus recent devrait rester en tete"
	_clean()
	return ""

func test_remove() -> String:
	var r: RefCounted = _fresh()
	r.call("push", "res://a.gd")
	if not bool(r.call("remove", "res://a.gd")):
		return "remove d un present devrait reussir"
	if bool(r.call("remove", "res://absent.gd")):
		return "remove d un absent devrait echouer"
	_clean()
	return ""

func test_clear() -> String:
	var r: RefCounted = _fresh()
	r.call("push", "res://a.gd")
	r.call("clear")
	if int(r.call("count")) != 0:
		return "clear devrait vider la liste"
	_clean()
	return ""

func test_persistance() -> String:
	var r: RefCounted = _fresh()
	r.call("push", "res://a.gd")
	r.call("push", "res://b.gd")
	if not bool(r.call("save_store")):
		return "la sauvegarde devrait reussir"
	var r2: RefCounted = _fresh()
	r2.call("load_store")
	var l: Array = r2.call("list")
	if l.size() != 2 or str(l[0]) != "res://b.gd":
		return "l aller-retour devrait conserver l ordre : " + str(l)
	_clean()
	return ""

func test_corrompu_vide() -> String:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_recentkit_test"):
		d.dir_remove("mk_recentkit_test")
	DirAccess.make_dir_recursive_absolute("user://mk_recentkit_test")
	var f: FileAccess = FileAccess.open(TMP, FileAccess.WRITE)
	f.store_string("entrees pas du json ]")
	f.close()
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/recent_files.gd").replace("class_name RecentFiles\n", "")
	g.reload()
	var r: RefCounted = g.new()
	r.set("chemin_fichier", TMP)
	r.call("load_store")
	if int(r.call("count")) != 0:
		return "un fichier corrompu devrait donner une liste vide"
	_clean()
	return ""

