class_name RecentFiles
extends RefCounted
## RecentFiles : liste des fichiers recemment ouverts dans l IDE.
## push remonte un fichier deja present en tete (pas de doublon), la liste
## est plafonnee a MAX_FILES (rotation : les plus anciens sortent). la
## persistance est atomique (tmp puis rename) dans user://ia/recent.json ;
## un fichier absent ou corrompu donne une liste vide, jamais une erreur.
## typage strict, ascii sans accents, tabs. aucun reseau.

const MAX_FILES: int = 50
const CHEMIN: String = "user://ia/recent.json"

var chemin_fichier: String = CHEMIN
var entrees: Array = []
var last_report: Dictionary = {}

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
	var brut: Variant = data.get("entrees", [])
	if typeof(brut) != TYPE_ARRAY:
		entrees = []
		return
	var propres: Array = []
	for e: Variant in brut:
		if typeof(e) == TYPE_STRING and e != "":
			propres.append(str(e))
	entrees = propres.slice(0, MAX_FILES)

func save_store() -> bool:
	return _write_json({"entrees": entrees})

func push(chemin: String) -> bool:
	if chemin.strip_edges() == "":
		last_report = {"ok": false, "error": "chemin vide refuse"}
		return false
	var i: int = entrees.find(chemin)
	if i != -1:
		entrees.remove_at(i)
	entrees.push_front(chemin)
	while entrees.size() > MAX_FILES:
		entrees.pop_back()
	return true

func list() -> Array:
	return entrees.duplicate()

func remove(chemin: String) -> bool:
	var i: int = entrees.find(chemin)
	if i == -1:
		return false
	entrees.remove_at(i)
	return true

func clear() -> void:
	entrees.clear()

func count() -> int:
	return entrees.size()

func report() -> String:
	var lignes: Array = []
	for e: Variant in entrees:
		lignes.append(str(e))
	if lignes.is_empty():
		return "recents : (aucun)"
	return "recents (" + str(entrees.size()) + "/" + str(MAX_FILES) + ") :\n" + "\n".join(lignes)
