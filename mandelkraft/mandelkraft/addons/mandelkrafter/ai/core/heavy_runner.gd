class_name HeavyRunner
extends RefCounted
## HeavyRunner : instance unique partagee (static shared) autour du pool de
## threads du multiagent. l interface et les TOOLs voient le MEME pool.
## run delegue au pool (jamais de load dans un thread : charger les scripts
## sur le fil appelant AVANT la soumission), run_now est le repli synchrone
## explicite, poll recupere les resultats sur le fil principal. wait_all
## est bloquant : reserve aux tests headless.

const PLAFOND_RESULTATS: int = 64

static var _shared: HeavyRunner = null

var pool: RefCounted = null
var _results: Array = []
var _soumissions: int = 0
var _syncronnes: int = 0

static func shared() -> HeavyRunner:
	if _shared == null:
		_shared = HeavyRunner.new()
	return _shared

func run(tag: String, callable: Callable) -> int:
	if pool == null:
		return -1
	_soumissions += 1
	return int(pool.call("submit", callable, tag))

func run_now(callable: Callable) -> Variant:
	_syncronnes += 1
	return callable.call()

func poll() -> int:
	if pool == null:
		return 0
	var n: int = int(pool.call("poll"))
	var done: Array = pool.get("completed") as Array
	for e in done:
		var entry: Dictionary = e
		_results.append(entry)
	if done.size() > 0:
		pool.call("clear_completed")
	while _results.size() > PLAFOND_RESULTATS:
		_results.pop_at(0)
	return n

func results() -> Array:
	return _results.duplicate()

func take_results() -> Array:
	var sorties: Array = _results.duplicate()
	_results.clear()
	return sorties

func has_pending() -> bool:
	if pool == null:
		return false
	return bool(pool.call("has_pending"))

func wait_all(timeout_ms: int = 10000) -> void:
	## bloquant : tests headless uniquement.
	if pool == null:
		return
	pool.call("wait_all", timeout_ms)
	poll()

func diff_job(chemin_a: String, chemin_b: String, tag: String = "diff") -> int:
	## lit les deux fichiers et charge le script DiffEngine sur le fil
	## appelant, PUIS soumet le calcul dans le thread. -1 si pool ou
	## module absent.
	if pool == null:
		return -1
	var fa: FileAccess = FileAccess.open(chemin_a, FileAccess.READ)
	if fa == null:
		return -1
	var texte_a: String = fa.get_as_text()
	fa.close()
	var fb: FileAccess = FileAccess.open(chemin_b, FileAccess.READ)
	if fb == null:
		return -1
	var texte_b: String = fb.get_as_text()
	fb.close()
	var cache: LazyCache = LazyCache.new()
	var moteur: GDScript = cache.load_res("res://addons/mandelkrafter/ai/tools/diff_engine.gd") as GDScript
	if moteur == null:
		return -1
	return run(tag, Callable(self, "_calc_diff").bind(moteur, texte_a, texte_b))

func _calc_diff(moteur: GDScript, texte_a: String, texte_b: String) -> Dictionary:
	var m: RefCounted = moteur.new()
	var res: Dictionary = m.call("stats", texte_a, texte_b)
	return res

func stats() -> String:
	return str(_soumissions) + " soumission(s) au pool, " + str(_syncronnes) + " repli(s) synchrone(s), " + str(_results.size()) + " resultat(s) en attente"
