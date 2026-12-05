extends RefCounted
## tests de la PromptLibrary : enregistrement et version, role invalide,
## contenu vide ou trop long, plafond, liste et recherche, retrait,
## persistance, fichier corrompu. dossier isole nettoye.

const TEST_DIR: String = "user://mk_prompt_test"

func _lib() -> RefCounted:
	var l: RefCounted = load("res://addons/mandelkrafter/ai/core/prompt_library.gd").new()
	l.set("prompts_path", TEST_DIR + "/prompts.json")
	l.call("reload")
	return l

func _wipe() -> void:
	var d: DirAccess = DirAccess.open("user://")
	if d == null:
		return
	if d.dir_exists("mk_prompt_test"):
		var sub: DirAccess = DirAccess.open(TEST_DIR)
		if sub != null:
			for f in sub.get_files():
				sub.remove(f)
		d.remove("mk_prompt_test")

func _setup() -> void:
	_wipe()
	var d: DirAccess = DirAccess.open("user://")
	if d != null:
		d.make_dir_recursive("mk_prompt_test")

func test_register_et_version() -> String:
	_setup()
	var l: RefCounted = _lib()
	var r: Dictionary = l.call("register", "architecte", "decoupe la demande en etapes.")
	if not bool(r.get("ok", false)):
		return "premier enregistrement attendu ok : " + str(r.get("error", ""))
	if int(r.get("version", 0)) != 1:
		return "version 1 attendue au premier enregistrement"
	var r2: Dictionary = l.call("register", "architecte", "decoupe la demande en etapes atomiques.")
	if not bool(r2.get("ok", false)):
		return "mise a jour attendue ok : " + str(r2.get("error", ""))
	if int(r2.get("version", 0)) != 2 or not bool(r2.get("maj", true)):
		return "version 2 attendue a la mise a jour"
	var g: Dictionary = l.call("get_prompt", "architecte")
	if str(g.get("contenu", "")) != "decoupe la demande en etapes atomiques.":
		return "le contenu le plus recent devrait faire autorite"
	return ""

func test_role_invalide() -> String:
	_setup()
	var l: RefCounted = _lib()
	var cas: Array = ["", "Architecte", "archi-teur", "a b", "x".repeat(33)]
	for c in cas:
		var r: Dictionary = l.call("register", c, "contenu")
		if bool(r.get("ok", true)):
			return "role invalide devrait etre refuse : [" + c + "]"
	return ""

func test_contenu_vide_et_trop_long() -> String:
	_setup()
	var l: RefCounted = _lib()
	var r: Dictionary = l.call("register", "codeur", "   ")
	if bool(r.get("ok", true)):
		return "un contenu vide devrait etre refuse"
	var trop: String = "x".repeat(8001)
	var r2: Dictionary = l.call("register", "codeur", trop)
	if bool(r2.get("ok", true)):
		return "un contenu de 8001 caracteres devrait etre refuse (plafond 8000)"
	var ok: Dictionary = l.call("register", "codeur", "x".repeat(8000))
	if not bool(ok.get("ok", false)):
		return "un contenu de 8000 caracteres devrait passer : " + str(ok.get("error", ""))
	return ""

func test_plafond() -> String:
	_setup()
	var l: RefCounted = _lib()
	var i: int = 0
	while i < 64:
		var r: Dictionary = l.call("register", "role_" + str(i), "contenu " + str(i))
		if not bool(r.get("ok", false)):
			return "enregistrement " + str(i) + " attendu ok : " + str(r.get("error", ""))
		i += 1
	var r2: Dictionary = l.call("register", "en_trop", "contenu")
	if bool(r2.get("ok", true)):
		return "le 65e role devrait etre refuse (plafond 64)"
	if int(l.call("count")) != 64:
		return "64 roles attendus"
	return ""

func test_liste_et_recherche() -> String:
	_setup()
	var l: RefCounted = _lib()
	l.call("register", "codeur", "ecrit les fonctions demandees.")
	l.call("register", "architecte", "decoupe le probleme.")
	l.call("register", "qa", "verifie la syntaxe.")
	var liste: Array = l.call("list_roles")
	if (liste as Array).size() != 3:
		return "3 roles attendus"
	if str((liste[0] as Dictionary).get("role", "")) != "architecte":
		return "liste triee attendue (architecte en premier)"
	var noms: Array = l.call("list_role_names")
	if str(noms[0]) != "architecte" or str(noms[2]) != "qa":
		return "noms tries attendus"
	var trouve: Array = l.call("search", "SYNTAXE")
	if (trouve as Array).size() != 1 or str(trouve[0]) != "qa":
		return "recherche insensible a la casse attendue sur qa"
	if not (l.call("search", "") as Array).is_empty():
		return "une recherche vide devrait rendre une liste vide"
	return ""

func test_remove_et_count() -> String:
	_setup()
	var l: RefCounted = _lib()
	l.call("register", "codeur", "contenu")
	if not bool(l.call("remove", "codeur")):
		return "retrait attendu vrai"
	if bool(l.call("remove", "codeur")):
		return "un second retrait devrait echouer (role absent)"
	if int(l.call("count")) != 0:
		return "0 role attendu apres retrait"
	return ""

func test_persistance_aller_retour() -> String:
	_setup()
	var l: RefCounted = _lib()
	l.call("register", "qa", "pilote le banc de tests headless.")
	var l2: RefCounted = _lib()
	var g: Dictionary = l2.call("get_prompt", "qa")
	if not bool(g.get("ok", false)):
		return "le prompt devrait survivre a une nouvelle instance : " + str(g.get("error", ""))
	if str(g.get("contenu", "")) != "pilote le banc de tests headless.":
		return "contenu recharge inattendu"
	return ""

func test_fichier_corrompu() -> String:
	_setup()
	var f: FileAccess = FileAccess.open(TEST_DIR + "/prompts.json", FileAccess.WRITE)
	if f == null:
		return "impossible de creer le fichier de test"
	f.store_string("pas du json ]]")
	f.close()
	var l: RefCounted = _lib()
	if int(l.call("count")) != 0:
		return "un fichier corrompu devrait rendre une bibliotheque vide"
	var r: Dictionary = l.call("register", "codeur", "contenu neuf")
	if not bool(r.get("ok", false)):
		return "un enregistrement apres corruption devrait recreer le fichier : " + str(r.get("error", ""))
	var l2: RefCounted = _lib()
	if int(l2.call("count")) != 1:
		return "le fichier recree devrait contenir le prompt"
	_wipe()
	return ""
