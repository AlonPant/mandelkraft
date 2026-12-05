class_name CmdHistory
extends RefCounted
## CmdHistory : historique persistant des commandes de la console de l IDE,
## navigable aux fleches et completable par Tab.
##  - fichier user://ia/historique.txt : une commande par ligne, 200 entrees
##    maximum (les plus anciennes retirees en premier) ;
##  - push(cmd) : enregistre (vide refuse, doublon consecutif ignore) et
##    reinitialise la navigation ;
##  - nav_start(brouillon) puis prev() / next() : navigation flechee avec
##    retour au brouillon de saisie en bas de pile ;
##  - complete(prefixe) : commandes internes + historique, insensible a la
##    casse ;
##  - un fichier absent ou corrompu retombe sur un historique vide.
## le chemin du fichier est une variable surchargeable pour les tests.
## typage strict, ascii.

const MAX_ENTRIES: int = 200
const COMMANDS: Array = ["/export", "/stop", "/model", "/turns", "/files", "/ollama", "/mission", "/missionstop", "/mem", "/saga", "/tests", "/ws", "/symbols", "/deps", "/rename", "/graph", "/perf", "/img", "/diffview", "/debug", "/spell", "/prefs", "/patchvis", "/plan", "/snip", "/hist"]

var history_path: String = "user://ia/historique.txt"
var entries: Array = []
var nav_pos: int = -1
var draft: String = ""

func _init() -> void:
	_load_history()

func _load_history() -> void:
	entries = []
	if not FileAccess.file_exists(history_path):
		return
	var raw: String = FileAccess.get_file_as_string(history_path)
	for ln in raw.split("\n"):
		var t: String = str(ln).strip_edges()
		if t != "":
			entries.append(t)

func _save_history() -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var wf: FileAccess = FileAccess.open(history_path, FileAccess.WRITE)
	if wf == null:
		out["error"] = "ecriture de l historique impossible : " + history_path
		return out
	wf.store_string("\n".join(PackedStringArray(entries)))
	wf.close()
	out["ok"] = true
	return out

func push(cmd: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "total": 0, "ignore": false}
	var t: String = cmd.strip_edges()
	if t == "":
		out["error"] = "commande vide"
		return out
	if entries.size() > 0 and str(entries[entries.size() - 1]) == t:
		out["ok"] = true
		out["ignore"] = true
		out["total"] = entries.size()
		nav_pos = -1
		return out
	entries.append(t)
	while entries.size() > MAX_ENTRIES:
		entries.remove_at(0)
	var res: Dictionary = _save_history()
	if not bool(res.get("ok", false)):
		out["error"] = str(res.get("error", ""))
		return out
	out["ok"] = true
	out["total"] = entries.size()
	nav_pos = -1
	return out

func nav_start(current_text: String) -> void:
	draft = current_text
	nav_pos = entries.size()

func is_navigating() -> bool:
	return nav_pos != -1

func prev() -> String:
	if entries.is_empty():
		return ""
	nav_pos = clampi(nav_pos - 1, 0, entries.size() - 1)
	return str(entries[nav_pos])

func next() -> String:
	if nav_pos == -1:
		return ""
	nav_pos += 1
	if nav_pos >= entries.size():
		nav_pos = -1
		return draft
	return str(entries[nav_pos])

func complete(prefixe: String) -> Array:
	var q: String = prefixe.strip_edges().to_lower()
	var out: Array = []
	if q == "":
		return out
	for c in COMMANDS:
		var cs: String = str(c)
		if cs.begins_with(q) and not out.has(cs):
			out.append(cs)
	for e in entries:
		var es: String = str(e)
		if es.to_lower().begins_with(q) and not out.has(es):
			out.append(es)
	return out

func list_entries() -> Array:
	return entries.duplicate()

func clear() -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "effacees": 0}
	out["effacees"] = entries.size()
	entries = []
	nav_pos = -1
	var res: Dictionary = _save_history()
	if not bool(res.get("ok", false)):
		out["error"] = str(res.get("error", ""))
		return out
	out["ok"] = true
	return out
