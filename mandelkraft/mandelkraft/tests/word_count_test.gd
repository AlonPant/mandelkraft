extends RefCounted
## tests de WordCount : comptage simple, lignes, uniques, top mots,
## fichier absent, fichier lu, texte vide, plafond report.

const TMP: String = "user://mk_wordcountkit_test/texte.txt"

func _fresh() -> RefCounted:
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/tools/word_count.gd").replace("class_name WordCount\n", "")
	g.reload()
	return g.new()

func _clean() -> void:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_wordcountkit_test"):
		d.dir_remove("mk_wordcountkit_test")

func test_comptage_simple() -> String:
	var w: RefCounted = _fresh()
	var r: Dictionary = w.call("count_texte", "bonjour le monde")
	if not bool(r.get("ok", false)) or int(r.get("mots", 0)) != 3:
		return "3 mots attendus : " + str(r)
	return ""

func test_lignes() -> String:
	var w: RefCounted = _fresh()
	var r: Dictionary = w.call("count_texte", "ligne un\nligne deux\nligne trois")
	if int(r.get("lignes", 0)) != 3:
		return "3 lignes attendues : " + str(r)
	return ""

func test_uniques() -> String:
	var w: RefCounted = _fresh()
	var r: Dictionary = w.call("count_texte", "le chat le chien le chat")
	if int(r.get("mots", 0)) != 6 or int(r.get("uniques", 0)) != 3:
		return "6 mots et 3 uniques attendus : " + str(r)
	return ""

func test_top_mots() -> String:
	var w: RefCounted = _fresh()
	var r: Dictionary = w.call("count_texte", "le chat le chien le chat")
	var top: Array = w.call("top_mots", r, 2)
	if top.size() != 2:
		return "top de 2 attendu"
	var premier: Dictionary = top[0]
	if str(premier.get("mot", "")) != "le" or int(premier.get("n", 0)) != 3:
		return "le mot le plus frequent devrait etre le (x3) : " + str(premier)
	return ""

func test_texte_vide() -> String:
	var w: RefCounted = _fresh()
	var r: Dictionary = w.call("count_texte", "")
	if not bool(r.get("ok", false)) or int(r.get("mots", 0)) != 0 or int(r.get("lignes", 0)) != 0:
		return "un texte vide devrait donner zero partout : " + str(r)
	return ""

func test_fichier() -> String:
	_clean()
	DirAccess.make_dir_recursive_absolute("user://mk_wordcountkit_test")
	var f: FileAccess = FileAccess.open(TMP, FileAccess.WRITE)
	f.store_string("alpha beta\nalpha")
	f.close()
	var w: RefCounted = _fresh()
	var r: Dictionary = w.call("count_fichier", TMP)
	if not bool(r.get("ok", false)) or int(r.get("mots", 0)) != 3 or int(r.get("lignes", 0)) != 2:
		return "le fichier devrait compter 3 mots sur 2 lignes : " + str(r)
	_clean()
	return ""

func test_fichier_absent() -> String:
	var w: RefCounted = _fresh()
	var r: Dictionary = w.call("count_fichier", "user://mk_wordcountkit_test/absent.txt")
	if bool(r.get("ok", false)):
		return "un fichier absent devrait echouer"
	if not str(r.get("error", "")).contains("absent"):
		return "l erreur devrait expliquer l absence : " + str(r)
	return ""

func test_report() -> String:
	var w: RefCounted = _fresh()
	var rep: String = str(w.call("report", {"ok": false, "error": "test"}))
	if not rep.contains("ERREUR"):
		return "le report d erreur devrait expliquer"
	var r: Dictionary = w.call("count_texte", "un deux trois")
	if not str(w.call("report", r)).contains("3 mots"):
		return "le report devrait citer le nombre de mots : " + str(w.call("report", r))
	return ""

