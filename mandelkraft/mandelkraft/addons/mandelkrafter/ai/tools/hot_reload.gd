class_name HotReload
extends RefCounted

# Rechargement a chaud des scripts .gd : instantanes mtime + taille,
# detection des modifications/ajouts/suppressions, plan de
# rechargement dans l ordre des dependances, tick periodique avec
# anti-rebond integre, sauvegarde .bak avant chaque rechargement,
# restauration du dernier etat, statistiques et historique plafonne.

const PLAFOND_HISTO: int = 32

var delai_ms: int = 500
var dernier_tick_ms: int = -2147483648
var historique: Array = []
var nb_ok: int = 0
var nb_echecs: int = 0
var _snap: Dictionary = {}

func snapshot(racine: String) -> Dictionary:
	var res: Dictionary = {}
	_snapshot_rec(racine, 0, res)
	return res

func _snapshot_rec(dossier: String, profondeur: int, res: Dictionary) -> void:
	if profondeur > 6:
		return
	if not DirAccess.dir_exists_absolute(dossier):
		return
	var dir: DirAccess = DirAccess.open(dossier)
	if dir == null:
		return
	dir.list_dir_begin()
	var nom: String = dir.get_next()
	while nom != "":
		var chemin: String = dossier.path_join(nom)
		if dir.current_is_dir():
			if not nom.begins_with("."):
				_snapshot_rec(chemin, profondeur + 1, res)
		elif nom.ends_with(".gd"):
			var taille: int = 0
			var f: FileAccess = FileAccess.open(chemin, FileAccess.READ)
			if f != null:
				taille = int(f.get_length())
				f.close()
			res[chemin] = str(FileAccess.get_modified_time(chemin)) + ":" + str(taille)
		nom = dir.get_next()
	dir.list_dir_end()

func changes(snap: Dictionary, racine: String) -> Dictionary:
	var courant: Dictionary = snapshot(racine)
	var modifies: Array = []
	var ajoutes: Array = []
	var supprimes: Array = []
	var cles: Array = courant.keys()
	cles.sort()
	for i: int in range(cles.size()):
		var cle: String = String(cles[i])
		if snap.has(cle):
			if String(snap[cle]) != String(courant[cle]):
				modifies.append(cle)
		else:
			ajoutes.append(cle)
	var anciennes: Array = snap.keys()
	for i: int in range(anciennes.size()):
		var cle2: String = String(anciennes[i])
		if not courant.has(cle2):
			supprimes.append(cle2)
	return {"modifies": modifies, "ajoutes": ajoutes, "supprimes": supprimes}

func debounce_ok(dernier: int, maintenant: int, delai: int) -> bool:
	return maintenant - dernier >= delai

func tick(maintenant_ms: int, racine: String, dependances: Dictionary) -> Dictionary:
	if _snap.is_empty():
		_snap = snapshot(racine)
		dernier_tick_ms = maintenant_ms
		return {"tick": true, "premier": true, "plan": PackedStringArray()}
	if not debounce_ok(dernier_tick_ms, maintenant_ms, delai_ms):
		return {"tick": false, "plan": PackedStringArray()}
	dernier_tick_ms = maintenant_ms
	var ch: Dictionary = changes(_snap, racine)
	var ordre: PackedStringArray = plan(ch, dependances)
	_snap = snapshot(racine)
	return {"tick": true, "premier": false, "plan": ordre, "changes": ch}

func plan(ch: Dictionary, dependances: Dictionary) -> PackedStringArray:
	var modifies: Dictionary = {}
	var mods: Array = ch.get("modifies", [])
	for i: int in range(mods.size()):
		modifies[String(mods[i])] = 1
	var ajoutes: Array = ch.get("ajoutes", [])
	for i: int in range(ajoutes.size()):
		modifies[String(ajoutes[i])] = 1
	var ordre: PackedStringArray = PackedStringArray()
	var restants: Dictionary = modifies.duplicate()
	var garde: int = 0
	while restants.size() > 0 and garde < 64:
		garde += 1
		var progres: bool = false
		var cles: Array = restants.keys()
		cles.sort()
		for i: int in range(cles.size()):
			var cle: String = String(cles[i])
			if _dependances_ok(cle, ordre, modifies, dependances):
				ordre.append(cle)
				restants.erase(cle)
				progres = true
		if not progres:
			var cles2: Array = restants.keys()
			cles2.sort()
			for i: int in range(cles2.size()):
				ordre.append(String(cles2[i]))
			restants.clear()
	return ordre

func _dependances_ok(cle: String, ordre: PackedStringArray, modifies: Dictionary, dependances: Dictionary) -> bool:
	var deps: Array = dependances.get(cle, [])
	for i: int in range(deps.size()):
		var d: String = String(deps[i])
		if modifies.has(d) and not ordre.has(d):
			return false
	return true

func recharger(chemin: String) -> Dictionary:
	if not FileAccess.file_exists(chemin):
		_noter(false, chemin, "fichier absent")
		return {"ok": false, "error": "fichier absent"}
	_sauvegarder_avant(chemin)
	var scr: Resource = load(chemin)
	if scr == null:
		_noter(false, chemin, "chargement echoue")
		return {"ok": false, "error": "chargement echoue"}
	if scr is GDScript:
		var g: GDScript = scr
		g.take_over_path(chemin)
		if g.reload() != OK:
			_noter(false, chemin, "rechargement refuse")
			return {"ok": false, "error": "rechargement refuse"}
	_noter(true, chemin, "")
	return {"ok": true, "chemin": chemin}

func _sauvegarder_avant(chemin: String) -> void:
	var src: FileAccess = FileAccess.open(chemin, FileAccess.READ)
	if src == null:
		return
	var contenu: String = src.get_as_text()
	src.close()
	var dst: FileAccess = FileAccess.open(chemin + ".bak", FileAccess.WRITE)
	if dst == null:
		return
	dst.store_string(contenu)
	dst.close()

func restore_dernier(chemin: String) -> Dictionary:
	var bak: String = chemin + ".bak"
	if not FileAccess.file_exists(bak):
		return {"ok": false, "error": "aucune sauvegarde"}
	var src: FileAccess = FileAccess.open(bak, FileAccess.READ)
	if src == null:
		return {"ok": false, "error": "lecture bak impossible"}
	var contenu: String = src.get_as_text()
	src.close()
	var dst: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	if dst == null:
		return {"ok": false, "error": "ecriture impossible"}
	dst.store_string(contenu)
	dst.close()
	return {"ok": true, "chemin": chemin}

func _noter(ok: bool, chemin: String, erreur: String) -> void:
	if ok:
		nb_ok += 1
	else:
		nb_echecs += 1
	historique.append({"chemin": chemin, "ok": ok, "erreur": erreur, "heure": Time.get_ticks_msec()})
	while historique.size() > PLAFOND_HISTO:
		historique.pop_at(0)
