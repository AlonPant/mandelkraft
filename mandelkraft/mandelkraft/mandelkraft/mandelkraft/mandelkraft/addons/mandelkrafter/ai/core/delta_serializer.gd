class_name DeltaSerializer
extends RefCounted

## serialisation delta des modifications de projet : instantanes par
## empreinte de contenu (chemin relatif -> sha256), delta entre deux
## instantanes (ajouts, suppressions, modifications), persistance
## atomique des deltas user://ia/deltas/delta_<tag>.json (tmp puis
## rename), plafond 32 deltas avec rotation par tag lexicographique.
## contrainte 1 Go libre : seuls les changements d etat sont stockes,
## jamais l arborescence complete.

const MAX_DELTAS: int = 32
const SKIP_DIRS: Array = [".godot", ".git", "workspace"]
const MAX_DEPTH: int = 6

var deltas_dir: String = "user://ia/deltas"

func snapshot(root: String) -> Dictionary:
	## instantane {chemin relatif: empreinte sha256} des fichiers suivis
	## (.gd, .json, .tscn, .cfg) sous root. dossier absent = instantane
	## vide (jamais d erreur bloquante).
	var out: Dictionary = {}
	_scan(root, root, out, 0)
	return out

func _scan(base: String, dir: String, out: Dictionary, depth: int) -> void:
	## parcours pur, sans thread OS, profondeur bornee.
	if depth > MAX_DEPTH:
		return
	var d: DirAccess = DirAccess.open(dir)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		if nom != "." and nom != "..":
			var chemin: String = dir.path_join(nom)
			if d.current_is_dir():
				if not SKIP_DIRS.has(nom):
					_scan(base, chemin, out, depth + 1)
			elif _is_tracked(nom):
				var empreinte: String = FileAccess.get_sha256(chemin)
				if empreinte != "":
					out[str(chemin.trim_prefix(base))] = empreinte
		nom = d.get_next()
	d.list_dir_end()

func _is_tracked(nom: String) -> bool:
	## extensions suivies par les instantanes.
	return nom.ends_with(".gd") or nom.ends_with(".json") or nom.ends_with(".tscn") or nom.ends_with(".cfg")

func delta(ancien: Dictionary, nouveau: Dictionary) -> Dictionary:
	## delta entre deux instantanes : added (present ici seul), removed
	## (present la seul), changed (empreinte differente).
	var added: Array = []
	var removed: Array = []
	var changed: Array = []
	for cle in nouveau.keys():
		if not ancien.has(cle):
			added.append(cle)
		elif str(ancien[cle]) != str(nouveau[cle]):
			changed.append(cle)
	for cle in ancien.keys():
		if not nouveau.has(cle):
			removed.append(cle)
	return {"added": added, "removed": removed, "changed": changed}

func save_delta(tag: String, snap: Dictionary, del: Dictionary) -> Dictionary:
	## persiste un delta horodate (ecriture atomique tmp puis rename,
	## plafond MAX_DELTAS avec rotation par tag lexicographique).
	var t: String = tag.strip_edges()
	if t == "" or t.contains("/") or t.contains("\\") or t.contains(".."):
		return {"ok": false, "error": "tag invalide (vide ou chemin)"}
	_ensure_dir()
	var payload: Dictionary = {"tag": t, "date": Time.get_datetime_string_from_system(false, true), "added": del.get("added", []), "removed": del.get("removed", []), "changed": del.get("changed", []), "snap": snap}
	var final: String = deltas_dir.path_join("delta_" + t + ".json")
	var tmp: String = final + ".tmp"
	var f: FileAccess = FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "error": "ecriture impossible"}
	f.store_string(JSON.stringify(payload))
	f.close()
	if FileAccess.file_exists(final):
		DirAccess.remove_absolute(final)
	if DirAccess.rename_absolute(tmp, final) != OK:
		return {"ok": false, "error": "renommage atomique impossible"}
	_rotate()
	return {"ok": true, "path": final}

func load_delta(tag: String) -> Dictionary:
	## charge un delta persiste (validation typeof avant tout cast :
	## fichier corrompu = erreur explicite, jamais de crash).
	var final: String = deltas_dir.path_join("delta_" + tag.strip_edges() + ".json")
	if not FileAccess.file_exists(final):
		return {"ok": false, "error": "delta inconnu : " + tag}
	var f: FileAccess = FileAccess.open(final, FileAccess.READ)
	if f == null:
		return {"ok": false, "error": "lecture impossible"}
	var data: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(data) != TYPE_DICTIONARY:
		return {"ok": false, "error": "delta corrompu"}
	return {"ok": true, "delta": data}

func list_deltas() -> Array:
	## tags des deltas persistes, tries par ordre lexicographique
	## croissant (les plus anciens d abord).
	var out: Array = []
	var d: DirAccess = DirAccess.open(deltas_dir)
	if d == null:
		return out
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		if nom.begins_with("delta_") and nom.ends_with(".json"):
			out.append(nom.trim_prefix("delta_").trim_suffix(".json"))
		nom = d.get_next()
	d.list_dir_end()
	out.sort()
	return out

func count() -> int:
	## nombre de deltas persistes.
	return list_deltas().size()

func remove_delta(tag: String) -> bool:
	## supprime un delta persiste. inconnu = false.
	var final: String = deltas_dir.path_join("delta_" + tag.strip_edges() + ".json")
	if not FileAccess.file_exists(final):
		return false
	DirAccess.remove_absolute(final)
	return true

func _rotate() -> void:
	## rotation : les tags les plus anciens (ordre lexicographique) partent
	## d abord au-dela du plafond.
	var tags: Array = list_deltas()
	while tags.size() > MAX_DELTAS:
		remove_delta(str(tags[0]))
		tags.pop_at(0)

func _ensure_dir() -> void:
	## cree le dossier des deltas si absent.
	if not DirAccess.dir_exists_absolute(deltas_dir):
		DirAccess.make_dir_recursive_absolute(deltas_dir)
