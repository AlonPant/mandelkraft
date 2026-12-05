class_name LocCounter
extends RefCounted

## Statistiques de lignes de code par extension.
## Pur calcul et disque local : aucun reseau, aucune dependance.

const PLAFOND_FICHIERS: int = 2000
const PLAFOND_TAILLE: int = 524288
const PROFONDEUR_MAX: int = 8
const EXTENSIONS: Array = [".gd", ".md", ".json", ".cfg", ".txt", ".tscn", ".tres"]

var last_report: String = ""

func _extension(nom: String) -> String:
	for ext in EXTENSIONS:
		if nom.ends_with(str(ext)):
			return str(ext)
	return ""

func _compte_fichier(chemin: String, ext: String, par_ext: Dictionary, total: Array) -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return
	if f.get_length() > PLAFOND_TAILLE:
		f.close()
		return
	var stats: Dictionary = par_ext.get(ext, {"fichiers": 0, "code": 0, "commentaires": 0, "vides": 0, "total": 0})
	stats["fichiers"] = int(stats.get("fichiers", 0)) + 1
	while not f.eof_reached():
		var ligne: String = f.get_line()
		if ligne == "" and f.eof_reached():
			break
		stats["total"] = int(stats.get("total", 0)) + 1
		total[0] = int(total[0]) + 1
		var nu: String = ligne.strip_edges()
		if nu == "":
			stats["vides"] = int(stats.get("vides", 0)) + 1
		elif nu.begins_with("#"):
			stats["commentaires"] = int(stats.get("commentaires", 0)) + 1
		else:
			stats["code"] = int(stats.get("code", 0)) + 1
	f.close()
	par_ext[ext] = stats

func _scan(dossier: String, par_ext: Dictionary, total: Array, fichiers: Array, profondeur: int) -> void:
	if fichiers.size() >= PLAFOND_FICHIERS or profondeur > PROFONDEUR_MAX:
		return
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return
	d.list_dir_begin()
	var entree: String = d.get_next()
	while entree != "":
		var chemin: String = dossier.path_join(entree)
		if d.current_is_dir():
			if entree != ".godot" and entree != ".git" and not entree.begins_with("."):
				_scan(chemin, par_ext, total, fichiers, profondeur + 1)
		else:
			var ext: String = _extension(entree)
			if ext != "":
				fichiers.append(chemin)
				_compte_fichier(chemin, ext, par_ext, total)
		entree = d.get_next()
	d.list_dir_end()

func count(dossier: String) -> Dictionary:
	if not DirAccess.dir_exists_absolute(dossier):
		return {"ok": false, "error": "dossier absent : " + dossier, "par_ext": {}, "total": 0, "fichiers": 0}
	var par_ext: Dictionary = {}
	var total: Array = [0]
	var fichiers: Array = []
	_scan(dossier, par_ext, total, fichiers, 0)
	return {"ok": true, "error": "", "par_ext": par_ext, "total": int(total[0]), "fichiers": fichiers.size()}

func report(res: Dictionary) -> String:
	if not bool(res.get("ok", false)):
		last_report = "erreur : " + str(res.get("error", ""))
		return last_report
	var exts: Array = []
	for ext in res.get("par_ext", {}).keys():
		exts.append(str(ext))
	exts.sort()
	var tries: Array = []
	while exts.size() > 0:
		var meilleur: String = ""
		var meilleur_total: int = -1
		for ext in exts:
			var st: Dictionary = res.get("par_ext", {}).get(ext, {})
			var t: int = int(st.get("total", 0))
			if t > meilleur_total:
				meilleur_total = t
				meilleur = ext
		tries.append(meilleur)
		exts.erase(meilleur)
	var lignes: Array = []
	lignes.append("total : " + str(int(res.get("total", 0))) + " ligne(s) dans " + str(int(res.get("fichiers", 0))) + " fichier(s)")
	for ext in tries:
		var st2: Dictionary = res.get("par_ext", {}).get(ext, {})
		lignes.append(ext + " : " + str(int(st2.get("fichiers", 0))) + " fichier(s), " + str(int(st2.get("total", 0))) + " lignes (code " + str(int(st2.get("code", 0))) + ", commentaires " + str(int(st2.get("commentaires", 0))) + ", vides " + str(int(st2.get("vides", 0))) + ")")
	last_report = "\n".join(lignes)
	return last_report
