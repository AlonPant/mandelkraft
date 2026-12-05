extends RefCounted

const TMP: String = "user://mk_grepkit_test"

func _mod() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/grep_engine.gd").new()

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

func _ecrire(nom: String, contenu: String) -> String:
	var chemin: String = TMP.path_join(nom)
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	if f == null:
		return ""
	f.store_string(contenu)
	f.close()
	return chemin

func test_motif_vide() -> String:
	_wipe()
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "  ", TMP, false)
	if bool(r.get("ok", true)):
		return "le motif vide devrait etre refuse"
	return ""

func test_motif_invalide() -> String:
	_wipe()
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "([a", TMP, false)
	if bool(r.get("ok", true)):
		return "le motif invalide devrait etre refuse"
	return ""

func test_dossier_absent() -> String:
	_wipe()
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "abc", TMP + "/nullepart", false)
	if bool(r.get("ok", true)):
		return "le dossier absent devrait etre refuse"
	return ""

func test_correspondance_simple() -> String:
	_wipe()
	var chemin: String = _ecrire("a.gd", "var alpha: int = 1\nvar beta: int = 2\n")
	if chemin == "":
		return "ecriture de test impossible"
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "alpha", TMP, false)
	if not bool(r.get("ok", false)):
		return "la recherche devrait reussir"
	if int(r.get("total", 0)) != 1:
		return "une correspondance attendue"
	var res: Array = r.get("resultats", [])
	if res.size() != 1:
		return "un resultat attendu"
	var rd: Dictionary = res[0]
	if int(rd.get("ligne", 0)) != 1:
		return "ligne 1 attendue"
	return ""

func test_insensible_casse() -> String:
	_wipe()
	_ecrire("b.gd", "func MaFonction() -> void:\n\tpass\n")
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "mafonction", TMP, false)
	if int(r.get("total", 0)) != 1:
		return "la recherche insensible a la casse devrait trouver"
	return ""

func test_sensible_casse() -> String:
	_wipe()
	_ecrire("c.gd", "func MaFonction() -> void:\n\tpass\n")
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "mafonction", TMP, true)
	if int(r.get("total", 0)) != 0:
		return "la recherche sensible a la casse ne devrait pas trouver"
	return ""

func test_extension_ignoree() -> String:
	_wipe()
	_ecrire("d.png", "alpha alpha alpha\n")
	_ecrire("e.gd", "alpha\n")
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "alpha", TMP, false)
	if int(r.get("total", 0)) != 1:
		return "seul le .gd devrait etre scanne"
	return ""

func test_rapport() -> String:
	_wipe()
	_ecrire("f.gd", "zeta\nzeta\n")
	var g: RefCounted = _mod()
	var r: Dictionary = g.call("search", "zeta", TMP, false)
	var rep: String = str(g.call("report", r))
	if not rep.contains("2 correspondance"):
		return "le rapport devrait compter 2 correspondances"
	return ""

func _init() -> void:
	var echecs: Array = []
	for m in [:
		"test_motif_vide", "test_motif_invalide", "test_dossier_absent",
		"test_correspondance_simple", "test_insensible_casse",
		"test_sensible_casse", "test_extension_ignoree", "test_rapport"
	]:
		var r: String = call(m)
		if r != "":
			echecs.append(m + " : " + r)
	_rmpath(TMP)
	if echecs.is_empty():
		print("GREPKIT_TEST OK 8/8")
	else:
		for e in echecs:
			print("ECHEC " + e)
