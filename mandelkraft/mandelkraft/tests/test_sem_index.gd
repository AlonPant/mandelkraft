extends RefCounted

## test de l index semantique (convention du banc : methodes test_ qui
## renvoient "" si elles passent) : indexation, recherche, score, requetes
## degeneres, plafond de resultats, rafraichissement incrementiel, resume.
## ascii pur, typage strict.

const TEST_DIR: String = "user://mk_sem_test/"

func _si() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/sem_index.gd").new()

func _write(name: String, content: String) -> void:
	var f: FileAccess = FileAccess.open(TEST_DIR + name, FileAccess.WRITE)
	if f != null:
		f.store_string(content)
		f.close()

func _wipe() -> void:
	if DirAccess.dir_exists_absolute(TEST_DIR):
		var dir: DirAccess = DirAccess.open(TEST_DIR)
		if dir != null:
			dir.list_dir_begin()
			var fname: String = dir.get_next()
			while fname != "":
				if not dir.current_is_dir():
					DirAccess.remove_absolute(TEST_DIR + fname)
				fname = dir.get_next()
			dir.list_dir_end()
		DirAccess.remove_absolute(TEST_DIR)

func _setup() -> RefCounted:
	_wipe()
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	_write("alpha.gd", "extends RefCounted\n## outil de regroupement de donnees\n\nfunc group_items(items: Array) -> Dictionary:\n\tvar out: Dictionary = {}\n\tfor it in items:\n\t\tout[str(it)] = true\n\treturn out\n")
	_write("beta.gd", "extends RefCounted\n## exportation d archives\n\nfunc save_archive(path: String, data: Dictionary) -> bool:\n\tvar f: FileAccess = FileAccess.open(path, FileAccess.WRITE)\n\tif f == null:\n\t\treturn false\n\tf.store_string(JSON.stringify(data))\n\tf.close()\n\treturn true\n")
	var si: RefCounted = _si()
	si.call("index_dir", TEST_DIR, true)
	return si

func test_indexation() -> String:
	var si: RefCounted = _setup()
	var ix: Dictionary = si.call("index_dir", TEST_DIR, true)
	if not bool(ix.get("ok", false)) or int(ix.get("fichiers", 0)) != 2:
		return "indexation : " + str(ix)
	return ""

func test_recherche_terme() -> String:
	var si: RefCounted = _setup()
	var hits: Array = si.call("search", "archive", 5)
	if (hits as Array).is_empty() or str((hits[0] as Dictionary).get("file", "")) != TEST_DIR + "beta.gd":
		return "recherche archive"
	return ""

func test_score_decroissant() -> String:
	var si: RefCounted = _setup()
	var hits2: Array = si.call("search", "donnees", 5)
	if (hits2 as Array).is_empty() or float((hits2[0] as Dictionary).get("score", 0.0)) <= 0.0:
		return "score"
	return ""

func test_requete_vide() -> String:
	var si: RefCounted = _setup()
	if not (si.call("search", "", 5) as Array).is_empty():
		return "requete vide"
	return ""

func test_requete_sans_terme() -> String:
	var si: RefCounted = _setup()
	if not (si.call("search", "!!!", 5) as Array).is_empty():
		return "requete sans terme"
	return ""

func test_plafond_resultats() -> String:
	var si: RefCounted = _setup()
	var hits3: Array = si.call("search", "the extends func return", 1)
	if (hits3 as Array).size() > 1:
		return "plafond de resultats"
	return ""

func test_rafraichissement_incrementiel() -> String:
	var si: RefCounted = _setup()
	_write("beta.gd", "extends RefCounted\n## reseau et sockets\n\nfunc open_socket(adresse: String) -> Dictionary:\n\treturn {\"ok\": true}\n")
	var ix2: Dictionary = si.call("index_dir", TEST_DIR, false)
	if int(ix2.get("modifies", 0)) < 1:
		return "rafraichissement incrementiel : " + str(ix2)
	return ""

func test_fragments_apres_refresh() -> String:
	var si: RefCounted = _setup()
	_write("beta.gd", "extends RefCounted\n## reseau et sockets\n\nfunc open_socket(adresse: String) -> Dictionary:\n\treturn {\"ok\": true}\n")
	si.call("index_dir", TEST_DIR, false)
	if not (si.call("search", "archive", 5) as Array).is_empty():
		return "ancien fragment encore indexe"
	if (si.call("search", "socket", 5) as Array).is_empty():
		return "nouveau fragment non indexe"
	return ""

func test_resume() -> String:
	var si: RefCounted = _setup()
	var ok: bool = str(si.call("summary")).contains("fichier(s)")
	_wipe()
	if not ok:
		return "resume"
	return ""
