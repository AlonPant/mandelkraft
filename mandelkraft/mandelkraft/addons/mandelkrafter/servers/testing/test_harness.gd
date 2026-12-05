extends SceneTree
## Harnais de tests headless de mandelkraft. scanne res://tests/, charge
## chaque script *_test.gd, instancie, appelle toutes les methodes test_ ;
## chaque methode renvoie "" (succes) ou un message d erreur. quit(1) si au
## moins un echec, quit(0) sinon. v6.27 : le bilan complet est aussi emis
## sur stdout en une ligne "RAPPORT_JSON {total, passes, echecs, echoues}"
## pour re-injection immediate dans l invite de l agent (rapport JSON
## structure, sans intervention humaine). s execute via :
## godot --headless --path <projet> -s res://servers/testing/test_harness.gd
## pas de class_name : ce script ne vit que par la ligne de commande.

func _init() -> void:
	var dir_path: String = "res://tests"
	var files: PackedStringArray = PackedStringArray()
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir != null:
		dir.list_dir_begin()
		var file_name: String = dir.get_next()
		while file_name != "":
			if not dir.current_is_dir() and file_name.ends_with("_test.gd"):
				files.append(file_name)
			file_name = dir.get_next()
		dir.list_dir_end()
	files.sort()
	var total: int = 0
	var passed: int = 0
	var echoues: Array = []
	for f in files:
		var script_path: String = dir_path + "/" + str(f)
		var script: GDScript = load(script_path)
		if script == null:
			print("ECHEC " + str(f) + " : chargement impossible")
			echoues.append({"fichier": str(f), "test": "", "message": "chargement impossible"})
			total += 1
			continue
		var instance: RefCounted = script.new()
		if instance == null:
			print("ECHEC " + str(f) + " : instanciation impossible")
			echoues.append({"fichier": str(f), "test": "", "message": "instanciation impossible"})
			total += 1
			continue
		var methods: Array = script.get_script_method_list()
		for method in methods:
			var mname: String = str(method["name"])
			if not mname.begins_with("test_"):
				continue
			total += 1
			var res: Variant = instance.call(mname)
			if typeof(res) == TYPE_STRING and str(res) == "":
				passed += 1
				print("PASS " + str(f) + " :: " + mname)
			else:
				var msg: String = str(res)
				print("ECHEC " + str(f) + " :: " + mname + " : " + msg)
				echoues.append({"fichier": str(f), "test": mname, "message": msg})
	if total == 0:
		print("BILAN : aucun test trouve dans res://tests/ (fichiers *_test.gd, methodes test_)")
		quit(0)
		return
	var rapport: Dictionary = {"total": total, "passes": passed, "echecs": total - passed, "echoues": echoues}
	print("RAPPORT_JSON " + JSON.stringify(rapport))
	print("BILAN : " + str(passed) + "/" + str(total) + " tests passes")
	if passed < total:
		quit(1)
		return
	quit(0)
