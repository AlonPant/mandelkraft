extends RefCounted
## tests de TimeTracker : start/stop, total par tache, rotation, taches
## triees, tache vide refusee, redemarrage implicite, persistance,
## fichier corrompu. horloge injectee pour des durees deterministes.

const TMP: String = "user://mk_timetrackkit_test/timetrack.json"

var heure: int = 1000

func _horloge() -> int:
	heure += 10
	return heure

func _fresh() -> RefCounted:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_timetrackkit_test"):
		d.dir_remove("mk_timetrackkit_test")
	DirAccess.make_dir_recursive_absolute("user://mk_timetrackkit_test")
	heure = 1000
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/time_tracker.gd")
	g.reload()
	var r: RefCounted = g.new()
	r.set("chemin_fichier", TMP)
	r.set("horloge", Callable(self, "_horloge"))
	return r

func _clean() -> void:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_timetrackkit_test"):
		d.dir_remove("mk_timetrackkit_test")

func test_start_stop() -> String:
	var t: RefCounted = _fresh()
	if not bool(t.call("start", "code")):
		return "start devrait reussir"
	var s: Dictionary = t.call("stop")
	if s.is_empty() or int(s.get("fin", 0)) - int(s.get("debut", 0)) != 10:
		return "la session devrait durer 10 s (horloge injectee) : " + str(s)
	_clean()
	return ""

func test_stop_sans_start() -> String:
	var t: RefCounted = _fresh()
	if not t.call("stop").is_empty():
		return "stop sans start devrait rendre une session vide"
	_clean()
	return ""

func test_total_par_tache() -> String:
	var t: RefCounted = _fresh()
	t.call("start", "code")
	t.call("stop")
	t.call("start", "code")
	t.call("stop")
	t.call("start", "tests")
	t.call("stop")
	if int(t.call("total", "code")) != 20:
		return "le total de code devrait valoir 20 s : " + str(t.call("total", "code"))
	if int(t.call("total", "tests")) != 10:
		return "le total de tests devrait valoir 10 s"
	_clean()
	return ""

func test_taches_triees() -> String:
	var t: RefCounted = _fresh()
	t.call("start", "zeta")
	t.call("stop")
	t.call("start", "alpha")
	t.call("stop")
	var noms: Array = t.call("tasks")
	if noms.size() != 2 or str(noms[0]) != "alpha":
		return "les taches devraient etre triees : " + str(noms)
	_clean()
	return ""

func test_tache_invalide() -> String:
	var t: RefCounted = _fresh()
	if bool(t.call("start", "  ")):
		return "une tache vide devrait etre refusee"
	if bool(t.call("start", "x".repeat(65))):
		return "une tache de plus de 64 caracteres devrait etre refusee"
	_clean()
	return ""

func test_redemarrage_implicite() -> String:
	var t: RefCounted = _fresh()
	t.call("start", "a")
	t.call("start", "b")
	if int(t.call("count")) != 1:
		return "redemarrer devrait clore la session precedente"
	if not t.call("active").is_empty():
		return "la session active devrait etre b"
	_clean()
	return ""

func test_persistance() -> String:
	var t: RefCounted = _fresh()
	t.call("start", "code")
	t.call("stop")
	if not bool(t.call("save_store")):
		return "la sauvegarde devrait reussir"
	var t2: RefCounted = _fresh()
	t2.call("load_store")
	if int(t2.call("count")) != 1:
		return "le rechargement devrait retrouver la session"
	if int(t2.call("total", "code")) != 10:
		return "le total recharge devrait valoir 10 s"
	_clean()
	return ""

func test_corrompu_vide() -> String:
	var d: DirAccess = DirAccess.open("user://")
	if d != null and d.dir_exists("mk_timetrackkit_test"):
		d.dir_remove("mk_timetrackkit_test")
	DirAccess.make_dir_recursive_absolute("user://mk_timetrackkit_test")
	var f: FileAccess = FileAccess.open(TMP, FileAccess.WRITE)
	f.store_string("sessions pas du json ]")
	f.close()
	var g: GDScript = GDScript.new()
	g.source_code = FileAccess.get_file_as_string("res://addons/mandelkrafter/ai/core/time_tracker.gd")
	g.reload()
	var t: RefCounted = g.new()
	t.set("chemin_fichier", TMP)
	t.call("load_store")
	if int(t.call("count")) != 0:
		return "un fichier corrompu devrait donner un etat vide"
	_clean()
	return ""
