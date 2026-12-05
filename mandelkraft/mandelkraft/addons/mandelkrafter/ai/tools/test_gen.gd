class_name TestGen
extends RefCounted

# Generation de squelettes de tests pour le banc (extends RefCounted,
# methodes test_ renvoyant "" ou un message). Extraction des fonctions
# par regex compilee une fois (nom, marqueur statique, parametres),
# detection de class_name avec repli sur le nom de fichier,
# scan_dossier generant un squelette par .gd source, cibles existantes
# sautees, fichiers de tests exclus, ecriture atomique sans ecrasement.

const EXCLUES: Array = ["_init", "_ready", "_process", "_notification", "_enter_tree", "_exit_tree"]

var _re_func: RegEx = RegEx.create_from_string("(?m)^[ \\t]*(static[ \\t]+)?func[ \\t]+([A-Za-z_][A-Za-z0-9_]*)[ \\t]*\\(([^)]*)\\)")
var _re_classe: RegEx = RegEx.create_from_string("(?m)^class_name[ \\t]+([A-Za-z_][A-Za-z0-9_]*)")

func extraire_fonctions(source: String, inclure_privees: bool) -> Dictionary:
	var noms: Array = []
	var statiques: Dictionary = {}
	var params: Dictionary = {}
	var matches: Array = _re_func.search_all(source)
	for i: int in range(matches.size()):
		var m: RegExMatch = matches[i]
		var nom: String = m.get_string(2)
		var est_statique: bool = m.get_string(1) != ""
		if not inclure_privees and nom.begins_with("_"):
			continue
		if EXCLUES.has(nom):
			continue
		noms.append(nom)
		if est_statique:
			statiques[nom] = 1
		params[nom] = m.get_string(3).strip_edges()
	return {"noms": noms, "statiques": statiques, "params": params}

func extraire_class_name(source: String) -> String:
	var m: RegExMatch = _re_classe.search(source)
	if m == null:
		return ""
	return m.get_string(1)

func gen_squelette(nom_classe: String, fonctions: Dictionary) -> String:
	var noms: Array = fonctions.get("noms", [])
	var statiques: Dictionary = fonctions.get("statiques", {})
	var params: Dictionary = fonctions.get("params", {})
	var lignes: Array = []
	lignes.append("extends RefCounted")
	lignes.append("")
	lignes.append("# Squelette genere pour " + nom_classe + " : completer chaque test.")
	lignes.append("")
	for i: int in range(noms.size()):
		var nom: String = String(noms[i])
		var marqueur: String = ""
		if statiques.has(nom):
			marqueur = " (statique)"
		var p: String = String(params.get(nom, ""))
		lignes.append("func test_" + nom + "() -> String:")
		lignes.append("\t# " + nom + marqueur + " params : " + p)
		lignes.append("\treturn \"TODO " + nom + "\"")
		lignes.append("")
	return "\n".join(PackedStringArray(lignes))

func gen_fichier(chemin: String, source: String, nom_classe: String, inclure_privees: bool) -> Dictionary:
	if FileAccess.file_exists(chemin):
		return {"ok": false, "error": "fichier existant, ecrasement refuse"}
	if not chemin.ends_with(".gd"):
		return {"ok": false, "error": "extension .gd obligatoire"}
	if nom_classe.is_empty():
		return {"ok": false, "error": "nom de classe requis"}
	var fonctions: Dictionary = extraire_fonctions(source, inclure_privees)
	var texte: String = gen_squelette(nom_classe, fonctions)
	var tmp: String = chemin + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "error": "ecriture tmp impossible"}
	f.store_string(texte)
	f.close()
	var err: int = DirAccess.rename_absolute(tmp, chemin)
	if err != OK:
		DirAccess.remove_absolute(tmp)
		return {"ok": false, "error": "rename echoue"}
	var noms: Array = fonctions.get("noms", [])
	return {"ok": true, "chemin": chemin, "tests": noms.size()}

func scan_dossier(racine_scan: String, sortie_dir: String, inclure_privees: bool) -> Dictionary:
	var res: Dictionary = {"generes": 0, "sautes": 0, "erreurs": []}
	_scan_rec(racine_scan, 0, sortie_dir, inclure_privees, res)
	return res

func _scan_rec(dossier_scan: String, profondeur: int, sortie_dir: String, inclure_privees: bool, res: Dictionary) -> void:
	if profondeur > 6:
		return
	if not DirAccess.dir_exists_absolute(dossier_scan):
		return
	var dir: DirAccess = DirAccess.open(dossier_scan)
	if dir == null:
		return
	dir.list_dir_begin()
	var nom: String = dir.get_next()
	while nom != "":
		var chemin: String = dossier_scan.path_join(nom)
		if dir.current_is_dir():
			if not nom.begins_with("."):
				_scan_rec(chemin, profondeur + 1, sortie_dir, inclure_privees, res)
		elif nom.ends_with(".gd") and not nom.ends_with("_test.gd"):
			var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
			if f == null:
				nom = dir.get_next()
				continue
			var source: String = f.get_as_text()
			f.close()
			var base: String = nom.trim_suffix(".gd")
			var cible: String = sortie_dir + base + "_gen_test.gd"
			if FileAccess.file_exists(cible):
				res["sautes"] = int(res["sautes"]) + 1
			else:
				var nom_classe: String = extraire_class_name(source)
				if nom_classe == "":
					nom_classe = base
				var r: Dictionary = gen_fichier(cible, source, nom_classe, inclure_privees)
				if bool(r.get("ok", false)):
					res["generes"] = int(res["generes"]) + 1
				else:
					res["erreurs"].append(chemin + " : " + String(r.get("error", "")))
		nom = dir.get_next()
	dir.list_dir_end()
