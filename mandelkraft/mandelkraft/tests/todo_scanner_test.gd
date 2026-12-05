extends RefCounted

const TMP: String = "user://mk_todokit_test"

func _mod() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/todo_scanner.gd").new()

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

func test_marque_inconnue() -> String:
	_wipe()
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP, "URGENT")
	if bool(r.get("ok", true)):
		return "la marque inconnue devrait etre refusee"
	return ""

func test_dossier_absent() -> String:
	_wipe()
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP + "/nullepart", "")
	if bool(r.get("ok", true)):
		return "le dossier absent devrait etre refuse"
	return ""

func test_todo_commentaire_gd() -> String:
	_wipe()
	_ecrire("a.gd", "# TODO corriger le calcul\nvar x: int = 1\n")
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP, "")
	if int(r.get("total", 0)) != 1:
		return "un marqueur TODO attendu"
	var items: Array = r.get("items", [])
	var it: Dictionary = items[0]
	if str(it.get("marque", "")) != "TODO":
		return "marque TODO attendue"
	return ""

func test_code_gd_ignore() -> String:
	_wipe()
	_ecrire("b.gd", "var todo: int = 3\n# FIXME plus tard\n")
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP, "")
	if int(r.get("total", 0)) != 1:
		return "seul le commentaire FIXME devrait compter (le code est ignore)"
	return ""

func test_md_tout_scanne() -> String:
	_wipe()
	_ecrire("c.md", "NOTE : relire cette section\n")
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP, "")
	if int(r.get("total", 0)) != 1:
		return "le NOTE du markdown devrait etre detecte"
	return ""

func test_filtre_marque() -> String:
	_wipe()
	_ecrire("d.gd", "# TODO un\n# FIXME deux\n")
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP, "fixme")
	if int(r.get("total", 0)) != 1:
		return "le filtre FIXME devrait trouver une seule entree"
	return ""

func test_plusieurs_marques() -> String:
	_wipe()
	_ecrire("e.gd", "# TODO a\n# FIXME b\n# NOTE c\n# HACK d\n# XXX e\n")
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP, "")
	if int(r.get("total", 0)) != 5:
		return "cinq marqueurs attendus"
	return ""

func test_rapport() -> String:
	_wipe()
	_ecrire("f.gd", "# HACK a revoir\n")
	var t: RefCounted = _mod()
	var r: Dictionary = t.call("scan", TMP, "")
	var rep: String = str(t.call("report", r))
	if not rep.contains("HACK"):
		return "le rapport devrait citer la marque HACK"
	return ""

func _init() -> void:
	var echecs: Array = []
	for m in [:
		"test_marque_inconnue", "test_dossier_absent", "test_todo_commentaire_gd",
		"test_code_gd_ignore", "test_md_tout_scanne", "test_filtre_marque",
		"test_plusieurs_marques", "test_rapport"
	]:
		var r: String = call(m)
		if r != "":
			echecs.append(m + " : " + r)
	_rmpath(TMP)
	if echecs.is_empty():
		print("TODOKIT_TEST OK 8/8")
	else:
		for e in echecs:
			print("ECHEC " + e)
