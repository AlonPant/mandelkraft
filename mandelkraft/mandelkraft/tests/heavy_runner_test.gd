extends RefCounted
## tests de HeavyRunner, LazyCache et ObjectPool : singleton partage,
## repli synchrone, delegation au pool et resultats, pool absent, plafond
## de resultats, stats, diff_job, cache de chargement, pool d objets.
## aucun reseau.

class AgentThreadPool:
	extends RefCounted

	var completed: Array = []
	var _jobs: Array = []
	var _ids: int = 0
	var _lock: Mutex = Mutex.new()

	func submit(callable: Callable, tag: String) -> int:
		_lock.lock()
		_ids += 1
		var identifiant: int = _ids
		_lock.unlock()
		var t: Thread = Thread.new()
		t.start(_travaille.bind({"id": identifiant, "tag": tag, "callable": callable}))
		_jobs.append(t)
		return identifiant

	func _travaille(donnees: Dictionary) -> void:
		var sortie: Variant = (donnees["callable"] as Callable).call()
		_lock.lock()
		completed.append({"id": donnees["id"], "tag": donnees["tag"], "result": sortie})
		_lock.unlock()

	func poll() -> int:
		_lock.lock()
		var n: int = completed.size()
		_lock.unlock()
		return n

	func clear_completed() -> void:
		_lock.lock()
		completed.clear()
		_lock.unlock()
		_join_finis()

	func has_pending() -> bool:
		return not _jobs.is_empty()

	func wait_all(timeout_ms: int = 10000) -> void:
		var limite: int = Time.get_ticks_msec() + timeout_ms
		while Time.get_ticks_msec() < limite:
			_join_finis()
			if _jobs.is_empty():
				break
			OS.delay_msec(10)
		_join_finis()

	func _join_finis() -> void:
		var restants: Array = []
		for t in _jobs:
			var th: Thread = t as Thread
			if th.is_alive():
				restants.append(th)
			else:
				th.wait_to_finish()
		_jobs = restants

const TMP_DIR: String = "user://mk_heavykit_test"

func _rmpath(chemin: String) -> void:
	var d: DirAccess = DirAccess.open(chemin)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		var cible: String = chemin.path_join(nom)
		if d.current_is_dir():
			_rmpath(cible)
		else:
			DirAccess.remove_absolute(cible)
		nom = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP_DIR)
	DirAccess.make_dir_recursive_absolute(TMP_DIR)

func _ecrire(chemin: String, contenu: String) -> void:
	DirAccess.make_dir_recursive_absolute(chemin.get_base_dir())
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(contenu)
	f.close()

func _addition(a: int, b: int) -> int:
	return a + b

func _factory_dict() -> Dictionary:
	return {"v": 1}

func _reset_dict(o: Dictionary) -> void:
	o["v"] = 0

func test_singleton_partage() -> String:
	var s1: HeavyRunner = HeavyRunner.shared()
	var s2: HeavyRunner = HeavyRunner.shared()
	if s1 != s2:
		return "shared() devrait renvoyer la meme instance"
	return ""

func test_repli_synchrone() -> String:
	var hr: HeavyRunner = HeavyRunner.new()
	var r: Variant = hr.run_now(Callable(self, "_addition").bind(20, 22))
	if int(r) != 42:
		return "run_now devrait calculer immediatement"
	if not str(hr.stats()).contains("1 repli"):
		return "les stats devraient compter le repli synchrone"
	return ""

func test_delegation_pool() -> String:
	var hr: HeavyRunner = HeavyRunner.new()
	var pool: AgentThreadPool = AgentThreadPool.new()
	hr.pool = pool
	var job: int = hr.run("test_add", Callable(self, "_addition").bind(1, 2))
	if job <= 0:
		return "la soumission devrait renvoyer un identifiant positif"
	pool.wait_all(8000)
	hr.poll()
	var res: Array = hr.results()
	if res.size() != 1:
		return "un resultat attendu"
	var e: Dictionary = res[0] as Dictionary
	if int(e.get("result", 0)) != 3:
		return "le resultat devrait valoir 3"
	var pris: Array = hr.take_results()
	if pris.size() != 1 or hr.results().size() != 0:
		return "take_results devrait vider les resultats"
	return ""

func test_pool_absent() -> String:
	var hr: HeavyRunner = HeavyRunner.new()
	var job: int = hr.run("test_sans_pool", Callable(self, "_addition").bind(1, 1))
	if job != -1:
		return "sans pool, run devrait renvoyer -1"
	if hr.poll() != 0:
		return "sans pool, poll devrait renvoyer 0"
	if hr.has_pending():
		return "sans pool, aucun travail ne devrait etre en attente"
	return ""

func test_plafond_resultats() -> String:
	var hr: HeavyRunner = HeavyRunner.new()
	var pool: AgentThreadPool = AgentThreadPool.new()
	hr.pool = pool
	for i: int in range(70):
		hr.run("plafond", Callable(self, "_addition").bind(i, 0))
	pool.wait_all(20000)
	hr.poll()
	if hr.results().size() != 64:
		return "le plafond de 64 resultats devrait tenir"
	var e: Dictionary = hr.results()[0] as Dictionary
	if int(e.get("result", -1)) != 6:
		return "les plus anciens resultats devraient partir d abord (6 attendu)"
	return ""

func test_stats() -> String:
	var hr: HeavyRunner = HeavyRunner.new()
	var pool: AgentThreadPool = AgentThreadPool.new()
	hr.pool = pool
	hr.run("stats", Callable(self, "_addition").bind(1, 1))
	pool.wait_all(8000)
	hr.poll()
	var txt: String = str(hr.stats())
	if not txt.contains("1 soumission"):
		return "les stats devraient compter les soumissions"
	if not txt.contains("1 resultat"):
		return "les stats devraient compter les resultats"
	return ""

func test_diff_job() -> String:
	_wipe()
	var chemin_moteur: String = "res://addons/mandelkrafter/ai/tools/diff_engine.gd"
	if not ResourceLoader.exists(chemin_moteur):
		return ""
	_ecrire(TMP_DIR + "/a.txt", "ligne un\nligne deux\n")
	_ecrire(TMP_DIR + "/b.txt", "ligne un\nligne trois\n")
	var hr: HeavyRunner = HeavyRunner.new()
	var pool: AgentThreadPool = AgentThreadPool.new()
	hr.pool = pool
	var job: int = hr.diff_job(TMP_DIR + "/a.txt", TMP_DIR + "/b.txt", "test_diff")
	if job <= 0:
		return "diff_job devrait soumettre un travail"
	pool.wait_all(8000)
	hr.poll()
	var res: Array = hr.results()
	if res.size() != 1:
		return "un resultat de diff attendu"
	var e: Dictionary = res[0] as Dictionary
	var d: Dictionary = e.get("result", {}) as Dictionary
	if int(d.get("ajouts", -1)) != 1 or int(d.get("suppressions", -1)) != 1:
		return "le diff devrait compter 1 ajout et 1 suppression"
	_wipe()
	return ""

func test_lazy_cache() -> String:
	var c: LazyCache = LazyCache.new()
	var chemin: String = "res://addons/mandelkrafter/ai/tools/heavy_runner.gd"
	var r1: Resource = c.load_res(chemin)
	if r1 == null:
		return "le script devrait se charger"
	var r2: Resource = c.load_res(chemin)
	if r2 != r1:
		return "le cache devrait renvoyer la MEME ressource"
	if not str(c.stats()).contains("1 reutilisation"):
		return "les stats devraient compter la reutilisation"
	if c.load_res("res://inexistant.gd") != null:
		return "un chemin absent devrait renvoyer null"
	if c.count() != 1:
		return "un echec de chargement ne devrait pas etre memorise"
	return ""

func test_object_pool() -> String:
	var p: ObjectPool = ObjectPool.new()
	p.factory = Callable(self, "_factory_dict")
	var o1: Variant = p.acquire()
	if o1 == null:
		return "la factory devrait produire un objet"
	if int(p.created) != 1 or int(p.reused) != 0:
		return "le premier acquire devrait creer"
	p.release(o1)
	var o2: Variant = p.acquire()
	if int(p.reused) != 1:
		return "le second acquire devrait reutiliser l objet libere"
	if int(p.inactives()) != 0:
		return "l objet reutilise devrait sortir des inactifs"
	return ""

func test_object_pool_reset_et_plafond() -> String:
	_wipe()
	var p: ObjectPool = ObjectPool.new()
	p.plafond_inactives = 2
	p.factory = Callable(self, "_factory_dict")
	p.reset_fn = Callable(self, "_reset_dict")
	var a: Variant = p.acquire()
	var b: Variant = p.acquire()
	var c: Variant = p.acquire()
	p.release(a)
	p.release(b)
	p.release(c)
	if int(p.inactives()) != 2:
		return "le plafond d inactives devrait tenir a 2"
	var d: Dictionary = p.acquire() as Dictionary
	if int(d.get("v", -1)) != 0:
		return "le reset devrait remettre l objet a zero a la liberation"
	_wipe()
	return ""
