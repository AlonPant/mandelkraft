extends RefCounted
## tests headless de ShortcutHub (keybindkit). dossier d essai
## user://mk_keybindkit_test/ nettoye recursivement.

const TMP: String = "user://mk_keybindkit_test"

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

func _sh() -> RefCounted:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/ui/shortcut_hub.gd").new()
	s.set("chemin_fichier", TMP + "/keybinds.json")
	s.call("reset_defaults")
	return s

func test_defauts() -> String:
	var s: RefCounted = _sh()
	if int(s.call("count")) != 6:
		return "6 raccourcis par defaut attendus"
	if str(s.call("binding", "executer")) != "Ctrl+Enter":
		return "le defaut executer devrait etre Ctrl+Enter"
	if str(s.call("binding", "sauver")) != "Ctrl+S":
		return "le defaut sauver devrait etre Ctrl+S"
	return ""

func test_normalisation() -> String:
	var s: RefCounted = _sh()
	var n: Dictionary = s.call("normalize", "shift+ctrl+a")
	if not bool(n.get("ok", false)):
		return "normalisation refusee : " + str(n.get("error", ""))
	if str(n.get("raccourci", "")) != "Ctrl+Shift+A":
		return "ordre canonique attendu Ctrl+Shift+A, obtenu : " + str(n.get("raccourci", ""))
	var n2: Dictionary = s.call("normalize", "F5")
	if str(n2.get("raccourci", "")) != "F5":
		return "F5 devrait rester F5"
	var n3: Dictionary = s.call("normalize", "ctrl+pageup")
	if str(n3.get("raccourci", "")) != "Ctrl+PageUp":
		return "PageUp devrait etre reconnu"
	return ""

func test_bind_et_replacement() -> String:
	var s: RefCounted = _sh()
	var r: Dictionary = s.call("bind", "exporter", "Ctrl+E")
	if not bool(r.get("ok", false)):
		return "bind refuse : " + str(r.get("error", ""))
	if str(s.call("binding", "exporter")) != "Ctrl+E":
		return "le binding devrait etre actif"
	var r2: Dictionary = s.call("bind", "exporter", "F6")
	if not bool(r2.get("ok", false)):
		return "re-binder la meme action devrait etre un remplacement"
	if str(s.call("binding", "exporter")) != "F6":
		return "le remplacement devrait etre pris en compte"
	var r3: Dictionary = s.call("bind", "autre_action", "Ctrl+E")
	if not bool(r3.get("ok", false)):
		return "l ancien raccourci libere par le remplacement devrait etre reprisable : " + str(r3.get("error", ""))
	return ""

func test_conflit_refuse() -> String:
	var s: RefCounted = _sh()
	var r: Dictionary = s.call("bind", "nouvelle_action", "Ctrl+S")
	if bool(r.get("ok", true)):
		return "le conflit avec sauver (Ctrl+S) devrait etre refuse"
	if not str(r.get("error", "")).contains("conflit"):
		return "le message devrait signaler le conflit : " + str(r.get("error", ""))
	if str(s.call("binding", "sauver")) != "Ctrl+S":
		return "le binding existant ne devrait pas etre modifie"
	if str(s.call("conflit", "Ctrl+S")) != "sauver":
		return "conflit() devrait rendre l action occupante"
	if str(s.call("conflit", "Ctrl+X")) != "":
		return "un raccourci libre ne devrait avoir aucun occupant"
	return ""

func test_gardes() -> String:
	var s: RefCounted = _sh()
	var r1: Dictionary = s.call("bind", "MAUVAIS Nom", "Ctrl+P")
	if bool(r1.get("ok", true)):
		return "une action invalide devrait etre refusee"
	var r2: Dictionary = s.call("bind", "action_ok", "ctrl+alt+shift+meta+x+y")
	if bool(r2.get("ok", true)):
		return "deux touches devraient etre refusees"
	var r3: Dictionary = s.call("bind", "action_ok", "ctrl+touche_zzz")
	if bool(r3.get("ok", true)):
		return "une touche inconnue devrait etre refusee"
	if not bool(s.call("unbind", "tests")):
		return "unbind devrait reussir"
	if bool(s.call("unbind", "tests")):
		return "unbind d une action deja deliee devrait echouer"
	if str(s.call("binding", "tests")) != "":
		return "l action deliee ne devrait plus avoir de raccourci"
	return ""

func test_persistence() -> String:
	_wipe()
	var s: RefCounted = _sh()
	s.call("bind", "exporter", "Ctrl+E")
	var s2: RefCounted = load("res://addons/mandelkrafter/ai/ui/shortcut_hub.gd").new()
	s2.set("chemin_fichier", TMP + "/keybinds.json")
	if str(s2.call("binding", "exporter")) != "Ctrl+E":
		return "le binding devrait survivre a un rechargement"
	if str(s2.call("binding", "sauver")) != "Ctrl+S":
		return "les defauts non personnalises devraient rester"
	return ""

func test_corrompu() -> String:
	_wipe()
	var s: RefCounted = _sh()
	s.call("bind", "exporter", "Ctrl+E")
	var f: FileAccess = FileAccess.open(TMP + "/keybinds.json", FileAccess.WRITE)
	f.store_string("pas du json ]]")
	f.close()
	var s2: RefCounted = load("res://addons/mandelkrafter/ai/ui/shortcut_hub.gd").new()
	s2.set("chemin_fichier", TMP + "/keybinds.json")
	if int(s2.call("count")) != 6:
		return "un fichier corrompu devrait laisser les defauts (6 raccourcis)"
	if str(s2.call("binding", "exporter")) != "Ctrl+Enter":
		return "un fichier corrompu devrait rendre le defaut executer"
	return ""

func test_report_et_liste() -> String:
	var s: RefCounted = _sh()
	s.call("bind", "exporter", "Ctrl+E")
	var b: Dictionary = s.call("bindings")
	if not b.has("exporter") or not b.has("executer"):
		return "bindings devrait inclure defauts et personnalisations"
	var ks: Array = b.keys()
	if str(ks[0]) != "annuler":
		return "bindings devrait etre trie par action"
	var rep: String = str(s.call("report"))
	if not rep.contains("exporter = Ctrl+E"):
		return "le report devrait lister les raccourcis"
	s.call("reset_defaults")
	if str(s.call("binding", "exporter")) != "Ctrl+Enter":
		return "reset_defaults devrait restaurer les defauts"
	return ""
