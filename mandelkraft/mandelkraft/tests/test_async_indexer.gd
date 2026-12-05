extends RefCounted

## tests des indexations asynchrones : soumission au pool de threads
## (wait_all reserve aux tests headless), travail pur, latest, repli
## synchrone, pool absent. ascii pur.

const TEST_DIR: String = "user://mk_async_test/"

func _make() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/tools/async_indexer.gd").new()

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

func _write(name: String, content: String) -> void:
	var f: FileAccess = FileAccess.open(TEST_DIR + name, FileAccess.WRITE)
	if f != null:
		f.store_string(content)
		f.close()

func test_index_sem() -> String:
	_wipe()
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	_write("un.gd", "extends RefCounted\n## memoire et souvenirs\nfunc recall() -> String:\n\treturn \"souvenir\"\n")
	_write("deux.gd", "extends RefCounted\n## reseau et sockets\nfunc ping() -> bool:\n\treturn true\n")
	var ax: RefCounted = _make()
	var job: int = int(ax.call("index_sem", TEST_DIR, true))
	if job < 1:
		return "la soumission devrait renvoyer un identifiant"
	var runner: Object = ax.get("runner")
	if runner == null:
		return "le runner partage devrait etre present"
	runner.call("wait_all")
	ax.call("poll")
	var last: Dictionary = ax.call("latest", "sem_index")
	if not bool(last.get("trouve", false)):
		return "le resultat sem_index devrait etre disponible"
	var r: Dictionary = last.get("result", {})
	if not bool(r.get("ok", false)) or int(r.get("fichiers", 0)) != 2:
		return "l indexation devrait couvrir 2 fichiers : " + str(r)
	_wipe()
	return ""

func test_scan_job() -> String:
	_wipe()
	DirAccess.make_dir_recursive_absolute(TEST_DIR)
	_write("un.gd", "ligne un\nligne deux\nligne trois\n")
	_write("deux.gd", "ligne un\nligne deux\n")
	var ax: RefCounted = _make()
	var job: int = int(ax.call("scan_job", TEST_DIR))
	if job < 1:
		return "la soumission devrait renvoyer un identifiant"
	var runner: Object = ax.get("runner")
	runner.call("wait_all")
	ax.call("poll")
	var last: Dictionary = ax.call("latest", "scan_volume")
	var r: Dictionary = last.get("result", {})
	if int(r.get("fichiers", 0)) != 2 or int(r.get("lignes", 0)) != 5:
		return "l audit devrait compter 2 fichiers et 5 lignes : " + str(r)
	_wipe()
	return ""

func test_latest_absent() -> String:
	var ax: RefCounted = _make()
	var last: Dictionary = ax.call("latest", "tag_inconnu_zzz")
	if bool(last.get("trouve", true)):
		return "un tag inconnu ne devrait rien trouver"
	return ""

func test_travail_pur() -> String:
	## le travail de thread est pur : appel direct, sans pool.
	var ax: RefCounted = _make()
	var r: Dictionary = ax.call("_scan_work", "res://")
	if int(r.get("fichiers", 0)) < 1:
		return "l audit du projet devrait trouver des scripts"
	return ""

func test_repli_synchrone() -> String:
	var ax: RefCounted = _make()
	var v: Variant = ax.call("run_now", Callable(self, "_double").bind(21))
	if int(v) != 42:
		return "run_now devrait executer le travail en synchrone"
	return ""

func test_pool_absent() -> String:
	var ax: RefCounted = _make()
	ax.set("runner", null)
	if int(ax.call("index_sem", "res://", false)) != -1:
		return "sans pool, la soumission devrait renvoyer -1"
	if int(ax.call("scan_job", "res://")) != -1:
		return "sans pool, le scan devrait renvoyer -1"
	if int(ax.call("poll")) != 0:
		return "sans pool, poll devrait renvoyer 0"
	if bool(ax.call("has_pending")):
		return "sans pool, aucun travail ne devrait etre en attente"
	return ""

func _double(v: int) -> int:
	return v * 2
