class_name HistoryStore
extends RefCounted
## HistoryStore : historique local des fichiers edites. record() ecrit un
## snapshot horodate sous user://ia/history/<cle>/<horodatage>.txt (cle =
## empreinte deterministe du chemin). list_versions trie par horodatage
## croissant ; restore RETOURNE le contenu sans rien ecrire ; purge(age_s)
## supprime les snapshots plus vieux que l age donne (horloge injectable) ;
## count, clear_all, report. plafonds : 32 versions par fichier, 128
## fichiers, 200000 caracteres par contenu. aucun reseau, aucun arbre de
## scene : testable headless. ascii pur, typage strict.

const MAX_VERSIONS: int = 32
const MAX_FICHIERS: int = 128
const MAX_CONTENU: int = 200000
const RACINE: String = "user://ia/history"

var _horloge: Callable = Callable()

func set_horloge(h: Callable) -> void:
	_horloge = h

func _maintenant() -> int:
	if _horloge.is_valid():
		return int(_horloge.call())
	return int(Time.get_unix_time_from_system())

func _cle(chemin: String) -> String:
	return str(chemin.length()) + "_" + str(chemin.hash())

func record(chemin: String, contenu: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "version": ""}
	if chemin.strip_edges() == "":
		out["error"] = "chemin vide"
		return out
	if contenu.length() > MAX_CONTENU:
		out["error"] = "contenu trop volumineux (plafond " + str(MAX_CONTENU) + " caracteres)"
		return out
	var cle: String = _cle(chemin)
	var versions: Array = _list_versions(cle)
	if versions.is_empty() and count() >= MAX_FICHIERS:
		out["error"] = "plafond de fichiers atteint (" + str(MAX_FICHIERS) + "), purgez l historique"
		return out
	if versions.size() >= MAX_VERSIONS:
		DirAccess.remove_absolute(str((versions[0] as Dictionary).get("fichier", "")))
	var dossier: String = RACINE.path_join(cle)
	DirAccess.make_dir_recursive_absolute(dossier)
	var stamp: String = str(_maintenant())
	var fichier: String = dossier.path_join(stamp + ".txt")
	var f: FileAccess = FileAccess.open(fichier, FileAccess.WRITE)
	if f == null:
		out["error"] = "ecriture impossible : " + fichier
		return out
	f.store_string(contenu)
	f.close()
	out["ok"] = true
	out["version"] = stamp
	return out

func _list_versions(cle: String) -> Array:
	var dossier: String = RACINE.path_join(cle)
	var out: Array = []
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return out
	d.list_dir_begin()
	var f: String = d.get_next()
	while f != "":
		if f.ends_with(".txt"):
			var stamp_s: String = f.substr(0, f.length() - 4)
			var plein: String = dossier.path_join(f)
			var taille: int = 0
			var fd: FileAccess = FileAccess.open(plein, FileAccess.READ)
			if fd != null:
				taille = fd.get_length()
				fd.close()
			out.append({"horodatage": int(stamp_s), "taille": taille, "fichier": plein})
		f = d.get_next()
	d.list_dir_end()
	out.sort_custom(Callable(self, "_par_horodatage"))
	return out

func _par_horodatage(a: Dictionary, b: Dictionary) -> bool:
	return int(a.get("horodatage", 0)) < int(b.get("horodatage", 0))

func list_versions(chemin: String) -> Array:
	if chemin.strip_edges() == "":
		return []
	return _list_versions(_cle(chemin))

func restore(chemin: String, horodatage: int) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "contenu": ""}
	var versions: Array = list_versions(chemin)
	for v in versions:
		var vd: Dictionary = v as Dictionary
		if int(vd.get("horodatage", -1)) == horodatage:
			var f: FileAccess = FileAccess.open(str(vd.get("fichier", "")), FileAccess.READ)
			if f == null:
				out["error"] = "lecture impossible"
				return out
			out["contenu"] = f.get_as_text()
			f.close()
			out["ok"] = true
			return out
	out["error"] = "version introuvable"
	return out

func purge(age_s: int) -> Dictionary:
	var out: Dictionary = {"ok": true, "purgees": 0, "scans": 0}
	var limite: int = _maintenant() - maxi(age_s, 0)
	var d: DirAccess = DirAccess.open(RACINE)
	if d == null:
		return out
	d.list_dir_begin()
	var cle: String = d.get_next()
	while cle != "":
		if d.current_is_dir():
			var versions: Array = _list_versions(cle)
			out["scans"] = int(out["scans"]) + versions.size()
			for v in versions:
				if int((v as Dictionary).get("horodatage", 0)) < limite:
					DirAccess.remove_absolute(str((v as Dictionary).get("fichier", "")))
					out["purgees"] = int(out["purgees"]) + 1
		cle = d.get_next()
	d.list_dir_end()
	return out

func count() -> int:
	var total: int = 0
	var d: DirAccess = DirAccess.open(RACINE)
	if d == null:
		return 0
	d.list_dir_begin()
	var cle: String = d.get_next()
	while cle != "":
		if d.current_is_dir():
			total += _list_versions(cle).size()
		cle = d.get_next()
	d.list_dir_end()
	return total

func clear_all() -> Dictionary:
	var out: Dictionary = {"ok": true, "supprimes": 0}
	var d: DirAccess = DirAccess.open(RACINE)
	if d == null:
		return out
	d.list_dir_begin()
	var cle: String = d.get_next()
	while cle != "":
		if d.current_is_dir():
			var versions: Array = _list_versions(cle)
			for v in versions:
				DirAccess.remove_absolute(str((v as Dictionary).get("fichier", "")))
				out["supprimes"] = int(out["supprimes"]) + 1
			DirAccess.remove_absolute(RACINE.path_join(cle))
		cle = d.get_next()
	d.list_dir_end()
	return out

func report() -> String:
	return "historique : " + str(count()) + " version(s) conservee(s)."
