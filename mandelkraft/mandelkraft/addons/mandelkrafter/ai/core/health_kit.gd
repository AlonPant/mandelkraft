class_name HealthKit
extends RefCounted

## rapports d etat de l IDE (sante des deploiements) : RAM disponible en
## Mo (contrainte 1 Go libre), fps, pid, temps de marche, objets / noeuds
## / orphelins (Performance), presence du client ollama local. verdict
## OK / ALERTE. historique circulaire persiste user://ia/health_history.json
## (20 instantanes horodates, ecriture atomique tmp puis rename).

const MAX_HISTORY: int = 20
const SEUIL_RAM_MO: int = 1024
const SEUIL_ORPHELINS: int = 1

var history_path: String = "user://ia/health_history.json"

func health_check() -> Dictionary:
	## instantane de sante : mesures reelles du moteur et du processus.
	var ram: Dictionary = OS.get_memory_info()
	var dispo: int = int(ram.get("available", 0))
	if dispo <= 0:
		dispo = int(ram.get("free", 0))
	var out: Dictionary = {
		"ram_mo": int(dispo / (1024 * 1024)),
		"fps": Engine.get_frames_per_second(),
		"pid": OS.get_process_id(),
		"uptime_s": int(Time.get_ticks_msec() / 1000),
		"objets": Performance.get_monitor(Performance.OBJECT_COUNT),
		"noeuds": Performance.get_monitor(Performance.OBJECT_NODE_COUNT),
		"orphelins": Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT),
		"ollama": _ollama_state()
	}
	return out

func verdict(check: Dictionary) -> String:
	## verdict de sante : OK, ou ALERTE avec le motif (RAM sous le seuil
	## de 1024 Mo libres, ou noeuds orphelins).
	var ram_mo: int = int(check.get("ram_mo", 0))
	var orphelins: int = int(check.get("orphelins", 0))
	if ram_mo > 0 and ram_mo < SEUIL_RAM_MO:
		return "ALERTE : " + str(ram_mo) + " Mo libres (seuil " + str(SEUIL_RAM_MO) + " Mo)"
	if orphelins >= SEUIL_ORPHELINS:
		return "ALERTE : " + str(orphelins) + " noeud(s) orphelin(s)"
	return "OK"

func report() -> String:
	## rapport lisible multi-lignes (console, fenetre, agent).
	var check: Dictionary = health_check()
	var out: String = "sante de l ide :\n"
	out += "ram disponible : " + str(int(check.get("ram_mo", 0))) + " Mo\n"
	out += "fps : " + str(int(check.get("fps", 0))) + "\n"
	out += "pid : " + str(int(check.get("pid", 0))) + ", marche depuis " + str(int(check.get("uptime_s", 0))) + " s\n"
	out += "objets : " + str(int(check.get("objets", 0))) + ", noeuds : " + str(int(check.get("noeuds", 0))) + ", orphelins : " + str(int(check.get("orphelins", 0))) + "\n"
	out += "client ollama : " + str(check.get("ollama", "inconnu")) + "\n"
	out += "verdict : " + verdict(check)
	return out

func save_snapshot() -> Dictionary:
	## ajoute l instantane courant a l historique circulaire (20 max,
	## ecriture atomique tmp puis rename) et le journalise via LogKit si
	## present.
	var check: Dictionary = health_check()
	var hist: Array = _load_history()
	var entree: Dictionary = {"date": Time.get_datetime_string_from_system(false, true), "check": check, "verdict": verdict(check)}
	hist.append(entree)
	while hist.size() > MAX_HISTORY:
		hist.pop_at(0)
	_persist_history(hist)
	_journalise(entree)
	return check

func history() -> Array:
	## historique des instantanes (du plus ancien au plus recent).
	return _load_history()

func clear() -> bool:
	## supprime l historique persiste.
	if FileAccess.file_exists(history_path):
		DirAccess.remove_absolute(history_path)
		return true
	return false

func _load_history() -> Array:
	## charge l historique (validation typeof avant tout cast).
	if not FileAccess.file_exists(history_path):
		return []
	var f: FileAccess = FileAccess.open(history_path, FileAccess.READ)
	if f == null:
		return []
	var data: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(data) != TYPE_ARRAY:
		return []
	return data

func _persist_history(hist: Array) -> bool:
	## ecriture atomique (tmp puis rename).
	var dir: String = history_path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_recursive_absolute(dir)
	var tmp: String = history_path + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(hist))
	f.close()
	if FileAccess.file_exists(history_path):
		DirAccess.remove_absolute(history_path)
	return DirAccess.rename_absolute(tmp, history_path) == OK

func _ollama_state() -> String:
	## presence du client ollama local (autoload) : present / absent.
	var ml: Variant = Engine.get_main_loop()
	var tree: SceneTree = ml as SceneTree
	if tree == null:
		return "inconnu"
	if tree.root.get_node_or_null("OllamaClient") != null:
		return "present"
	return "absent"

func _journalise(entree: Dictionary) -> void:
	## une ligne dans le journal structure (module logkit, silencieux si
	## absent).
	var lk_path: String = "res://addons/mandelkrafter/ai/core/log_kit.gd"
	if not ResourceLoader.exists(lk_path):
		return
	var lk: RefCounted = load(lk_path).new()
	var niveau: String = "info"
	if str(entree.get("verdict", "OK")) != "OK":
		niveau = "warning"
	lk.call("write", niveau, "sante : " + str(entree.get("verdict", "OK")) + " (" + str(int((entree.get("check", {}) as Dictionary).get("ram_mo", 0))) + " Mo libres)")
