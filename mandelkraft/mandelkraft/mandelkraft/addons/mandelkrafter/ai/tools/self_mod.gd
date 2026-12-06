class_name SelfMod
extends RefCounted
## SelfMod : export de projets Godot NON compiles + auto-modification de
## l IDE avec filet de sauvegarde.
##  - export_project(source_dir, dest_zip) : empaquette l arborescence
##    source (projet Godot quelconque, sources seules) en .zip via
##    ZIPPacker ; le dossier cache .godot est ignore. le zip obtenu se
##    reimporte tel quel dans le gestionnaire de projets Godot.
##  - make_backup(target_path) : copie horodatee dans user://self_backup/
##    AVANT toute ecriture sur un script de l IDE.
##  - restore_last(target_path) : restaure la sauvegarde la plus recente
##    du fichier (retour arriere ; AICmd n ecrit un patch que si tous les
##    segments correspondent, la sauvegarde couvre les cas limites).
## pur refcounted : utilisable depuis un thread du pool. typage strict.

const SKIP_DIR: String = ".godot"
const BACKUP_DIR: String = "user://self_backup"
const MAX_DEPTH: int = 12

func export_project(source_dir: String, dest_zip: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "path": "", "files": 0}
	var src: String = source_dir.strip_edges()
	var dst: String = dest_zip.strip_edges()
	if src == "" or dst == "":
		out["error"] = "source ou destination vide"
		return out
	var dir: DirAccess = DirAccess.open(src)
	if dir == null:
		out["error"] = "dossier source introuvable : " + src
		return out
	var parent: String = dst.get_base_dir()
	if parent != "":
		DirAccess.make_dir_recursive_absolute(parent)
		if not DirAccess.dir_exists_absolute(parent):
			out["error"] = "creation du dossier destination impossible : " + parent
			return out
	var zip: ZIPPacker = ZIPPacker.new()
	var err: int = zip.open(dst, ZIPPacker.APPEND_CREATE)
	if err != OK:
		out["error"] = "creation du zip impossible (" + str(err) + ") : " + dst
		return out
	var counter: Dictionary = {"files": 0}
	_walk(src, src, zip, counter, 0)
	zip.close()
	out["ok"] = true
	out["path"] = dst
	out["files"] = int(counter["files"])
	return out

func _walk(root: String, current: String, zip: ZIPPacker, counter: Dictionary, depth: int) -> void:
	if depth > MAX_DEPTH:
		return
	var dir: DirAccess = DirAccess.open(current)
	if dir == null:
		return
	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while entry != "":
		if entry != "." and entry != "..":
			var full: String = current.path_join(entry)
			if dir.current_is_dir():
				if entry != SKIP_DIR:
					_walk(root, full, zip, counter, depth + 1)
			else:
				var rel: String = full.substr(root.length())
				if rel.begins_with("/"):
					rel = rel.substr(1)
				if zip.start_file(rel) == OK:
					var bytes: PackedByteArray = FileAccess.get_file_as_bytes(full)
					zip.write_file(bytes)
					zip.close_file()
					counter["files"] = int(counter["files"]) + 1
		entry = dir.get_next()
	dir.list_dir_end()

func make_backup(target_path: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "backup": ""}
	var target: String = target_path.strip_edges()
	if target == "":
		out["error"] = "chemin cible vide"
		return out
	# confinement v6.8.1 : la cible doit rester dans les racines autorisees
	# (module liveops ; sans lui, comportement historique conserve).
	var guard_path: String = "res://addons/mandelkrafter/ai/tools/path_guard.gd"
	if ResourceLoader.exists(guard_path):
		var guard: RefCounted = load(guard_path).new()
		var g_res: Dictionary = guard.call("check_write", target, PackedStringArray(["res://", "user://ia/"]))
		if not bool(g_res.get("ok", false)):
			out["error"] = str(g_res.get("error", ""))
			return out
	var original: PackedByteArray = FileAccess.get_file_as_bytes(target)
	if original.size() == 0:
		out["error"] = "fichier cible introuvable ou vide : " + target
		return out
	DirAccess.make_dir_recursive_absolute(BACKUP_DIR)
	if not DirAccess.dir_exists_absolute(BACKUP_DIR):
		out["error"] = "creation du dossier de sauvegarde impossible"
		return out
	var stamp: String = Time.get_datetime_string_from_system()
	stamp = stamp.replace(":", "").replace("-", "").replace("T", "_")
	var base: String = target.get_file()
	var backup_path: String = BACKUP_DIR + "/" + base + "_" + stamp + ".bak"
	var wf: FileAccess = FileAccess.open(backup_path, FileAccess.WRITE)
	if wf == null:
		out["error"] = "ecriture de la sauvegarde impossible : " + backup_path
		return out
	wf.store_buffer(original)
	wf.close()
	out["ok"] = true
	out["backup"] = backup_path
	return out

func restore_last(target_path: String) -> Dictionary:
	var out: Dictionary = {"ok": false, "error": "", "backup": ""}
	var target: String = target_path.strip_edges()
	if target == "":
		out["error"] = "chemin cible vide"
		return out
	var base: String = target.get_file()
	var dir: DirAccess = DirAccess.open(BACKUP_DIR)
	if dir == null:
		out["error"] = "aucune sauvegarde disponible"
		return out
	var best: String = ""
	var best_stamp: String = ""
	var prefix: String = base + "_"
	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while entry != "":
		if entry != "." and entry != ".." and not dir.current_is_dir():
			if entry.begins_with(prefix) and entry.ends_with(".bak"):
				var stamp: String = entry.substr(prefix.length(), entry.length() - prefix.length() - 4)
				if stamp > best_stamp:
					best_stamp = stamp
					best = BACKUP_DIR + "/" + entry
		entry = dir.get_next()
	dir.list_dir_end()
	if best == "":
		out["error"] = "aucune sauvegarde trouvee pour : " + base
		return out
	var bytes: PackedByteArray = FileAccess.get_file_as_bytes(best)
	var wf: FileAccess = FileAccess.open(target, FileAccess.WRITE)
	if wf == null:
		out["error"] = "restauration impossible (ecriture refusee) : " + target
		return out
	wf.store_buffer(bytes)
	wf.close()
	out["ok"] = true
	out["backup"] = best
	return out
