extends RefCounted
## tests de TaskBoard : aller-retour disque, coche/decoche, ajout,
## resume. aucun reseau, aucun autoload.

const TMP_BOARD: String = "user://tmp_task_board_test.json"

func _fresh() -> RefCounted:
	var tb: RefCounted = load("res://addons/mandelkrafter/ai/core/task_board.gd").new()
	tb.set("board_path", TMP_BOARD)
	return tb

func _clean() -> void:
	DirAccess.remove_absolute(TMP_BOARD)

func test_set_et_liste() -> String:
	_clean()
	var tb: RefCounted = _fresh()
	var r: Dictionary = tb.call("set_plan", "construire l editeur", ["creer l onglet", "brancher les signaux", "ecrire les tests"])
	if not bool(r.get("ok", false)):
		_clean()
		return "set_plan attendu ok : " + str(r.get("error", ""))
	var tb2: RefCounted = _fresh()
	var l: Dictionary = tb2.call("list_tasks")
	_clean()
	if str(l.get("objectif", "")) != "construire l editeur":
		return "objectif attendu apres relecture"
	var tches: Array = l.get("taches", [])
	if tches.size() != 3:
		return "3 taches attendues, obtenu : " + str(tches.size())
	if bool(tches[0].get("fait", true)):
		return "les taches nouvelles devraient etre non faites"
	return ""

func test_coche_et_decoche() -> String:
	_clean()
	var tb: RefCounted = _fresh()
	tb.call("set_plan", "objectif", ["a", "b"])
	var d: Dictionary = tb.call("set_done", 2, true)
	if not bool(d.get("ok", false)):
		_clean()
		return "set_done attendu ok : " + str(d.get("error", ""))
	var bad: Dictionary = tb.call("set_done", 9, true)
	if bool(bad.get("ok", false)):
		_clean()
		return "un index hors limites devrait etre refuse"
	var l: Dictionary = tb.call("list_tasks")
	var tches: Array = l.get("taches", [])
	_clean()
	if not bool(tches[1].get("fait", false)):
		return "la tache 2 devrait etre cochee"
	return ""

func test_ajout_et_purge() -> String:
	_clean()
	var tb: RefCounted = _fresh()
	tb.call("set_plan", "objectif", ["a"])
	tb.call("add_task", "b")
	tb.call("set_done", 1, true)
	var p: Dictionary = tb.call("remove_done")
	if int(p.get("retirees", 0)) != 1:
		_clean()
		return "1 tache terminee devrait etre retiree"
	var l: Dictionary = tb.call("list_tasks")
	var tches: Array = l.get("taches", [])
	_clean()
	if tches.size() != 1 or str(tches[0].get("texte", "")) != "b":
		return "seule la tache b devrait rester"
	return ""

func test_resume() -> String:
	_clean()
	var tb: RefCounted = _fresh()
	var vide: String = tb.call("summary")
	if not vide.contains("(aucun objectif)"):
		_clean()
		return "un plan vide devrait afficher aucun objectif : " + vide
	tb.call("set_plan", "mission test", ["a", "b", "c"])
	tb.call("set_done", 1, true)
	var s: String = tb.call("summary")
	_clean()
	if not s.contains("mission test") or not s.contains("1/3"):
		return "resume attendu mission test - 1/3, obtenu : " + s
	return ""
