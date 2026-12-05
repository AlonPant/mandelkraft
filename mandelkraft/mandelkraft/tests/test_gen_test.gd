extends RefCounted

const DIR_ESSAI: String = "user://tmp_testgenkit_test/"
const DIR_SRC: String = "user://tmp_testgenkit_test/src/"
const DIR_SORTIE: String = "user://tmp_testgenkit_test/out/"

func _wipe() -> void:
	if DirAccess.dir_exists_absolute(DIR_ESSAI):
		var dir: DirAccess = DirAccess.open(DIR_ESSAI)
		_effacer_rec(dir, DIR_ESSAI)
		DirAccess.remove_absolute(DIR_ESSAI)

func _effacer_rec(dir: DirAccess, chemin: String) -> void:
	dir.list_dir_begin()
	var nom: String = dir.get_next()
	while nom != "":
		var plein: String = chemin + nom
		if dir.current_is_dir():
			var sous: DirAccess = DirAccess.open(plein)
			if sous != null:
				_effacer_rec(sous, plein + "/")
			DirAccess.remove_absolute(plein)
		else:
			DirAccess.remove_absolute(plein)
		nom = dir.get_next()
	dir.list_dir_end()

func _source() -> String:
	var lignes: Array = []
	lignes.append("class_name MaClasse")
	lignes.append("extends RefCounted")
	lignes.append("")
	lignes.append("func alpha(a: int, b: int) -> int:")
	lignes.append("\treturn a + b")
	lignes.append("")
	lignes.append("static func fabrique() -> RefCounted:")
	lignes.append("\treturn null")
	lignes.append("")
	lignes.append("func _privee() -> void:")
	lignes.append("\tpass")
	lignes.append("")
	return "\n".join(PackedStringArray(lignes))

func test_extrait_publiques() -> String:
	var g: TestGen = TestGen.new()
	var f: Dictionary = g.extraire_fonctions(_source(), false)
	var noms: Array = f["noms"]
	if noms.size() != 2:
		return "deux fonctions publiques attendues, obtenues " + str(noms.size())
	var params: Dictionary = f["params"]
	if String(params["alpha"]) != "a: int, b: int":
		return "parametres attendus a: int, b: int"
	return ""

func test_statique_marque() -> String:
	var g: TestGen = TestGen.new()
	var f: Dictionary = g.extraire_fonctions(_source(), false)
	var statiques: Dictionary = f["statiques"]
	if not statiques.has("fabrique"):
		return "fabrique devrait etre marquee statique"
	if statiques.has("alpha"):
		return "alpha ne devrait pas etre statique"
	return ""

func test_privees_exclues() -> String:
	var g: TestGen = TestGen.new()
	var f: Dictionary = g.extraire_fonctions(_source(), false)
	if Array(f["noms"]).has("_privee"):
		return "privee devrait etre exclue par defaut"
	var f2: Dictionary = g.extraire_fonctions(_source(), true)
	if not Array(f2["noms"]).has("_privee"):
		return "privee devrait etre incluse sur demande"
	return ""

func test_squelette_compte() -> String:
	var g: TestGen = TestGen.new()
	var texte: String = g.gen_squelette("MaClasse", g.extraire_fonctions(_source(), false))
	if texte.count("func test_") != 2:
		return "deux tests attendus dans le squelette"
	return ""

func test_nom_classe_entete() -> String:
	var g: TestGen = TestGen.new()
	var texte: String = g.gen_squelette("MaClasse", g.extraire_fonctions(_source(), false))
	if not texte.contains("MaClasse"):
		return "nom de classe attendu dans l entete"
	if not texte.contains("extends RefCounted"):
		return "extends RefCounted attendu"
	return ""

func test_source_vide() -> String:
	var g: TestGen = TestGen.new()
	var f: Dictionary = g.extraire_fonctions("", false)
	if Array(f["noms"]).size() != 0:
		return "source vide devrait donner aucune fonction"
	var texte: String = g.gen_squelette("Vide", f)
	if texte.count("func test_") != 0:
		return "squelette vide attendu"
	return ""

func test_gen_fichier_roundtrip() -> String:
	_wipe()
	DirAccess.make_dir_recursive_absolute(DIR_SORTIE)
	var g: TestGen = TestGen.new()
	var cible: String = DIR_SORTIE + "maclasse_test.gd"
	var r: Dictionary = g.gen_fichier(cible, _source(), "MaClasse", false)
	if not bool(r.get("ok", false)):
		return "gen_fichier devrait reussir : " + String(r.get("error", ""))
	if int(r["tests"]) != 2:
		return "deux tests attendus"
	var f: FileAccess = FileAccess.open(cible, FileAccess.READ)
	var lu: String = f.get_as_text()
	f.close()
	if not lu.contains("func test_alpha"):
		return "test_alpha attendu dans le fichier"
	var r2: Dictionary = g.gen_fichier(cible, _source(), "MaClasse", false)
	if bool(r2.get("ok", true)):
		return "ecrasement devrait etre refuse"
	_wipe()
	return ""

func test_scan_dossier() -> String:
	_wipe()
	DirAccess.make_dir_recursive_absolute(DIR_SRC)
	DirAccess.make_dir_recursive_absolute(DIR_SORTIE)
	_ecrire_src("outil.gd", "class_name Outil\nextends RefCounted\nfunc lancer() -> void:\n\tpass\n")
	_ecrire_src("autre.gd", "extends RefCounted\nfunc rouler() -> void:\n\tpass\n")
	var g: TestGen = TestGen.new()
	var r: Dictionary = g.scan_dossier(DIR_SRC, DIR_SORTIE, false)
	if int(r["generes"]) != 2:
		return "deux squelettes attendus, obtenus " + str(int(r["generes"]))
	var f: FileAccess = FileAccess.open(DIR_SORTIE + "outil_gen_test.gd", FileAccess.READ)
	var lu: String = f.get_as_text()
	f.close()
	if not lu.contains("Outil"):
		return "class_name attendu dans le squelette de outil"
	_wipe()
	return ""

func test_scan_skip_existant() -> String:
	_wipe()
	DirAccess.make_dir_recursive_absolute(DIR_SRC)
	DirAccess.make_dir_recursive_absolute(DIR_SORTIE)
	_ecrire_src("outil.gd", "class_name Outil\nextends RefCounted\nfunc lancer() -> void:\n\tpass\n")
	_ecrire_src("autre.gd", "extends RefCounted\nfunc rouler() -> void:\n\tpass\n")
	_ecrire_sortie("autre_gen_test.gd", "extends RefCounted\n")
	var g: TestGen = TestGen.new()
	var r: Dictionary = g.scan_dossier(DIR_SRC, DIR_SORTIE, false)
	if int(r["generes"]) != 1 or int(r["sautes"]) != 1:
		return "un genere et un saute attendus"
	_wipe()
	return ""

func test_class_name() -> String:
	var g: TestGen = TestGen.new()
	if g.extraire_class_name("class_name MaClasse\nextends Node\n") != "MaClasse":
		return "MaClasse attendu"
	if g.extraire_class_name("extends Node\n") != "":
		return "vide attendu sans class_name"
	return ""

func _ecrire_src(nom: String, contenu: String) -> void:
	var f: FileAccess = FileAccess.open(DIR_SRC + nom, FileAccess.WRITE)
	f.store_string(contenu)
	f.close()

func _ecrire_sortie(nom: String, contenu: String) -> void:
	var f: FileAccess = FileAccess.open(DIR_SORTIE + nom, FileAccess.WRITE)
	f.store_string(contenu)
	f.close()
