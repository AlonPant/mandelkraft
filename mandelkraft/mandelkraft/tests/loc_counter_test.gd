extends RefCounted

const TMP: String = "user://mk_loccountkit_test"

func _mod() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/loc_counter.gd").new()

func _rmpath(chemin: String) -> void:
	if FileAccess.file_exists(chemin):
		DirAccess.remove_absolute(chemin)
	elif DirAccess.dir_exists_absolute(chemin):
		var d: DirAccess = DirAccess.open(chemin)
		if d != null:
			d.list_dir_begin()
			var e: String = d.get_next()
			while e != "":
				_rmpath(chemin.path_join(e))
				e = d.get_next()
			d.list_dir_end()
		DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP)
	DirAccess.make_dir_recursive_absolute(TMP)

func _ecrire(nom: String, contenu: String) -> void:
	var f: FileAccess = FileAccess.open(TMP.path_join(nom), FileAccess.WRITE)
	if f != null:
		f.store_string(contenu)
		f.close()

func test_dossier_absent() -> String:
	_wipe()
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP + "/nullepart")
	if bool(r.get("ok", true)):
		return "le dossier absent devrait etre refuse"
	return ""

func test_comptage_simple() -> String:
	_wipe()
	_ecrire("a.gd", "var x: int = 1\n\n# commentaire\nvar y: int = 2\n")
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP)
	if int(r.get("total", 0)) != 4:
		return "quatre lignes attendues"
	var st: Dictionary = r.get("par_ext", {}).get(".gd", {})
	if int(st.get("code", 0)) != 2:
		return "deux lignes de code attendues"
	if int(st.get("commentaires", 0)) != 1:
		return "un commentaire attendu"
	if int(st.get("vides", 0)) != 1:
		return "une ligne vide attendue"
	return ""

func test_extension_non_suivie() -> String:
	_wipe()
	_ecrire("b.png", "donnees binaires\n")
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP)
	if int(r.get("fichiers", 0)) != 0:
		return "le .png ne devrait pas etre compte"
	return ""

func test_plusieurs_extensions() -> String:
	_wipe()
	_ecrire("c.gd", "var a: int = 1\n")
	_ecrire("d.md", "# titre\ntexte\n")
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP)
	var pe: Dictionary = r.get("par_ext", {})
	if not pe.has(".gd") or not pe.has(".md"):
		return "les deux extensions devraient etre comptees"
	return ""

func test_lignes_avec_espaces() -> String:
	_wipe()
	_ecrire("e.gd", "   \n\t\nvar z: int = 0\n")
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP)
	var st: Dictionary = r.get("par_ext", {}).get(".gd", {})
	if int(st.get("vides", 0)) != 2:
		return "deux lignes blanches attendues (espaces et tabulation)"
	return ""

func test_total_global() -> String:
	_wipe()
	_ecrire("f.gd", "a\nb\n")
	_ecrire("g.md", "c\n")
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP)
	if int(r.get("total", 0)) != 3:
		return "trois lignes au total attendues"
	return ""

func test_fichiers_compte() -> String:
	_wipe()
	_ecrire("h.gd", "a\n")
	_ecrire("i.gd", "b\n")
	_ecrire("j.txt", "c\n")
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP)
	if int(r.get("fichiers", 0)) != 3:
		return "trois fichiers attendus"
	return ""

func test_rapport() -> String:
	_wipe()
	_ecrire("k.gd", "a\n")
	var l: RefCounted = _mod()
	var r: Dictionary = l.call("count", TMP)
	var rep: String = str(l.call("report", r))
	if not rep.contains(".gd"):
		return "le rapport devrait citer l extension .gd"
	return ""

func _init() -> void:
	var echecs: Array = []
	for m in [:
		"test_dossier_absent", "test_comptage_simple", "test_extension_non_suivie",
		"test_plusieurs_extensions", "test_lignes_avec_espaces", "test_total_global",
		"test_fichiers_compte", "test_rapport"
	]:
		var r: String = call(m)
		if r != "":
			echecs.append(m + " : " + r)
	_rmpath(TMP)
	if echecs.is_empty():
		print("LOCCOUNTKIT_TEST OK 8/8")
	else:
		for e in echecs:
			print("ECHEC " + e)
