class_name TimeTracker
extends RefCounted
## TimeTracker : temps passe par tache. start ouvre une session (une seule
## active : redemarrer stoppe la precedente), stop la clot avec la duree.
## les sessions sont plafonnees a MAX_SESSIONS (rotation). horloge
## injectable (Callable unix time) pour des tests deterministes.
## persistance atomique (tmp puis rename) user://ia/timetrack.json ;
## fichier absent ou corrompu = etat vide. typage strict, ascii, tabs.

const MAX_SESSIONS: int = 256
const MAX_TACHE: int = 64
const CHEMIN: String = "user://ia/timetrack.json"

var chemin_fichier: String = CHEMIN
var horloge: Callable = Callable()
var active: Dictionary = {}
var sessions: Array = []
var last_report: Dictionary = {}

func _maintenant() -> int:
	if horloge.is_valid():
		return int(horloge.call())
	return int(Time.get_unix_time_from_system())

func _read_json() -> Dictionary:
	if not FileAccess.file_exists(chemin_fichier):
		return {}
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return {}
	var texte: String = f.get_as_text()
	f.close()
	var data: Variant = JSON.parse_string(texte)
	if typeof(data) != TYPE_DICTIONARY:
		return {}
	return data

func _write_json(data: Dictionary) -> bool:
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		last_report = {"ok": false, "error": "ecriture impossible : " + tmp}
		return false
	f.store_string(JSON.stringify(data, "\t"))
	f.close()
	DirAccess.remove_absolute(chemin_fichier)
	var err: int = DirAccess.rename_absolute(tmp, chemin_fichier)
	if err != OK:
		last_report = {"ok": false, "error": "rename impossible : " + str(err)}
		return false
	last_report = {"ok": true, "error": ""}
	return true

func load_store() -> void:
	var data: Dictionary = _read_json()
	var brut: Variant = data.get("sessions", [])
	if typeof(brut) != TYPE_ARRAY:
		sessions = []
		active = {}
		return
	var propres: Array = []
	for s: Variant in brut:
		if typeof(s) == TYPE_DICTIONARY and (s as Dictionary).has("tache") and (s as Dictionary).has("debut") and (s as Dictionary).has("fin"):
			propres.append(s)
	sessions = propres.slice(0, MAX_SESSIONS)
	active = {}

func save_store() -> bool:
	return _write_json({"sessions": sessions, "active": active})

func start(tache: String) -> bool:
	if tache.strip_edges() == "" or tache.length() > MAX_TACHE:
		last_report = {"ok": false, "error": "tache vide ou trop longue (max 64)"}
		return false
	if not active.is_empty():
		stop()
	active = {"tache": tache, "debut": _maintenant()}
	return true

func stop() -> Dictionary:
	if active.is_empty():
		last_report = {"ok": false, "error": "aucune session active"}
		return {}
	var fin: int = _maintenant()
	var session: Dictionary = {"tache": str(active.get("tache", "")), "debut": int(active.get("debut", 0)), "fin": fin}
	sessions.push_front(session)
	while sessions.size() > MAX_SESSIONS:
		sessions.pop_back()
	active = {}
	return session

func total(tache: String) -> int:
	var somme: int = 0
	for s: Variant in sessions:
		var sess: Dictionary = s
		if str(sess.get("tache", "")) == tache:
			somme += int(sess.get("fin", 0)) - int(sess.get("debut", 0))
	return somme

func tasks() -> Array:
	var noms: Array = []
	for s: Variant in sessions:
		var nom: String = str((s as Dictionary).get("tache", ""))
		if not noms.has(nom):
			noms.append(nom)
	noms.sort()
	return noms

func list_sessions() -> Array:
	return sessions.duplicate()

func clear() -> void:
	sessions.clear()
	active = {}

func count() -> int:
	return sessions.size()

func report() -> String:
	var noms: Array = tasks()
	if noms.is_empty():
		return "temps : (aucune session)"
	var lignes: Array = []
	for n: Variant in noms:
		lignes.append(str(n) + " : " + str(int(total(str(n)))) + " s")
	return "temps (" + str(sessions.size()) + " sessions) :\n" + "\n".join(lignes)
