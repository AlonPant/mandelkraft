# ============================================================================
#  ci/banc_tests.gd - BANC DE TESTS HEADLESS DU SOCLE MANDELKRAFT (CI)
#
#  Charge chaque res://tests/*_test.gd, execute toutes ses methodes test_*,
#  journalise OK/ECHEC par test et sort :
#    0 = tous les tests passent ; 1 = au moins un echec ou script illisible.
#
#  Usage : godot --headless -s ci/banc_tests.gd (a la racine du projet Godot)
#  (ascii pur, sans dependance externe)
#
#  Les tests sont executes a la PREMIERE frame (et non pendant _initialize) :
#  un noeud ajoute a root pendant _initialize n est pas encore dans l arbre
#  (is_inside_tree() == false, multiplayer null), ce qui faisait echouer les
#  tests reseau creant un pair ENet (net_peer.gd).
# ============================================================================
extends SceneTree

func _initialize() -> void:
	process_frame.connect(_lancer_banc)

func _lancer_banc() -> void:
	process_frame.disconnect(_lancer_banc)
	var echecs: int = 0
	var total: int = 0
	var fichiers: PackedStringArray = []
	var dossier := DirAccess.open("res://tests")
	if dossier == null:
		push_error("dossier res://tests introuvable")
		quit(1)
		return
	dossier.list_dir_begin()
	var nom := dossier.get_next()
	while nom != "":
		if not dossier.current_is_dir() and nom.ends_with("_test.gd"):
			fichiers.append("res://tests/" + nom)
		nom = dossier.get_next()
	dossier.list_dir_end()
	fichiers.sort()
	for chemin in fichiers:
		var script: GDScript = load(chemin) as GDScript
		if script == null or not script.can_instantiate():
			print("ECHEC %s : script illisible ou non compilable" % chemin.get_file())
			echecs += 1
			continue
		var inst: Object = script.new()
		for m in inst.get_method_list():
			var nom_m: String = m["name"]
			if not nom_m.begins_with("test_"):
				continue
			total += 1
			var sortie: Variant = inst.call(nom_m)
			if typeof(sortie) != TYPE_STRING:
				print("ECHEC %s : %s -> retour non String (erreur de script ?)" % [chemin.get_file(), nom_m])
				echecs += 1
				continue
			var msg: String = sortie
			if msg == "":
				print("OK   %s : %s" % [chemin.get_file(), nom_m])
			else:
				print("ECHEC %s : %s -> %s" % [chemin.get_file(), nom_m, msg])
				echecs += 1
	print("TOTAL : %d tests, %d echecs" % [total, echecs])
	quit(1 if echecs > 0 else 0)
