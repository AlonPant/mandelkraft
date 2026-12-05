extends RefCounted
## tests de LiveLog : tail sur fichier absent, extrait des dernieres
## lignes, filtrage des erreurs, sources sans journal. aucun reseau.

const TMP_DIR: String = "user://tmp_live_log_test/"

func _clean() -> void:
	DirAccess.remove_absolute(TMP_DIR + "journal.txt")
	DirAccess.remove_absolute(TMP_DIR)

func _write_journal(lines: int) -> String:
	DirAccess.make_dir_recursive_absolute(TMP_DIR)
	var path: String = TMP_DIR + "journal.txt"
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	var i: int = 0
	while i < lines:
		f.store_string("ligne " + str(i) + "\n")
		i += 1
	f.close()
	return path

func test_tail_fichier_absent() -> String:
	_clean()
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/live_log.gd").new()
	var r: Dictionary = m.call("tail", TMP_DIR + "absent.txt", 10)
	_clean()
	if bool(r.get("ok", true)):
		return "un journal absent devrait echouer"
	if not str(r.get("error", "")).contains("introuvable"):
		return "l erreur devrait mentionner le journal introuvable"
	return ""

func test_tail_extrait() -> String:
	_clean()
	var path: String = _write_journal(30)
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/live_log.gd").new()
	var r: Dictionary = m.call("tail", path, 10)
	_clean()
	if not bool(r.get("ok", false)):
		return "tail attendu ok : " + str(r.get("error", ""))
	var text: String = str(r.get("text", ""))
	if not text.contains("ligne 29"):
		return "la derniere ligne devrait etre presente"
	if text.contains("ligne 5\n"):
		return "les vieilles lignes ne devraient pas etre dans l extrait"
	return ""

func test_filtrage_erreurs() -> String:
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/live_log.gd").new()
	var texte: String = "INFO: demarrage\nERROR: parse impossible\nligne banale\nECHEC test x\n"
	var r: String = m.call("errors_of", texte)
	if not r.contains("ERROR") or not r.contains("ECHEC"):
		return "les lignes d erreur devraient etre conservees"
	if r.contains("banale") or r.contains("demarrage"):
		return "les lignes normales devraient etre filtrees"
	return ""

func test_sources_vides() -> String:
	_clean()
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/live_log.gd").new()
	m.set("sources", {"essai": TMP_DIR + "absent.txt"})
	var r: Dictionary = m.call("read_sources", true)
	_clean()
	if not bool(r.get("ok", false)):
		return "read_sources sans journal devrait rester ok"
	if not ((r.get("parts", {}) as Dictionary).has("info")):
		return "une info devrait signaler l absence de journal"
	return ""
