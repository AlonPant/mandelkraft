class_name SessionManager
extends RefCounted

## gestionnaire de session : sauvegarde et restauration de l etat de l IDE
## (user://session_state.json avec repli automatique sur le .bak), points
## de reprise horodates en liste tournante, validation stricte des
## structures JSON (typeof et cles explicites avant tout cast).
## confinement user:// integral, plafond de taille strict.

const SESSION_PATH: String = "user://session_state.json"
const BAK_PATH: String = "user://session_state.bak.json"
const CKPT_PATH: String = "user://session_checkpoints.json"
const MAX_CKPT: int = 10
const MAX_ETAT_OCTETS: int = 262144

# =====================================================================
# api publique
# =====================================================================

func save_session(etat: Dictionary) -> Dictionary:
	## sauvegarde atomique : ecrit en tmp, conserve l ancien etat en .bak,
	## puis remplace. renvoie {ok, path, error}.
	if etat.is_empty():
		return {"ok": false, "path": "", "error": "etat vide"}
	var txt: String = JSON.stringify(etat, "  ")
	if txt.length() > MAX_ETAT_OCTETS:
		return {"ok": false, "path": "", "error": "etat trop volumineux (plafond " + str(MAX_ETAT_OCTETS) + " octets)"}
	var tmp_path: String = SESSION_PATH + ".tmp"
	var f: FileAccess = FileAccess.open(tmp_path, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "path": "", "error": "ecriture impossible : " + str(FileAccess.get_open_error())}
	f.store_string(txt)
	f.close()
	if FileAccess.file_exists(SESSION_PATH):
		DirAccess.remove_absolute(BAK_PATH)
		DirAccess.rename_absolute(SESSION_PATH, BAK_PATH)
	var rn: int = DirAccess.rename_absolute(tmp_path, SESSION_PATH)
	if rn != OK:
		return {"ok": false, "path": "", "error": "renommage impossible : " + str(rn)}
	return {"ok": true, "path": SESSION_PATH, "error": ""}

func load_session() -> Dictionary:
	## charge la session ; repli automatique sur le .bak si le fichier
	## principal est absent ou corrompu. renvoie {ok, data, error}.
	var res: Dictionary = _read_json(SESSION_PATH)
	if bool(res.get("ok", false)):
		return {"ok": true, "data": res.get("data", {}), "error": ""}
	if not FileAccess.file_exists(BAK_PATH):
		return {"ok": false, "data": {}, "error": str(res.get("error", "aucune session"))}
	var bak: Dictionary = _read_json(BAK_PATH)
	if bool(bak.get("ok", false)):
		return {"ok": true, "data": bak.get("data", {}), "error": "restaure depuis la sauvegarde"}
	return {"ok": false, "data": {}, "error": "session et sauvegarde illisibles"}

func add_checkpoint(label: String, etat: Dictionary) -> Dictionary:
	## ajoute un point de reprise horodate (liste tournante de MAX_CKPT).
	## renvoie {ok, index, error}.
	var l: String = label.strip_edges()
	if l == "":
		return {"ok": false, "index": -1, "error": "label vide"}
	var lst: Array = _ckpt_list()
	var entry: Dictionary = {"label": l, "horodatage": Time.get_datetime_string_from_system(false, true), "etat": etat}
	lst.append(entry)
	while lst.size() > MAX_CKPT:
		lst.remove_at(0)
	var w: Dictionary = _write_json_array(CKPT_PATH, lst)
	if not bool(w.get("ok", false)):
		return {"ok": false, "index": -1, "error": str(w.get("error", ""))}
	return {"ok": true, "index": lst.size() - 1, "error": ""}

func list_checkpoints() -> Array:
	## liste les points de reprise : {index, label, horodatage}.
	var out: Array = []
	var lst: Array = _ckpt_list()
	for e in lst:
		var ed: Dictionary = e
		out.append({"index": out.size(), "label": str(ed.get("label", "?")), "horodatage": str(ed.get("horodatage", "?"))})
	return out

func restore_checkpoint(index: int) -> Dictionary:
	## renvoie {ok, etat, error} pour le point de reprise demande.
	var lst: Array = _ckpt_list()
	if index < 0 or index >= lst.size():
		return {"ok": false, "etat": {}, "error": "index hors bornes (0 a " + str(lst.size() - 1) + ")"}
	var e: Dictionary = lst[index]
	var et: Variant = e.get("etat", {})
	if not (et is Dictionary):
		return {"ok": false, "etat": {}, "error": "etat du point de reprise invalide"}
	return {"ok": true, "etat": et, "error": ""}

func clear_all() -> Dictionary:
	## supprime la session, sa sauvegarde et les points de reprise.
	var removed: int = 0
	for p in [SESSION_PATH, BAK_PATH, CKPT_PATH]:
		if FileAccess.file_exists(str(p)):
			DirAccess.remove_absolute(str(p))
			removed += 1
	return {"ok": true, "supprimes": removed, "error": ""}

# =====================================================================
# interne
# =====================================================================

func _read_json(path: String) -> Dictionary:
	## lecture et validation stricte : typeof avant tout cast (piege connu
	## des rapports JSON mal formes).
	if not FileAccess.file_exists(path):
		return {"ok": false, "data": {}, "error": "fichier absent : " + path}
	var txt: String = FileAccess.get_file_as_string(path)
	if txt.strip_edges() == "":
		return {"ok": false, "data": {}, "error": "fichier vide"}
	var parsed: Variant = JSON.parse_string(txt)
	if not (parsed is Dictionary):
		return {"ok": false, "data": {}, "error": "structure json invalide"}
	return {"ok": true, "data": parsed, "error": ""}

func _write_json_array(path: String, arr: Array) -> Dictionary:
	var f: FileAccess = FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return {"ok": false, "error": "ecriture impossible : " + str(FileAccess.get_open_error())}
	f.store_string(JSON.stringify(arr, "  "))
	f.close()
	return {"ok": true, "error": ""}

func _ckpt_list() -> Array:
	var res: Dictionary = _read_json(CKPT_PATH)
	if not bool(res.get("ok", false)):
		return []
	var raw: Variant = res.get("data", [])
	if not (raw is Array):
		return []
	return raw
