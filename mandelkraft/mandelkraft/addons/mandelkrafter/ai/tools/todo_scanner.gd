class_name TodoScanner
extends RefCounted

## Detection des marqueurs de travail en attente dans les sources.
## Pur calcul et disque local : aucun reseau, aucune dependance.

const MARQUES: Array = ["TODO", "FIXME", "NOTE", "HACK", "XXX"]
const PLAFOND_ITEMS: int = 500
const PLAFOND_FICHIERS: int = 2000
const PROFONDEUR_MAX: int = 8
const TRONCATURE: int = 160

var last_report: String = ""

func marques() -> Array:
	return MARQUES.duplicate()

func _marque_dans(ligne: String) -> String:
	var mot: String = ""
	var i: int = 0
	while i < ligne.length():
		var c: String = ligne[i]
		if (c >= "A" and c <= "Z") or (c >= "a" and c <= "z"):
			mot = mot + c
		else:
			if mot != "":
				for m in MARQUES:
					if mot == str(m):
						return mot
			mot = ""
		i += 1
	if mot != "":
		for m2 in MARQUES:
			if mot == str(m2):
				return mot
	return ""

func _est_commentaire_gd(ligne: String) -> bool:
	return ligne.strip_edges().begins_with("#")

func _scan_fichier(chemin: String, marque: String, out: Array, total: Array) -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if f == null:
		return
	var numero: int = 0
	while not f.eof_reached():
		var ligne: String = f.get_line()
		numero += 1
		if ligne == "" and f.eof_reached():
			break
		if chemin.ends_with(".gd") and not _est_commentaire_gd(ligne):
			continue
		var trouve: String = _marque_dans(ligne)
		if trouve == "":
			continue
		if marque != "" and trouve.to_lower() != marque.to_lower():
			continue
		total[0] = int(total[0]) + 1
		if out.size() < PLAFOND_ITEMS:
			var texte: String = ligne.strip_edges()
			if texte.length() > TRONCATURE:
				texte = texte.substr(0, TRONCATURE) + "..."
			out.append({"chemin": chemin, "ligne": numero, "marque": trouve, "texte": texte})
	f.close()

func _scan(dossier: String, marque: String, out: Array, total: Array, fichiers: Array, profondeur: int) -> void:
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
				_scan(chemin, marque, out, total, fichiers, profondeur + 1)
		else:
			if entree.ends_with(".gd") or entree.ends_with(".md"):
				fichiers.append(chemin)
				_scan_fichier(chemin, marque, out, total)
		entree = d.get_next()
	d.list_dir_end()

func scan(dossier: String, marque: String = "") -> Dictionary:
	if marque != "":
		var connu: bool = false
		for m in MARQUES:
			if str(m).to_lower() == marque.to_lower():
				connu = true
				break
		if not connu:
			return {"ok": false, "error": "marque inconnue : " + marque, "items": [], "total": 0, "fichiers": 0, "plafond": false}
	if not DirAccess.dir_exists_absolute(dossier):
		return {"ok": false, "error": "dossier absent : " + dossier, "items": [], "total": 0, "fichiers": 0, "plafond": false}
	var out: Array = []
	var total: Array = [0]
	var fichiers: Array = []
	_scan(dossier, marque, out, total, fichiers, 0)
	var plafond: bool = int(total[0]) > out.size()
	return {"ok": true, "error": "", "items": out, "total": int(total[0]), "fichiers": fichiers.size(), "plafond": plafond}

func report(res: Dictionary) -> String:
	if not bool(res.get("ok", false)):
		last_report = "erreur : " + str(res.get("error", ""))
		return last_report
	var lignes: Array = []
	lignes.append("total : " + str(int(res.get("total", 0))) + " marqueur(s) dans " + str(int(res.get("fichiers", 0))) + " fichier(s)")
	if bool(res.get("plafond", false)):
		lignes.append("plafond de " + str(PLAFOND_ITEMS) + " items atteint")
	for it in res.get("items", []):
		var id: Dictionary = it
		lignes.append("[" + str(id.get("marque", "?")) + "] " + str(id.get("chemin", "?")) + ":" + str(int(id.get("ligne", 0))) + " : " + str(id.get("texte", "")))
	last_report = "\n".join(lignes)
	return last_report
