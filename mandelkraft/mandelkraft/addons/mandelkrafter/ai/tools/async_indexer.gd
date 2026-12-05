class_name AsyncIndexer
extends RefCounted

## indexations asynchrones : delegue les travaux de fichiers purs au pool
## de threads via l instance partagee de HeavyRunner. le fil principal ne
## se bloque JAMAIS : on soumet, on consulte les resultats par poll() (fil
## principal) ou via le bus (canal agent_pool). les scripts sont charges
## sur le fil principal AVANT la soumission ; le callable de thread reste
## pur (DirAccess et FileAccess sur des chemins dedies, aucun acces a l
## arbre de scene, aucun autoload).

const TAG_SEM: String = "sem_index"
const TAG_SCAN: String = "scan_volume"

var runner: Object = null

func _init() -> void:
	var hs: GDScript = load("res://addons/mandelkrafter/ai/core/heavy_runner.gd")
	if hs != null:
		runner = hs.call("shared")

# =====================================================================
# api publique
# =====================================================================

func index_sem(root_path: String, force: bool) -> int:
	## indexation semantique en arriere-plan (module semsearch). renvoie
	## l identifiant du travail, ou -1 si pool ou module absent.
	var ss: GDScript = load("res://addons/mandelkrafter/ai/tools/sem_index.gd")
	if ss == null or runner == null:
		return -1
	var cb: Callable = Callable(self, "_sem_work").bind(ss, root_path, force)
	return int(runner.call("run", TAG_SEM, cb))

func scan_job(root_path: String) -> int:
	## audit de volume en arriere-plan : nombre de scripts .gd et de lignes
	## sous une racine. renvoie l identifiant du travail, ou -1.
	if runner == null:
		return -1
	var cb: Callable = Callable(self, "_scan_work").bind(root_path)
	return int(runner.call("run", TAG_SCAN, cb))

func latest(tag: String) -> Dictionary:
	## dernier resultat termine pour un tag (lecture fil principal) :
	## {trouve, id, result}.
	var res: Array = _results()
	var out: Dictionary = {"trouve": false, "id": 0, "result": null}
	for i in range(res.size() - 1, -1, -1):
		var e: Dictionary = res[i]
		if str(e.get("tag", "")) == tag:
			out["trouve"] = true
			out["id"] = int(e.get("id", 0))
			out["result"] = e.get("result", null)
			break
	return out

func poll() -> int:
	## fil principal uniquement : recupere les travaux termines.
	if runner == null:
		return 0
	return int(runner.call("poll"))

func has_pending() -> bool:
	## true si des travaux sont encore en file ou en execution.
	if runner == null:
		return false
	return bool(runner.call("has_pending"))

func run_now(callable: Callable) -> Variant:
	## repli synchrone explicite (pool absent ou petit travail).
	return callable.call()

# =====================================================================
# travaux de thread (purs : fichiers et calcul, rien d autre)
# =====================================================================

func _sem_work(ss: GDScript, root_path: String, force: bool) -> Dictionary:
	## indexation : instance creee DANS le thread depuis le script deja
	## charge sur le fil principal (jamais de load dans le thread).
	var si: RefCounted = ss.new()
	var ix: Dictionary = si.call("index_dir", root_path, force)
	return {"ok": bool(ix.get("ok", false)), "fichiers": int(ix.get("fichiers", 0)), "fragments": int(ix.get("fragments", 0)), "erreur": str(ix.get("erreur", ""))}

func _scan_work(root_path: String) -> Dictionary:
	## audit de volume : parcours recursif des .gd (hors .godot et .git,
	## profondeur 6), compte les fichiers et les lignes.
	var out: Dictionary = {"fichiers": 0, "lignes": 0}
	_scan_dir(root_path, out, 0)
	return out

func _scan_dir(dir_path: String, out: Dictionary, depth: int) -> void:
	if depth > 6:
		return
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return
	dir.list_dir_begin()
	var fname: String = dir.get_next()
	while fname != "":
		if not fname.begins_with("."):
			var full: String = dir_path.path_join(fname)
			if dir.current_is_dir():
				if fname != ".godot" and fname != ".git":
					_scan_dir(full, out, depth + 1)
			elif fname.ends_with(".gd"):
				out["fichiers"] = int(out["fichiers"]) + 1
				var txt: String = FileAccess.get_file_as_string(full)
				out["lignes"] = int(out["lignes"]) + txt.split("\n").size()
		fname = dir.get_next()
	dir.list_dir_end()

# =====================================================================
# interne
# =====================================================================

func _results() -> Array:
	if runner == null:
		return []
	var raw: Variant = runner.call("results")
	if not (raw is Array):
		return []
	return raw
