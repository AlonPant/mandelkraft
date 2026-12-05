class_name GrepEngine
extends RefCounted

## Recherche par expression reguliere dans les fichiers texte du projet.
## Pur calcul et disque local : aucun reseau, aucun acces aux autoloads.

const PLAFOND_RESULTATS: int = 200
const PLAFOND_FICHIERS: int = 2000
const PLAFOND_TAILLE: int = 524288
const PROFONDEUR_MAX: int = 8
const EXTENSIONS: Array = [".gd", ".md", ".json", ".cfg", ".txt", ".tscn", ".tres"]
const EXCLUSIONS: Array = [".godot", ".git"]
const TRONCATURE: int = 200

var last_report: String = ""

func _extension_ok(nom: String) -> bool:
	for ext in EXTENSIONS:
		if nom.ends_with(str(ext)):
			return true
	return false

func _exclu(nom: String) -> bool:
	return nom == ".godot" or nom == ".git" or nom.begins_with(".")

func _scan(dossier: String, regex: RegEx, sensible: bool, out: Array, total: Array, fichiers: Array) -> void:
	if fichiers.size() >= PLAFOND_FICHIERS:
		return
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return
	d.list_dir_begin()
	var entree: String = d.get_next()
	while entree != "":
		var chemin: String = dossier.path_join(entree)
		if d.current_is_dir():
			if not _exclu(entree):
				_scan(chemin, regex, sensible, out, total, fichiers)
		else:
			if _extension_ok(entree):
				fichiers.append(chemin)
				_fichier(chemin, regex, sensible, out, total)
				if out.size() >= PLAFOND_RESULTATS:
					d.list_dir_end()
					return
		entree = d.get_next()
	d.list_dir_end()

func _fichier(chemin: String, regex: RegEx, sensible: bool, out: Array, total: Array) -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return
	if f.get_length() > PLAFOND_TAILLE:
		f.close()
		return
	var numero: int = 0
	while not f.eof_reached():
		var ligne: String = f.get_line()
		numero += 1
		if ligne == "" and f.eof_reached():
			break
		var cible: String = ligne
		if not sensible:
			cible = ligne.to_lower()
		if regex.search(cible) != null:
			total[0] = int(total[0]) + 1
			if out.size() < PLAFOND_RESULTATS:
				var texte: String = ligne.strip_edges()
				if texte.length() > TRONCATURE:
					texte = texte.substr(0, TRONCATURE) + "..."
				out.append({"chemin": chemin, "ligne": numero, "texte": texte})
	f.close()

func search(motif: String, dossier: String, sensible_casse: bool = false) -> Dictionary:
	var m: String = motif.strip_edges()
	if m == "":
		return {"ok": false, "error": "motif vide", "resultats": [], "total": 0, "fichiers": 0, "plafond": false}
	if not DirAccess.dir_exists_absolute(dossier):
		return {"ok": false, "error": "dossier absent : " + dossier, "resultats": [], "total": 0, "fichiers": 0, "plafond": false}
	var cible: String = m
	if not sensible_casse:
		cible = m.to_lower()
	var regex: RegEx = RegEx.new()
	if regex.compile(cible) != OK:
		return {"ok": false, "error": "motif regex invalide : " + m, "resultats": [], "total": 0, "fichiers": 0, "plafond": false}
	var out: Array = []
	var total: Array = [0]
	var fichiers: Array = []
	_scan(dossier, regex, sensible_casse, out, total, fichiers)
	var plafond: bool = int(total[0]) > out.size()
	return {"ok": true, "error": "", "resultats": out, "total": int(total[0]), "fichiers": fichiers.size(), "plafond": plafond}

func report(res: Dictionary) -> String:
	if not bool(res.get("ok", false)):
		last_report = "erreur : " + str(res.get("error", ""))
		return last_report
	var lignes: Array = []
	lignes.append("total : " + str(int(res.get("total", 0))) + " correspondance(s) dans " + str(int(res.get("fichiers", 0))) + " fichier(s)")
	if bool(res.get("plafond", false)):
		lignes.append("plafond de " + str(PLAFOND_RESULTATS) + " resultats atteint : affinez le motif")
	for r in res.get("resultats", []):
		var rd: Dictionary = r
		lignes.append(str(rd.get("chemin", "?")) + ":" + str(int(rd.get("ligne", 0))) + " : " + str(rd.get("texte", "")))
	last_report = "\n".join(lignes)
	return last_report
