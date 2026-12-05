class_name BookmarkStore
extends RefCounted
## BookmarkStore : signets annotes (chemin + ligne + note). add (doublon =
## mise a jour de la note), remove, list_all trie par chemin puis ligne,
## for_file, search (insensible a la casse sur chemin et note), count,
## clear. persistance user://ia/bookmarks.json atomique (tmp puis rename),
## fichier corrompu = store vide puis recree. plafond 256 signets, note
## 200 caracteres. aucun reseau, aucun arbre de scene : testable headless.
## ascii pur, typage strict.

const MAX_SIGNETS: int = 256
const MAX_NOTE: int = 200
const CHEMIN: String = "user://ia/bookmarks.json"

var _signets: Dictionary = {}

func _cle(chemin: String, ligne: int) -> String:
	return chemin + "|" + str(ligne)

func add(chemin: String, ligne: int, note: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": ""}
	var c: String = chemin.strip_edges()
	if c == "":
		out["error"] = "chemin vide"
		return out
	if ligne < 1:
		out["error"] = "ligne invalide (>= 1)"
		return out
	var n: String = note.strip_edges()
	if n.length() > MAX_NOTE:
		out["error"] = "note trop longue (plafond " + str(MAX_NOTE) + ")"
		return out
	var cle: String = _cle(c, ligne)
	if not _signets.has(cle) and _signets.size() >= MAX_SIGNETS:
		out["error"] = "plafond de signets atteint (" + str(MAX_SIGNETS) + ")"
		return out
	_signets[cle] = {"chemin": c, "ligne": ligne, "note": n}
	_save()
	out["ok"] = true
	return out

func remove(chemin: String, ligne: int) -> bool:
	var cle: String = _cle(chemin.strip_edges(), ligne)
	if not _signets.has(cle):
		return false
	_signets.erase(cle)
	_save()
	return true

func list_all() -> Array:
	var out: Array = []
	for k in _signets:
		out.append(_signets[k])
	out.sort_custom(Callable(self, "_tri"))
	return out

func _tri(a: Dictionary, b: Dictionary) -> bool:
	var ca: String = str(a.get("chemin", ""))
	var cb: String = str(b.get("chemin", ""))
	if ca == cb:
		return int(a.get("ligne", 0)) < int(b.get("ligne", 0))
	return ca < cb

func for_file(chemin: String) -> Array:
	var c: String = chemin.strip_edges()
	var out: Array = []
	for k in _signets:
		var s: Dictionary = _signets[k] as Dictionary
		if str(s.get("chemin", "")) == c:
			out.append(s)
	out.sort_custom(Callable(self, "_tri"))
	return out

func search(mot: String) -> Array:
	var m: String = mot.to_lower()
	var out: Array = []
	if m == "":
		return out
	for k in _signets:
		var s: Dictionary = _signets[k] as Dictionary
		if str(s.get("chemin", "")).to_lower().contains(m) or str(s.get("note", "")).to_lower().contains(m):
			out.append(s)
	out.sort_custom(Callable(self, "_tri"))
	return out

func count() -> int:
	return _signets.size()

func clear() -> void:
	_signets = {}
	_save()

func _save() -> void:
	DirAccess.make_dir_recursive_absolute("user://ia")
	var tmp: String = CHEMIN + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(_signets))
	f.close()
	DirAccess.remove_absolute(CHEMIN)
	DirAccess.rename_absolute(tmp, CHEMIN)

func reload() -> void:
	_signets = {}
	if not FileAccess.file_exists(CHEMIN):
		return
	var f: FileAccess = FileAccess.open(CHEMIN, FileAccess.READ)
	if f == null:
		return
	var donnees: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if donnees is Dictionary:
		_signets = donnees
