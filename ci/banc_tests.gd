# ============================================================================
#  ci/banc_tests.gd - BANC DE TESTS HEADLESS DU SOCLE MANDELKRAFT (CI) - v2
#
#  Charge chaque res://tests/*_test.gd, execute toutes ses methodes test_*,
#  journalise OK/ECHEC par test et sort :
#    0 = tous les tests passent ; 1 = au moins un echec ou script illisible.
#
#  NOUVEAUTES v2 (durcissement) :
#    - banc vide (0 fichier *_test.gd) = ECHEC (plus de pass fallacieux) ;
#    - script sans aucune methode test_* = ECHEC (plus de pass silencieux) ;
#    - duree mesuree par test, marqueur (LENT : N ms) au-dela de 5000 ms ;
#    - recapitulatif par fichier (RECAP) + liste des fichiers en echec.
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

const SEUIL_LENT_MS: int = 5000

func _initialize() -> void:
	process_frame.connect(_lancer_banc)

func _lancer_banc() -> void:
	process_frame.disconnect(_lancer_banc)
	var echecs: int = 0
	var total: int = 0
	var fichiers: PackedStringArray = []
	var fichiers_echecs: PackedStringArray = []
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
	var shard_id: int = -1
	var shard_total: int = 0
	for argu in OS.get_cmdline_user_args():
		if not argu.begins_with("--shard="):
			continue
		var morceaux_shard: PackedStringArray = argu.substr(8).split("/")
		if morceaux_shard.size() == 2 and morceaux_shard[0].is_valid_int() and morceaux_shard[1].is_valid_int() and int(morceaux_shard[1]) > 0:
			shard_id = int(morceaux_shard[0])
			shard_total = int(morceaux_shard[1])
	if shard_total > 0:
		if shard_id < 0 or shard_id >= shard_total:
			print("ECHEC : shard %d hors bornes (0 a %d attendu)" % [shard_id, shard_total - 1])
			quit(1)
			return
		var filtres: PackedStringArray = PackedStringArray()
		for fi in fichiers.size():
			if fi % shard_total == shard_id:
				filtres.append(fichiers[fi])
		fichiers = filtres
		print("SHARD : %d/%d, %d fichier(s)" % [shard_id, shard_total, fichiers.size()])
	if fichiers.is_empty():
		print("ECHEC : aucun fichier *_test.gd trouve dans res://tests")
		print("TOTAL : 0 tests, 0 echecs sur 0 fichiers")
		quit(1)
		return
	for chemin in fichiers:
		var echecs_fichier: int = 0
		var tests_fichier: int = 0
		var script: GDScript = load(chemin) as GDScript
		if script == null or not script.can_instantiate():
			print("ECHEC %s : script illisible ou non compilable" % chemin.get_file())
			echecs_fichier += 1
			fichiers_echecs.append(chemin.get_file())
			continue
		var inst: Object = script.new()
		var tests: PackedStringArray = []
		for m in inst.get_method_list():
			var nom_m: String = m["name"]
			if nom_m.begins_with("test_"):
				tests.append(nom_m)
		tests.sort()
		if tests.is_empty():
			print("ECHEC %s : aucune methode test_* trouvee" % chemin.get_file())
			echecs_fichier += 1
			fichiers_echecs.append(chemin.get_file())
			if inst is Node:
				inst.free()
			continue
		for nom_m in tests:
			tests_fichier += 1
			total += 1
			var debut: int = Time.get_ticks_msec()
			var sortie: Variant = inst.call(nom_m)
			var duree: int = Time.get_ticks_msec() - debut
			var suffixe_temps: String = ""
			if duree >= SEUIL_LENT_MS:
				suffixe_temps = " (LENT : %d ms)" % duree
			if typeof(sortie) != TYPE_STRING:
				print("ECHEC %s : %s -> retour non String (erreur de script ?)" % [chemin.get_file(), nom_m])
				echecs_fichier += 1
				continue
			var msg: String = sortie
			if msg == "":
				print("OK   %s : %s%s" % [chemin.get_file(), nom_m, suffixe_temps])
			else:
				print("ECHEC %s : %s -> %s" % [chemin.get_file(), nom_m, msg])
				echecs_fichier += 1
		print("RECAP %s : %d tests, %d echec(s)" % [chemin.get_file(), tests_fichier, echecs_fichier])
		if echecs_fichier > 0:
			echecs += echecs_fichier
			if not fichiers_echecs.has(chemin.get_file()):
				fichiers_echecs.append(chemin.get_file())
		if inst is Node:
			inst.free()
	print("TOTAL : %d tests, %d echecs sur %d fichiers" % [total, echecs, fichiers.size()])
	if not fichiers_echecs.is_empty():
		print("FICHIERS EN ECHEC : %s" % ", ".join(fichiers_echecs))
	quit(1 if echecs > 0 else 0)
