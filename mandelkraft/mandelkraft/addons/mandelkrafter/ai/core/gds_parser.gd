# gds_parser - extraction de symboles gdscript + carte de dependances.
# v6.37 - module extrait du socle (accord de Jules) : utilise par AICmd
# (TOOL list_symbols / map_deps). ascii pur, typage strict, aucun reseau.
class_name GDSParser
extends RefCounted

const EXT_GD: String = ".gd"

## extraction des symboles (class_name, extends, const, var, func, signal, enum)
## d un fichier .gd. retourne un rapport texte lisible ; jamais null, jamais vide.
static func list_symbols_file(path: String) -> String:
	if path.strip_edges() == "":
		return "erreur : chemin vide"
	if not FileAccess.file_exists(path):
		return "erreur : fichier absent : " + path
	var f: FileAccess = FileAccess.open(path, FileAccess.READ)
	if f == null:
		return "erreur : lecture impossible : " + path
	var lignes: PackedStringArray = PackedStringArray()
	var n_symboles: int = 0
	var n_lignes: int = 0
	while not f.eof_reached():
		var l: String = f.get_line()
		n_lignes += 1
		var t: String = l.strip_edges()
		if t.begins_with("class_name "):
			lignes.append("class_name : " + t.substr(11).strip_edges())
			n_symboles += 1
		elif t.begins_with("extends "):
			lignes.append("extends : " + t.substr(8).strip_edges())
			n_symboles += 1
		elif t.begins_with("signal "):
			lignes.append("signal : " + _nom(t.substr(7)))
			n_symboles += 1
		elif t.begins_with("enum "):
			lignes.append("enum : " + _nom(t.substr(5)))
			n_symboles += 1
		elif t.begins_with("const "):
			lignes.append("const : " + _nom(t.substr(6)))
			n_symboles += 1
		elif t.begins_with("var "):
			lignes.append("var : " + _nom(t.substr(4)))
			n_symboles += 1
		elif t.begins_with("func "):
			lignes.append("func : " + _nom(t.substr(5)))
			n_symboles += 1
	f.close()
	var sortie: String = "symboles : " + str(n_symboles) + ", lignes : " + str(n_lignes) + ", fichier : " + path
	for l in lignes:
		sortie += char(10) + "  " + l
	return sortie

## carte de dependances : parcours res://addons et res://servers et res://tests,
## extraction des cibles preload()/load(). retourne un rapport texte trie.
static func project_deps() -> String:
	var fichiers: PackedStringArray = PackedStringArray()
	_collecter("res://addons", fichiers)
	_collecter("res://servers", fichiers)
	_collecter("res://tests", fichiers)
	fichiers.sort()
	var dependances: Dictionary = {}
	var total: int = 0
	for p in fichiers:
		if not FileAccess.file_exists(p):
			continue
		var f: FileAccess = FileAccess.open(p, FileAccess.READ)
		if f == null:
			continue
		var contenu: String = f.get_as_text()
		f.close()
		var lignes: PackedStringArray = contenu.split("\n")
		for l in lignes:
			var idx: int = l.find("res://")
			while idx >= 0:
				var fin: int = idx + 6
				while fin < l.length() and l[fin] != '"' and l[fin] != "'" and l[fin] != ")" and l[fin] != " ":
					fin += 1
				var cible: String = l.substr(idx, fin - idx)
				if cible.ends_with(".gd") or cible.ends_with(".tscn"):
					dependances[cible] = int(dependances.get(cible, 0)) + 1
					total += 1
				idx = l.find("res://", fin)
	var cles: Array = dependances.keys()
	cles.sort()
	var sortie: String = "fichiers : " + str(fichiers.size()) + ", dependances : " + str(total) + ", cibles : " + str(cles.size())
	for c in cles:
		sortie += char(10) + "  " + str(dependances[c]) + " x " + c
	return sortie

static func _nom(declaration: String) -> String:
	var t: String = declaration.strip_edges()
	var i: int = 0
	while i < t.length():
		var c: String = t[i]
		if not (c == "_" or (c >= "a" and c <= "z") or (c >= "A" and c <= "Z") or (c >= "0" and c <= "9")):
			break
		i += 1
	return t.substr(0, i)

static func _collecter(dossier: String, fichiers: PackedStringArray) -> void:
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return
	d.list_dir_begin()
	var n: String = d.get_next()
	while n != "":
		var c: String = dossier + "/" + n
		if d.current_is_dir():
			if n != "." and n != ".." and n != ".godot":
				_collecter(c, fichiers)
		elif n.ends_with(EXT_GD):
			fichiers.append(c)
		n = d.get_next()
	d.list_dir_end()
