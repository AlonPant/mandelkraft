class_name BackupRotator
extends RefCounted

## sauvegardes horodatees d un dossier avec rotation : snapshot, list,
## restore, prune ; copie recursive bornee (profondeur 6, plafond 512
## fichiers, exclusions .godot/.git/*.bak/*.tmp/dossiers caches) ; les
## snapshots d un nom sont gardes aux 10 derniers. aucun reseau, aucun arbre
## de scene.

const PROFONDEUR_MAX: int = 6
const PLAFOND_FICHIERS: int = 512
const ROTATION: int = 10

var racine: String = "user://ia/backups"

func _stamp() -> String:
	var d: Dictionary = Time.get_datetime_dict_from_system()
	var base: String = "%04d%02d%02d_%02d%02d%02d" % [int(d.get("year", 0)), int(d.get("month", 0)), int(d.get("day", 0)), int(d.get("hour", 0)), int(d.get("minute", 0)), int(d.get("second", 0))]
	return base + "_" + "%010d" % (Time.get_ticks_usec() % 10000000000)

func _scan(dossier: String, base: String, profondeur: int, out: Array) -> int:
	if profondeur > PROFONDEUR_MAX or out.size() >= PLAFOND_FICHIERS:
		return out.size()
	var d: DirAccess = DirAccess.open(dossier)
	if d == null:
		return out.size()
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		if not nom.begins_with("."):
			var plein: String = dossier.path_join(nom)
			var relatif: String = plein.substr(base.length())
			if d.current_is_dir():
				if nom != ".godot" and nom != ".git":
					_scan(plein, base, profondeur + 1, out)
			else:
				if not nom.ends_with(".bak") and not nom.ends_with(".tmp"):
					if out.size() < PLAFOND_FICHIERS:
						out.append({"rel": relatif, "plein": plein})
		nom = d.get_next()
	d.list_dir_end()
	return out.size()

func snapshot(dossier: String, nom: String) -> Dictionary:
	if nom.strip_edges() == "" or not nom.is_valid_filename():
		return {"ok": false, "error": "nom de sauvegarde invalide", "stamp": "", "total": 0}
	var src: DirAccess = DirAccess.open(dossier)
	if src == null:
		return {"ok": false, "error": "dossier source absent : " + dossier, "stamp": "", "total": 0}
	var fichiers: Array = []
	_scan(dossier, dossier, 0, fichiers)
	if fichiers.is_empty():
		return {"ok": false, "error": "dossier source vide (rien a sauvegarder)", "stamp": "", "total": 0}
	var stamp: String = _stamp()
	var dest_dir: String = racine.path_join(nom).path_join(stamp)
	var total: int = 0
	for e in fichiers:
		var f: Dictionary = e
		var cible: String = dest_dir + str(f.get("rel", ""))
		DirAccess.make_dir_recursive_absolute(cible.get_base_dir())
		var erreur: Error = DirAccess.copy_absolute(str(f.get("plein", "")), cible)
		if erreur == OK:
			total += 1
	var manifeste: Dictionary = {"nom": nom, "stamp": stamp, "total": total, "fichiers": []}
	for e in fichiers:
		var f2: Dictionary = e
		var taille: int = 0
		var fa: FileAccess = FileAccess.open(str(f2.get("plein", "")), FileAccess.READ)
		if fa != null:
			taille = fa.get_length()
			fa.close()
		manifeste["fichiers"].append({"chemin": str(f2.get("rel", "")), "taille": taille})
	var fm: FileAccess = FileAccess.open(dest_dir.path_join("manifeste.json"), FileAccess.WRITE)
	if fm != null:
		fm.store_string(JSON.stringify(manifeste))
		fm.close()
	prune(nom, ROTATION)
	return {"ok": true, "error": "", "stamp": stamp, "total": total}

func list(nom: String) -> Array:
	var sorties: Array = []
	var d: DirAccess = DirAccess.open(racine.path_join(nom))
	if d == null:
		return sorties
	d.list_dir_begin()
	var s: String = d.get_next()
	while s != "":
		if d.current_is_dir() and not s.begins_with("."):
			sorties.append(s)
		s = d.get_next()
	d.list_dir_end()
	sorties.sort()
	sorties.reverse()
	return sorties

func restore(nom: String, stamp: String, dest: String) -> Dictionary:
	var src_dir: String = racine.path_join(nom).path_join(stamp)
	var d: DirAccess = DirAccess.open(src_dir)
	if d == null:
		return {"ok": false, "error": "snapshot absent : " + nom + "/" + stamp, "total": 0}
	var fichiers: Array = []
	_scan(src_dir, src_dir, 0, fichiers)
	var total: int = 0
	for e in fichiers:
		var f: Dictionary = e
		if str(f.get("rel", "")) == "/manifeste.json":
			continue
		var cible: String = dest + str(f.get("rel", ""))
		DirAccess.make_dir_recursive_absolute(cible.get_base_dir())
		var erreur: Error = DirAccess.copy_absolute(str(f.get("plein", "")), cible)
		if erreur == OK:
			total += 1
	return {"ok": true, "error": "", "total": total}

func prune(nom: String, garder: int) -> int:
	var snaps: Array = list(nom)
	var supprimes: int = 0
	var i: int = garder
	while i < snaps.size():
		var chemin: String = racine.path_join(nom).path_join(str(snaps[i]))
		_rmpath(chemin)
		supprimes += 1
		i += 1
	return supprimes

func _rmpath(chemin: String) -> void:
	var d: DirAccess = DirAccess.open(chemin)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		var cible: String = chemin.path_join(nom)
		if d.current_is_dir():
			_rmpath(cible)
		else:
			DirAccess.remove_absolute(cible)
		nom = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(chemin)

func report() -> String:
	var noms: Array = []
	var d: DirAccess = DirAccess.open(racine)
	if d != null:
		d.list_dir_begin()
		var s: String = d.get_next()
		while s != "":
			if d.current_is_dir() and not s.begins_with("."):
				noms.append(s + " (" + str(list(s).size()) + " snapshot(s))")
			s = d.get_next()
		d.list_dir_end()
		noms.sort()
	return "sauvegardes dans " + racine + " : " + (", ".join(noms) if noms.size() > 0 else "aucune")
