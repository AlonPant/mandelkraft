class_name ShortcutHub
extends RefCounted
## ShortcutHub : raccourcis clavier de l IDE, reassignables avec refus de
## conflit et persistance. bind(action, raccourci) normalise le raccourci
## (modificateurs remis dans l ordre canonique Ctrl + Alt + Shift + Meta,
## touche unique valide), refuse tout conflit avec une autre action et
## remplace le raccourci si l action etait deja liee. persistance
## user://ia/keybinds.json atomique tmp/rename (fichier absent ou
## corrompu = defauts). ascii pur, typage strict, testable headless.

const NOM_MAX: int = 32
const FICHIER_DEFAUT: String = "user://ia/keybinds.json"

const MODIFICATEURS: Array = ["ctrl", "alt", "shift", "meta"]
const TOUCHE_NOMS: Array = ["enter", "space", "tab", "escape", "delete", "insert", "backspace", "home", "end", "pageup", "pagedown", "up", "down", "left", "right"]

const DEFAULT_BINDINGS: Dictionary = {
	"executer": "Ctrl+Enter",
	"sauver": "Ctrl+S",
	"tests": "Ctrl+T",
	"rechercher": "Ctrl+F",
	"annuler": "Ctrl+Z",
	"retablir": "Ctrl+Y"
}

var chemin_fichier: String = FICHIER_DEFAUT

var _bindings: Dictionary = {}

func _init() -> void:
	reset_defaults()
	load_user()

func _nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > NOM_MAX:
		return false
	for i: int in range(nom.length()):
		var c: int = nom.unicode_at(i)
		var est_chiffre: bool = c >= 48 and c <= 57
		var est_min: bool = c >= 97 and c <= 122
		var est_bas: bool = c == 95
		if not (est_chiffre or est_min or est_bas):
			return false
	return true

func _touche_valide(t: String) -> bool:
	if t.length() == 1:
		var c: int = t.unicode_at(0)
		return (c >= 97 and c <= 122) or (c >= 48 and c <= 57)
	if t.begins_with("f") and t.length() >= 2:
		var n: String = t.substr(1)
		if not n.is_valid_int():
			return false
		var v: int = int(n)
		return v >= 1 and v <= 12
	return TOUCHE_NOMS.has(t)

func _nom_touche(t: String) -> String:
	if t.length() == 1:
		return t.to_upper()
	if t.begins_with("f") and t.length() >= 2:
		return "F" + t.substr(1)
	var caps: Dictionary = {"enter": "Enter", "space": "Space", "tab": "Tab", "escape": "Escape", "delete": "Delete", "insert": "Insert", "backspace": "Backspace", "home": "Home", "end": "End", "pageup": "PageUp", "pagedown": "PageDown", "up": "Up", "down": "Down", "left": "Left", "right": "Right"}
	return str(caps.get(t, t))

func normalize(raccourci: String) -> Dictionary:
	## normalise "shift+ctrl+a" en "Ctrl+Shift+A" ; {ok, raccourci, error}.
	var out: Dictionary = {"ok": false, "raccourci": "", "error": ""}
	var parts: PackedStringArray = raccourci.strip_edges().to_lower().split("+")
	var mods: Dictionary = {}
	var touches: Array = []
	for p in parts:
		var frag: String = p.strip_edges()
		if frag == "":
			continue
		if MODIFICATEURS.has(frag):
			mods[frag] = true
		else:
			touches.append(frag)
	if touches.size() != 1:
		out["error"] = "exactement une touche attendue"
		return out
	if not _touche_valide(str(touches[0])):
		out["error"] = "touche inconnue : " + str(touches[0])
		return out
	var n: String = ""
	if mods.has("ctrl"):
		n += "Ctrl+"
	if mods.has("alt"):
		n += "Alt+"
	if mods.has("shift"):
		n += "Shift+"
	if mods.has("meta"):
		n += "Meta+"
	n += _nom_touche(str(touches[0]))
	out["ok"] = true
	out["raccourci"] = n
	return out

func _action_de(raccourci_normalise: String) -> String:
	for k in _bindings:
		if str(_bindings[k]) == raccourci_normalise:
			return str(k)
	return ""

func bind(action: String, raccourci: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "raccourci": ""}
	if not _nom_valide(action):
		out["error"] = "action invalide ([a-z0-9_] " + str(NOM_MAX) + " caracteres)"
		return out
	var n: Dictionary = normalize(raccourci)
	if not bool(n.get("ok", false)):
		out["error"] = str(n.get("error", ""))
		return out
	var r: String = str(n.get("raccourci", ""))
	var occupant: String = _action_de(r)
	if occupant != "" and occupant != action:
		out["error"] = "conflit : " + r + " est deja affecte a " + occupant
		return out
	_bindings[action] = r
	out["ok"] = true
	out["raccourci"] = r
	if not _save():
		out["error"] = "persistance impossible (binding actif en memoire)"
	return out

func unbind(action: String) -> bool:
	if not _bindings.has(action):
		return false
	_bindings.erase(action)
	return _save()

func binding(action: String) -> String:
	return str(_bindings.get(action, ""))

func has_binding(action: String) -> bool:
	return _bindings.has(action)

func conflit(raccourci: String) -> String:
	var n: Dictionary = normalize(raccourci)
	if not bool(n.get("ok", false)):
		return ""
	return _action_de(str(n.get("raccourci", "")))

func bindings() -> Dictionary:
	var out: Dictionary = {}
	var ks: Array = _bindings.keys()
	ks.sort()
	for k in ks:
		out[str(k)] = str(_bindings[k])
	return out

func reset_defaults() -> void:
	_bindings = {}
	for k in DEFAULT_BINDINGS:
		_bindings[str(k)] = str(DEFAULT_BINDINGS[k])

func load_user() -> void:
	## relit les raccourcis personnalises ; fichier absent ou corrompu =
	## defauts conserves (jamais de crash).
	if not FileAccess.file_exists(chemin_fichier):
		return
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var data: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(data) != TYPE_DICTIONARY:
		return
	for k in (data as Dictionary).keys():
		var action: String = str(k)
		var r: String = str((data as Dictionary)[k])
		if _nom_valide(action):
			var n: Dictionary = normalize(r)
			if bool(n.get("ok", false)):
				_bindings[action] = str(n.get("raccourci", ""))

func _save() -> bool:
	var parent: String = chemin_fichier.get_base_dir()
	if not DirAccess.dir_exists_absolute(parent):
		DirAccess.make_dir_recursive_absolute(parent)
	var tmp: String = chemin_fichier + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(_bindings))
	f.close()
	DirAccess.remove_absolute(chemin_fichier)
	return DirAccess.rename_absolute(tmp, chemin_fichier) == OK

func count() -> int:
	return _bindings.size()

func report() -> String:
	var lignes: Array = []
	var ks: Array = _bindings.keys()
	ks.sort()
	for k in ks:
		lignes.append(str(k) + " = " + str(_bindings[k]))
	return "raccourcis (" + str(_bindings.size()) + ") : " + ", ".join(lignes)
