extends RefCounted
## tests de HistoryStore : 8 tests headless, dossier isole nettoye.

const TMP_DIR: String = "user://mk_historykit_test"

var _tic: int = 1000000

func _horloge_test() -> int:
	_tic += 1000
	return _tic

func _hs() -> RefCounted:
	var h: RefCounted = load("res://addons/mandelkrafter/ai/tools/history_store.gd").new()
	h.call("set_horloge", Callable(self, "_horloge_test"))
	return h

func _rmpath(chemin: String) -> void:
	var d: DirAccess = DirAccess.open(chemin)
	if d == null:
		return
	d.list_dir_begin()
	var f: String = d.get_next()
	while f != "":
		var plein: String = chemin.path_join(f)
		if d.current_is_dir():
			_rmpath(plein)
		else:
			DirAccess.remove_absolute(plein)
		f = d.get_next()
	d.list_dir_end()
	DirAccess.remove_absolute(chemin)

func _wipe() -> void:
	_rmpath(TMP_DIR)
	_rmpath("user://ia/history")

func test_record_et_liste() -> String:
	_wipe()
	var h: RefCounted = _hs()
	var r1: Dictionary = h.call("record", "res://a.gd", "version un")
	var r2: Dictionary = h.call("record", "res://a.gd", "version deux")
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)):
		return "les records devraient reussir"
	var versions: Array = h.call("list_versions", "res://a.gd")
	if versions.size() != 2:
		return "2 versions attendues"
	if int((versions[0] as Dictionary).get("horodatage", 0)) >= int((versions[1] as Dictionary).get("horodatage", 0)):
		return "les versions devraient etre triees par horodatage croissant"
	return ""

func test_restore() -> String:
	_wipe()
	var h: RefCounted = _hs()
	h.call("record", "res://b.gd", "contenu un")
	h.call("record", "res://b.gd", "contenu deux")
	var versions: Array = h.call("list_versions", "res://b.gd")
	var stamp: int = int((versions[0] as Dictionary).get("horodatage", 0))
	var r: Dictionary = h.call("restore", "res://b.gd", stamp)
	if not bool(r.get("ok", false)):
		return "restore devrait reussir : " + str(r.get("error", ""))
	if str(r.get("contenu", "")) != "contenu un":
		return "le contenu restaure devrait etre celui de la version"
	return ""

func test_version_introuvable() -> String:
	_wipe()
	var h: RefCounted = _hs()
	h.call("record", "res://c.gd", "seul")
	var r: Dictionary = h.call("restore", "res://c.gd", 42)
	if bool(r.get("ok", true)):
		return "un horodatage inconnu devrait echouer"
	if str(r.get("error", "")) == "":
		return "une erreur explicite est attendue"
	return ""

func test_plafond_versions() -> String:
	_wipe()
	var h: RefCounted = _hs()
	var i: int = 0
	while i < 34:
		h.call("record", "res://d.gd", "v" + str(i))
		i += 1
	if h.call("count") != 32:
		return "le plafond de 32 versions devrait tenir"
	var versions: Array = h.call("list_versions", "res://d.gd")
	if int((versions[0] as Dictionary).get("horodatage", 0)) != 1004000:
		return "les deux plus anciennes versions devraient avoir ete retirees"
	return ""

func test_purge() -> String:
	_wipe()
	var h: RefCounted = _hs()
	h.call("record", "res://e.gd", "ancien")
	_tic += 100000
	h.call("record", "res://e.gd", "recent")
	var r: Dictionary = h.call("purge", 50000)
	if int(r.get("purgees", -1)) != 1:
		return "1 seule version ancienne devrait etre purgee"
	if h.call("count") != 1:
		return "la version recente devrait rester"
	return ""

func test_chemin_vide() -> String:
	_wipe()
	var h: RefCounted = _hs()
	var r: Dictionary = h.call("record", "  ", "x")
	if bool(r.get("ok", true)):
		return "un chemin vide devrait etre refuse"
	return ""

func test_contenu_trop_long() -> String:
	_wipe()
	var h: RefCounted = _hs()
	var gros: String = ""
	var i2: int = 0
	while i2 < 201:
		gros += "0123456789"
		i2 += 1
	var r: Dictionary = h.call("record", "res://f.gd", gros)
	if bool(r.get("ok", true)):
		return "un contenu au-dela du plafond devrait etre refuse"
	return ""

func test_clear_et_report() -> String:
	_wipe()
	var h: RefCounted = _hs()
	h.call("record", "res://g.gd", "un")
	h.call("record", "res://h.gd", "deux")
	var r: Dictionary = h.call("clear_all")
	if int(r.get("supprimes", -1)) != 2:
		return "2 snapshots devraient etre supprimes"
	if h.call("count") != 0:
		return "l historique devrait etre vide"
	var texte: String = str(h.call("report"))
	if texte.is_empty():
		return "un rapport lisible est attendu"
	_wipe()
	return ""
