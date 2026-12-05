class_name Scheduler
extends RefCounted

## ordonnanceur de taches de l IDE : file de taches nommees avec priorite
## (basse / normale / haute) et budget de temps conseille. dispatch par
## poll() sur le fil principal : au plus MAX_ACTIFS taches deleguees au
## pool de threads partage (HeavyRunner du monolithe heavykit) ou executees
## en repli synchrone explicite (force_sync, usage test ou pool absent).
## JAMAIS de load dans un thread : le callable est construit par l appelant
## AVANT la soumission. resultats horodates (duree reelle, budget depasse
## ou non). plafond 64 taches, tag unique, annulation en file.
## typage strict, ascii.

const MAX_TACHES: int = 64
const MAX_DONE: int = 64
const MAX_ACTIFS: int = 2
const BUDGET_MIN: int = 100
const BUDGET_MAX: int = 60000
const PRIORITES: Array = ["basse", "normale", "haute"]
const PRIO_RANG: Dictionary = {"basse": 0, "normale": 1, "haute": 2}

## force_sync : vrai = jamais de pool (repli synchrone force, usage test).
var force_sync: bool = false
## pool injectable (test) : sinon HeavyRunner partage si present.
var pool: Object = null
var _queue: Array = []
var _pending: Dictionary = {}
var _done: Array = []
var _depasses: int = 0

func submit(tag: String, callable: Callable, priorite: String = "normale", budget_ms: int = 5000) -> Dictionary:
	## met une tache en file (triee par priorite, ordre d arrivee conserve
	## a priorite egale). rend {ok, budget} ou {ok: false, error}.
	var out: Dictionary = {"ok": false, "error": "", "budget": 0}
	var t: String = tag.strip_edges()
	if t == "":
		out["error"] = "tag manquant"
		return out
	if not callable.is_valid():
		out["error"] = "callable invalide"
		return out
	if not PRIORITES.has(priorite):
		out["error"] = "priorite inconnue : " + priorite
		return out
	if _queue.size() + _pending.size() >= MAX_TACHES:
		out["error"] = "file pleine (64 taches)"
		return out
	var budget: int = clampi(budget_ms, BUDGET_MIN, BUDGET_MAX)
	var rang: int = int(PRIO_RANG.get(priorite, 1))
	var pos: int = _queue.size()
	var i: int = 0
	while i < _queue.size():
		var e: Dictionary = _queue[i]
		if int(PRIO_RANG.get(str(e.get("prio", "normale")), 1)) < rang:
			pos = i
			break
		i += 1
	_queue.insert(pos, {"tag": t, "callable": callable, "prio": priorite, "budget": budget})
	out["ok"] = true
	out["budget"] = budget
	return out

func poll() -> int:
	## fil principal uniquement : recolte les resultats du pool termines,
	## puis dispatche la file (au plus MAX_ACTIFS taches actives).
	_recolte()
	while _pending.size() < MAX_ACTIFS and _queue.size() > 0:
		var e: Dictionary = _queue.pop_at(0)
		_lance(e)
	return _done.size()

func cancel(tag: String) -> bool:
	## annule une tache encore en file (faux si deja lancee ou inconnue).
	var i: int = 0
	while i < _queue.size():
		var e: Dictionary = _queue[i]
		if str(e.get("tag", "")) == tag:
			_queue.remove_at(i)
			return true
		i += 1
	return false

func queue_tags() -> PackedStringArray:
	## tags de la file, dans l ordre de dispatch prevu.
	var out: PackedStringArray = PackedStringArray()
	for e in _queue:
		out.append(str((e as Dictionary).get("tag", "")))
	return out

func queue_count() -> int:
	return _queue.size()

func pending_count() -> int:
	return _pending.size()

func done_count() -> int:
	return _done.size()

func depassements() -> int:
	return _depasses

func take_results() -> Array:
	## rend les resultats prets et vide la file.
	var out: Array = _done
	var vide: Array = []
	_done = vide
	return out

func stats() -> Dictionary:
	return {"file": _queue.size(), "actives": _pending.size(), "resultats": _done.size(), "depassements": _depasses}

func _resolve_pool() -> Object:
	if pool != null:
		return pool
	var hr_path: String = "res://addons/mandelkrafter/ai/core/heavy_runner.gd"
	if ResourceLoader.exists(hr_path):
		return load(hr_path).call("shared")
	return null

func _recolte() -> void:
	var p: Object = _resolve_pool()
	if force_sync or p == null:
		return
	p.call("poll")
	var results: Dictionary = p.call("results")
	for cle in results.keys():
		var tag: String = str(cle)
		if not tag.begins_with("sched_"):
			continue
		tag = tag.trim_prefix("sched_")
		if not _pending.has(tag):
			continue
		var e: Dictionary = _pending[tag]
		_pending.erase(tag)
		_ajoute_resultat(tag, results[cle], int(e.get("budget", BUDGET_MIN)), Time.get_ticks_msec() - int(e.get("debut", 0)))

func _lance(e: Dictionary) -> void:
	var tag: String = str(e.get("tag", ""))
	var callable: Callable = e.get("callable", Callable())
	var budget: int = int(e.get("budget", BUDGET_MIN))
	var p: Object = _resolve_pool()
	if not force_sync and p != null:
		var job: int = int(p.call("run", "sched_" + tag, callable))
		if job >= 0:
			_pending[tag] = {"job": job, "budget": budget, "debut": Time.get_ticks_msec()}
			return
	# repli synchrone explicite : pool absent, plein ou force_sync.
	var debut: int = Time.get_ticks_msec()
	var res: Variant = callable.call()
	_ajoute_resultat(tag, res, budget, Time.get_ticks_msec() - debut)

func _ajoute_resultat(tag: String, res: Variant, budget: int, duree: int) -> void:
	var depasse: bool = duree > budget
	if depasse:
		_depasses += 1
	if typeof(res) == TYPE_DICTIONARY and (res as Dictionary).has("error"):
		_done.append({"tag": tag, "ok": false, "error": str((res as Dictionary).get("error", "")), "duree_ms": duree, "budget_depasse": depasse})
	else:
		_done.append({"tag": tag, "ok": true, "resultat": res, "duree_ms": duree, "budget_depasse": depasse})
	while _done.size() > MAX_DONE:
		_done.remove_at(0)
