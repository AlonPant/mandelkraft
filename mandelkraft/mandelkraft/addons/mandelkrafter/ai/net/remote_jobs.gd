class_name RemoteJobs
extends RefCounted

## courtier de taches lourdes distantes pour le hub ENet : un client
## authentifie soumet une tache (script res:// + methode), le serveur la
## delegue au pool de threads partage (HeavyRunner) ou l execute en repli
## synchrone explicite. JAMAIS de load dans un thread : le script est
## charge par l appelant AVANT la soumission. les resultats prets sont
## recuperes sur le fil principal (poll + take_results) puis renvoyes au
## demandeur. plafond 64 taches en attente, tag unique.

const MAX_PENDING: int = 64

## force_sync : vrai = jamais de pool (repli synchrone force, usage test).
var force_sync: bool = false
var _pending: Dictionary = {}
var _done: Array = []

func submit(tag: String, callable: Callable, dest: int = 0) -> Dictionary:
	## soumet une tache : pool de threads partage si present, repli
	## synchrone sinon. rend {ok, mode, job} ou {ok: false, error}.
	var t: String = tag.strip_edges()
	if t == "":
		return {"ok": false, "error": "tag manquant"}
	if not callable.is_valid():
		return {"ok": false, "error": "callable invalide"}
	if _pending.has(t):
		return {"ok": false, "error": "tag deja en cours : " + t}
	if _pending.size() >= MAX_PENDING:
		return {"ok": false, "error": "file pleine (64 taches en attente)"}
	if not force_sync:
		var hr_path: String = "res://addons/mandelkrafter/ai/core/heavy_runner.gd"
		if ResourceLoader.exists(hr_path):
			var hr: RefCounted = load(hr_path).call("shared")
			var job: int = int(hr.call("run", "remote_" + t, callable))
			if job >= 0:
				_pending[t] = dest
				return {"ok": true, "mode": "pool", "job": job}
	var res: Variant = callable.call()
	_done.append({"tag": t, "ok": true, "resultat": res, "dest": dest})
	return {"ok": true, "mode": "sync"}

func poll() -> int:
	## recupere les resultats du pool termines (fil principal uniquement).
	## rend le nombre de resultats prets.
	if not force_sync:
		var hr_path: String = "res://addons/mandelkrafter/ai/core/heavy_runner.gd"
		if ResourceLoader.exists(hr_path):
			var hr: RefCounted = load(hr_path).call("shared")
			hr.call("poll")
			var results: Dictionary = hr.call("results")
			for cle in results.keys():
				var tag: String = str(cle)
				if not tag.begins_with("remote_"):
					continue
				tag = tag.trim_prefix("remote_")
				if not _pending.has(tag):
					continue
				var dest: int = int(_pending[tag])
				_pending.erase(tag)
				var r: Variant = results[cle]
				if typeof(r) == TYPE_DICTIONARY and (r as Dictionary).has("error"):
					_done.append({"tag": tag, "ok": false, "error": str((r as Dictionary).get("error", "")), "dest": dest})
				else:
					_done.append({"tag": tag, "ok": true, "resultat": r, "dest": dest})
	return _done.size()

func take_results() -> Array:
	## rend les resultats prets et vide la file (le serveur ENet les
	## renvoie ensuite au demandeur).
	var out: Array = _done
	var vide: Array = []
	_done = vide
	return out

func pending_count() -> int:
	## nombre de taches en attente dans le pool.
	return _pending.size()

func done_count() -> int:
	## nombre de resultats prets non encore recuperes.
	return _done.size()

func has_tag(tag: String) -> bool:
	## vrai si la tache est encore en attente.
	return _pending.has(tag.strip_edges())
