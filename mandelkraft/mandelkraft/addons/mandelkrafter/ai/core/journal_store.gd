class_name JournalStore
extends RefCounted

## journal de bord horodate de l agent : add, list, by_tag, search, remove,
## clear, export markdown ; persistance atomique user://ia/journal.json,
## fichier absent ou corrompu = journal vide. aucun reseau, aucun arbre de
## scene.

const PLAFOND: int = 256
const MAX_TEXTE: int = 2000

var _items: Array = []
var _id_suivant: int = 1
var _horloge: Callable = Callable()
var chemin_fichier: String = "user://ia/journal.json"

func _init() -> void:
	load_user()

func _maintenant() -> int:
	if _horloge.is_valid():
		return int(_horloge.call())
	return int(Time.get_unix_time_from_system())

func add(texte: String, tags: String = "") -> Dictionary:
	if texte.strip_edges() == "":
		return {"ok": false, "error": "texte vide", "id": 0}
	var contenu: String = texte
	if contenu.length() > MAX_TEXTE:
		contenu = contenu.substr(0, MAX_TEXTE)
	var props: Array = []
	for morceau in tags.split(","):
		var mot: String = str(morceau).strip_edges().to_lower()
		if mot != "" and not props.has(mot):
			props.append(mot)
	var id: int = _id_suivant
	_id_suivant += 1
	_items.append({"id": id, "date": _maintenant(), "texte": contenu, "tags": props})
	while _items.size() > PLAFOND:
		_items.pop_at(0)
	_sauver()
	return {"ok": true, "error": "", "id": id}

func list(n: int = 20) -> Array:
	var limite: int = clampi(n, 1, PLAFOND)
	var sorties: Array = []
	var i: int = _items.size() - 1
	while i >= 0 and sorties.size() < limite:
		sorties.append(_items[i])
		i -= 1
	return sorties

func by_tag(tag: String) -> Array:
	var cible: String = tag.strip_edges().to_lower()
	var sorties: Array = []
	var i: int = _items.size() - 1
	while i >= 0:
		var e: Dictionary = _items[i] as Dictionary
		if cible != "" and (e.get("tags", []) as Array).has(cible):
			sorties.append(e)
		i -= 1
	return sorties

func search(mot: String) -> Array:
	var mot_bas: String = mot.to_lower()
	var sorties: Array = []
	var i: int = _items.size() - 1
	while i >= 0:
		var e: Dictionary = _items[i] as Dictionary
		var tags_txt: String = ",".join(e.get("tags", []) as Array)
		if mot_bas == "" or str(e.get("texte", "")).to_lower().contains(mot_bas) or tags_txt.contains(mot_bas):
			sorties.append(e)
		i -= 1
	return sorties

func remove(id: int) -> bool:
	for i: int in range(_items.size()):
		var e: Dictionary = _items[i] as Dictionary
		if int(e.get("id", 0)) == id:
			_items.remove_at(i)
			_sauver()
			return true
	return false

func clear() -> void:
	_items.clear()
	_sauver()

func count() -> int:
	return _items.size()

func export_markdown(chemin: String) -> Dictionary:
	DirAccess.make_dir_recursive_absolute(chemin.get_base_dir())
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "error": "ecriture impossible : " + chemin, "total": 0}
	f.store_string("# journal de bord\n\n")
	var i: int = _items.size() - 1
	while i >= 0:
		var e: Dictionary = _items[i] as Dictionary
		var ligne: String = "- [" + str(int(e.get("id", 0))) + "] " + str(e.get("texte", ""))
		var tags: Array = e.get("tags", []) as Array
		if tags.size() > 0:
			ligne += " (" + ", ".join(tags) + ")"
		f.store_string(ligne + "\n")
		i -= 1
	f.close()
	return {"ok": true, "error": "", "total": _items.size()}

func load_user() -> void:
	_items.clear()
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var contenu: String = f.get_as_text()
	f.close()
	var donnees: Variant = JSON.parse_string(contenu)
	if donnees is Array:
		for e in donnees:
			var d: Dictionary = e
			_items.append(d)
			var idv: int = int(d.get("id", 0))
			if idv >= _id_suivant:
				_id_suivant = idv + 1

func _sauver() -> void:
	var tmp: String = chemin_fichier + ".tmp"
	DirAccess.make_dir_recursive_absolute(chemin_fichier.get_base_dir())
	var fw: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if fw == null:
		return
	fw.store_string(JSON.stringify(_items))
	fw.close()
	DirAccess.remove_absolute(chemin_fichier)
	DirAccess.rename_absolute(tmp, chemin_fichier)

func report() -> String:
	var tags: Dictionary = {}
	for i: int in range(_items.size()):
		var e: Dictionary = _items[i] as Dictionary
		for t in e.get("tags", []) as Array:
			tags[str(t)] = int(tags.get(str(t), 0)) + 1
	return str(_items.size()) + " entree(s) (plafond " + str(PLAFOND) + "), " + str(tags.size()) + " tag(s) distinct(s), fichier : " + chemin_fichier
