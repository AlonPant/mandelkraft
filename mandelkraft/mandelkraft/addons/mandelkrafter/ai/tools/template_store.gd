class_name TemplateStore
extends RefCounted

## gabarits de fichiers a variables {{cle}} : add, list, get, remove,
## variables, render, write_render ; persistance atomique
## user://ia/templates.json, fichier absent ou corrompu = coffre vide.
## aucun reseau, aucun arbre de scene.

const PLAFOND: int = 128

var _items: Dictionary = {}
var chemin_fichier: String = "user://ia/templates.json"

func _nom_valide(nom: String) -> bool:
	if nom.length() < 1 or nom.length() > 32:
		return false
	var reg: RegEx = RegEx.new()
	reg.compile("^[a-z0-9_]+$")
	return reg.search(nom) != null

func add(nom: String, contenu: String) -> Dictionary:
	if not _nom_valide(nom):
		return {"ok": false, "error": "nom invalide (a-z, 0-9, _ ; 32 car. max)"}
	if contenu.strip_edges() == "":
		return {"ok": false, "error": "contenu vide"}
	if not _items.has(nom) and _items.size() >= PLAFOND:
		return {"ok": false, "error": "plafond de " + str(PLAFOND) + " gabarits atteint"}
	_items[nom] = contenu
	_sauver()
	return {"ok": true, "error": ""}

func list() -> Array:
	var sorties: Array = _items.keys()
	sorties.sort()
	return sorties

func get_tpl(nom: String) -> String:
	return str(_items.get(nom, ""))

func remove(nom: String) -> bool:
	if _items.has(nom):
		_items.erase(nom)
		_sauver()
		return true
	return false

func count() -> int:
	return _items.size()

func variables(nom: String) -> Array:
	var contenu: String = str(_items.get(nom, ""))
	if contenu == "":
		return []
	var reg: RegEx = RegEx.new()
	reg.compile("\\{\\{([a-z0-9_]+)\\}\\}")
	var vues: Dictionary = {}
	var sorties: Array = []
	for m in reg.search_all(contenu):
		var cle: String = m.get_string(1)
		if not vues.has(cle):
			vues[cle] = true
			sorties.append(cle)
	return sorties

func render(nom: String, variables: Dictionary) -> Dictionary:
	var contenu: String = str(_items.get(nom, ""))
	if contenu == "":
		return {"ok": false, "error": "gabarit inconnu : " + nom, "texte": "", "inutiles": []}
	var requises: Array = variables(nom)
	var manquantes: Array = []
	for cle in requises:
		if not variables.has(cle):
			manquantes.append(cle)
	if manquantes.size() > 0:
		return {"ok": false, "error": "variables manquantes : " + ", ".join(manquantes), "texte": "", "inutiles": []}
	var texte: String = contenu
	for cle in requises:
		var reg: RegEx = RegEx.new()
		reg.compile("\\{\\{" + cle + "\\}\\}")
		texte = reg.sub(texte, str(variables.get(cle, "")), true)
	var inutiles: Array = []
	for cle in variables:
		if not requises.has(str(cle)):
			inutiles.append(str(cle))
	inutiles.sort()
	return {"ok": true, "error": "", "texte": texte, "inutiles": inutiles}

func write_render(nom: String, variables: Dictionary, chemin: String) -> Dictionary:
	var rendu: Dictionary = render(nom, variables)
	if not bool(rendu.get("ok", false)):
		return {"ok": false, "error": str(rendu.get("error", "")), "total": 0}
	DirAccess.make_dir_recursive_absolute(chemin.get_base_dir())
	var tmp: String = chemin + ".tmp"
	var fw: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if fw == null:
		return {"ok": false, "error": "ecriture impossible : " + chemin, "total": 0}
	fw.store_string(str(rendu.get("texte", "")))
	fw.close()
	DirAccess.remove_absolute(chemin)
	DirAccess.rename_absolute(tmp, chemin)
	return {"ok": true, "error": "", "total": 1}

func load_user() -> void:
	_items.clear()
	var f: FileAccess = FileAccess.open(chemin_fichier, FileAccess.READ)
	if f == null:
		return
	var contenu: String = f.get_as_text()
	f.close()
	var donnees: Variant = JSON.parse_string(contenu)
	if donnees is Dictionary:
		for c in donnees:
			_items[str(c)] = str(donnees[c])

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
	return str(_items.size()) + " gabarit(s) (plafond " + str(PLAFOND) + "), fichier : " + chemin_fichier
