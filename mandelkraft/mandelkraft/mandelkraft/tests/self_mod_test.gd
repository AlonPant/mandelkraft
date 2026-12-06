extends RefCounted
## tests de SelfMod : export zip d un projet non compile (dossier .godot
## ignore) + aller-retour sauvegarde / restauration. aucun reseau.

const TMP_DIR: String = "user://tmp_selfmod_test/"

func _clean() -> void:
	DirAccess.remove_absolute(TMP_DIR + "projet/project.godot")
	DirAccess.remove_absolute(TMP_DIR + "projet/scripts/main.gd")
	DirAccess.remove_absolute(TMP_DIR + "projet/.godot/cache.txt")
	DirAccess.remove_absolute(TMP_DIR + "projet/.godot")
	DirAccess.remove_absolute(TMP_DIR + "projet/scripts")
	DirAccess.remove_absolute(TMP_DIR + "projet")
	DirAccess.remove_absolute(TMP_DIR + "sortie/out.zip")
	DirAccess.remove_absolute(TMP_DIR + "sortie")
	DirAccess.remove_absolute(TMP_DIR)

func _setup() -> void:
	_clean()
	DirAccess.make_dir_recursive_absolute(TMP_DIR + "projet/scripts")
	DirAccess.make_dir_recursive_absolute(TMP_DIR + "projet/.godot")
	DirAccess.make_dir_recursive_absolute(TMP_DIR + "sortie")
	var f1: FileAccess = FileAccess.open(TMP_DIR + "projet/project.godot", FileAccess.WRITE)
	f1.store_string("config_version=5\n")
	f1.close()
	var f2: FileAccess = FileAccess.open(TMP_DIR + "projet/scripts/main.gd", FileAccess.WRITE)
	f2.store_string("extends Node\n")
	f2.close()
	var f3: FileAccess = FileAccess.open(TMP_DIR + "projet/.godot/cache.txt", FileAccess.WRITE)
	f3.store_string("cache")
	f3.close()

func test_export_zip() -> String:
	_setup()
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/self_mod.gd").new()
	var r: Dictionary = m.call("export_project", TMP_DIR + "projet", TMP_DIR + "sortie/out.zip")
	var ok_flag: bool = bool(r.get("ok", false))
	var files: int = int(r.get("files", 0))
	var exists: bool = FileAccess.file_exists(TMP_DIR + "sortie/out.zip")
	_clean()
	if not ok_flag:
		return "export attendu ok : " + str(r.get("error", ""))
	if files != 2:
		return "2 fichiers attendus dans le zip (dossier .godot ignore), obtenu : " + str(files)
	if not exists:
		return "le zip devrait exister sur le disque"
	return ""

func test_export_refus_source_vide() -> String:
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/self_mod.gd").new()
	var r: Dictionary = m.call("export_project", "", TMP_DIR + "sortie/out.zip")
	_clean()
	if bool(r.get("ok", false)):
		return "un export sans source doit etre refuse"
	if str(r.get("error", "")) == "":
		return "une erreur explicite est attendue"
	return ""

func test_backup_roundtrip() -> String:
	_setup()
	var target: String = TMP_DIR + "projet/scripts/main.gd"
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/self_mod.gd").new()
	var b: Dictionary = m.call("make_backup", target)
	if not bool(b.get("ok", false)):
		_clean()
		return "sauvegarde attendue ok : " + str(b.get("error", ""))
	var wf: FileAccess = FileAccess.open(target, FileAccess.WRITE)
	wf.store_string("extends Node2D\n")
	wf.close()
	var r: Dictionary = m.call("restore_last", target)
	var content: String = FileAccess.get_file_as_string(target)
	_clean()
	if not bool(r.get("ok", false)):
		return "restauration attendue ok : " + str(r.get("error", ""))
	if content != "extends Node\n":
		return "le contenu restaure devrait etre le contenu original"
	return ""

func test_backup_chemin_vide() -> String:
	var m: RefCounted = load("res://addons/mandelkrafter/ai/tools/self_mod.gd").new()
	var r: Dictionary = m.call("make_backup", "")
	if bool(r.get("ok", false)):
		return "une sauvegarde sans chemin doit etre refusee"
	if str(r.get("error", "")) == "":
		return "une erreur explicite est attendue"
	return ""
