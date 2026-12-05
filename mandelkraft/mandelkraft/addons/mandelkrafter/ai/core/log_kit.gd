class_name LogKit
extends RefCounted

## journal structure de l IDE : niveaux debug/info/warning/error, horodatage
## et identifiant de thread sur chaque entree. tampon circulaire en memoire
## (croissance lineaire impossible, contrainte 1 Go libre) et persistance
## append (une ligne JSON par entree, jamais de reecriture complete du
## fichier). lecture filtree par niveau avec limite.

const MAX_MEMORY: int = 500
const MAX_LINE: int = 2000
const LEVELS: Array = ["debug", "info", "warning", "error"]

var log_path: String = "user://ia/journal.log"
var min_level: int = 0
var _ring: Array = []

func write(level: String, message: String) -> Dictionary:
	## ecrit une entree horodatee (niveau valide requis). rend
	## {ok, filtre, entree} ou {ok: false, error}.
	if not LEVELS.has(level):
		return {"ok": false, "error": "niveau inconnu : " + level}
	var idx: int = LEVELS.find(level)
	if idx < min_level:
		return {"ok": true, "filtre": true}
	var stamp: String = Time.get_datetime_string_from_system(false, true)
	var entry: Dictionary = {"ts": stamp, "niveau": level, "thread": OS.get_thread_caller_id(), "msg": message.substr(0, MAX_LINE)}
	_ring.append(entry)
	if _ring.size() > MAX_MEMORY:
		_ring.pop_at(0)
	_append_disk(entry)
	return {"ok": true, "filtre": false, "entree": entry}

func read(niveau_min: String, limite: int) -> Array:
	## dernieres entrees de niveau >= niveau_min (copie, du plus ancien
	## au plus recent). limite bornee 1-100.
	var idx_min: int = LEVELS.find(niveau_min)
	if idx_min < 0:
		idx_min = 0
	var n: int = clampi(limite, 1, 100)
	var out: Array = []
	var i: int = _ring.size()
	while i > 0 and out.size() < n:
		i -= 1
		var e: Dictionary = _ring[i]
		if LEVELS.find(str(e.get("niveau", "debug"))) >= idx_min:
			out.push_front(e)
	return out

func entry_count() -> int:
	## nombre d entrees en memoire (tampon circulaire).
	return _ring.size()

func stats() -> String:
	## etat du journal : entrees en memoire, taille du fichier disque.
	var taille: int = 0
	if FileAccess.file_exists(log_path):
		var f: FileAccess = FileAccess.open(log_path, FileAccess.READ)
		if f != null:
			taille = int(f.get_length())
			f.close()
	return "journal : " + str(_ring.size()) + " entree(s) en memoire, " + str(taille) + " octets sur disque, niveau minimal " + str(LEVELS[clampi(min_level, 0, LEVELS.size() - 1)])

func clear() -> void:
	## vide le tampon et supprime le fichier de journal.
	_ring.clear()
	if FileAccess.file_exists(log_path):
		DirAccess.remove_absolute(log_path)

func _append_disk(entry: Dictionary) -> void:
	## append d une ligne JSON (READ_WRITE + seek_end si le fichier existe,
	## WRITE sinon) : jamais de reecriture complete.
	var f: FileAccess = null
	if FileAccess.file_exists(log_path):
		f = FileAccess.open(log_path, FileAccess.READ_WRITE)
		if f != null:
			f.seek_end()
	else:
		f = FileAccess.open(log_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(entry) + "\n")
	f.close()
