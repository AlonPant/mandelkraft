extends RefCounted
## tests headless de UiPrefs. dossier d essai user://mk_uiprefs_test/
## nettoye recursivement.

const TMP: String = "user://mk_uiprefs_test"

func _rmpath(chemin: String) -> void:
	var d: DirAccess = DirAccess.open(chemin)
	if d == null:
		return
	d.list_dir_begin()
	var nom: String = d.get_next()
	while nom != "":
		var plein: String = chemin + "/" + nom
		if d.current_is_dir():
			_rmpath(plein)
		else:
			d.remove(nom)
		nom = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP)
	DirAccess.make_dir_recursive_absolute(TMP)

func _up() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/ui/ui_prefs.gd").new()

func test_set_get_typees() -> String:
	_wipe()
	var up: RefCounted = _up()
	up.call("set_pref", "panneau", "memoire")
	up.call("set_pref", "largeur", 1280)
	up.call("set_pref", "zoom", 1.5)
	up.call("set_pref", "accords", true)
	if str(up.call("get_pref", "panneau", "")) != "memoire":
		return "valeur String attendue"
	if int(up.call("get_pref", "largeur", 0)) != 1280:
		return "valeur int attendue"
	if absf(float(up.call("get_pref", "zoom", 0.0)) - 1.5) > 0.001:
		return "valeur float attendue"
	if not bool(up.call("get_pref", "accords", false)):
		return "valeur bool attendue"
	return ""

func test_cle_invalide() -> String:
	_wipe()
	var up: RefCounted = _up()
	var r1: Dictionary = up.call("set_pref", "MAUVAIS Nom", 1)
	if bool(r1.get("ok", true)):
		return "une cle invalide devrait etre refusee"
	var r2: Dictionary = up.call("set_pref", "", 1)
	if bool(r2.get("ok", true)):
		return "une cle vide devrait etre refusee"
	return ""

func test_type_invalide() -> String:
	_wipe()
	var up: RefCounted = _up()
	var r: Dictionary = up.call("set_pref", "objet", {"x": 1})
	if bool(r.get("ok", true)):
		return "un type non persistable devrait etre refuse"
	return ""

func test_defaut() -> String:
	_wipe()
	var up: RefCounted = _up()
	if str(up.call("get_pref", "inconnue", "defaut")) != "defaut":
		return "la valeur par defaut devrait etre rendue pour une cle inconnue"
	return ""

func test_sauver_charger() -> String:
	_wipe()
	var up: RefCounted = _up()
	up.call("set_pref", "panneau", "tests")
	up.call("set_pref", "largeur", 800)
	var s: Dictionary = up.call("save_prefs")
	if not bool(s.get("ok", false)):
		return "sauvegarde refusee : " + str(s.get("error", ""))
	if int(s.get("cles", -1)) != 2:
		return "2 cles attendues a la sauvegarde"
	var up2: RefCounted = _up()
	var l: Dictionary = up2.call("load_prefs")
	if not bool(l.get("ok", false)):
		return "chargement refuse : " + str(l.get("error", ""))
	if str(up2.call("get_pref", "panneau", "")) != "tests":
		return "la preference devrait survivre au cycle sauver/charger"
	if int(up2.call("get_pref", "largeur", 0)) != 800:
		return "la preference entiere devrait survivre au cycle"
	return ""

func test_fichier_corrompu() -> String:
	_wipe()
	var up: RefCounted = _up()
	var f: FileAccess = FileAccess.open(TMP + "/x.json", FileAccess.WRITE)
	f.store_string("pas du json ]]")
	f.close()
	DirAccess.make_dir_recursive_absolute("user://ia")
	var f2: FileAccess = FileAccess.open("user://ia/ui_prefs.json", FileAccess.WRITE)
	f2.store_string("pas du json ]]")
	f2.close()
	var l: Dictionary = up.call("load_prefs")
	if bool(l.get("ok", true)):
		return "un fichier corrompu devrait echouer"
	if not str(l.get("error", "")).contains("corrompu"):
		return "le message devrait signaler la corruption"
	return ""

func test_plafond() -> String:
	_wipe()
	var up: RefCounted = _up()
	for i: int in range(64):
		var r: Dictionary = up.call("set_pref", "cle_" + str(i), i)
		if not bool(r.get("ok", false)):
			return "la cle " + str(i) + " devrait etre acceptee"
	var r64: Dictionary = up.call("set_pref", "cle_64", 64)
	if bool(r64.get("ok", true)):
		return "le plafond de 64 cles devrait s appliquer"
	var maj: Dictionary = up.call("set_pref", "cle_0", 100)
	if not bool(maj.get("ok", false)):
		return "mettre a jour une cle existante devrait rester possible"
	return ""
