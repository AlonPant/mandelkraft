extends RefCounted
## tests de MetricsStore : 8 tests headless.

const CHEMIN: String = "user://ia/metrics.json"

func _ms() -> RefCounted:
	var m: RefCounted = load("res://addons/mandelkrafter/ai/core/metrics_store.gd").new()
	m.call("reset")
	return m

func _wipe() -> void:
	DirAccess.remove_absolute(CHEMIN)

func test_record_et_counter() -> String:
	_wipe()
	var m: RefCounted = _ms()
	m.call("record", "fichiers_ecrits")
	m.call("record", "fichiers_ecrits", 3)
	if m.call("counter", "fichiers_ecrits") != 4:
		return "le compteur devrait valoir 4"
	if m.call("counter", "inconnu") != 0:
		return "un evenement inconnu devrait valoir 0"
	return ""

func test_top_trie() -> String:
	_wipe()
	var m: RefCounted = _ms()
	m.call("record", "a", 1)
	m.call("record", "b", 5)
	m.call("record", "c", 3)
	var t: Array = m.call("top", 2)
	if t.size() != 2:
		return "top 2 attendu"
	if str((t[0] as Dictionary).get("evenement", "")) != "b":
		return "le compte le plus eleve devrait venir en premier"
	if str((t[1] as Dictionary).get("evenement", "")) != "c":
		return "le second devrait suivre l ordre decroissant"
	return ""

func test_evenement_invalide() -> String:
	_wipe()
	var m: RefCounted = _ms()
	if bool((m.call("record", "MAJUSCULE") as Dictionary).get("ok", true)):
		return "les majuscules devraient etre refusees"
	if bool((m.call("record", "avec espace") as Dictionary).get("ok", true)):
		return "les espaces devraient etre refuses"
	if bool((m.call("record", "") as Dictionary).get("ok", true)):
		return "un evenement vide devrait etre refuse"
	return ""

func test_plafond_evenements() -> String:
	_wipe()
	var m: RefCounted = _ms()
	var i: int = 0
	while i < 64:
		m.call("record", "ev_" + str(i))
		i += 1
	var r: Dictionary = m.call("record", "ev_deborde")
	if bool(r.get("ok", true)):
		return "le 65e evenement devrait etre refuse"
	return ""

func test_historique_plafonne() -> String:
	_wipe()
	var m: RefCounted = _ms()
	var i2: int = 0
	while i2 < 260:
		m.call("record", "boucle")
		i2 += 1
	if (m.call("recent", -1) as Array).size() != 256:
		return "l historique devrait etre plafonne a 256"
	var premiers: Array = m.call("recent", 1)
	if int((premiers[0] as Dictionary).get("quand", 0)) == 0:
		return "l historique devrait etre horodate"
	return ""

func test_persistance() -> String:
	_wipe()
	var m: RefCounted = _ms()
	m.call("record", "persiste", 7)
	var m2: RefCounted = load("res://addons/mandelkrafter/ai/core/metrics_store.gd").new()
	m2.call("reload")
	if m2.call("counter", "persiste") != 7:
		return "le compteur devrait survivre a une nouvelle instance"
	return ""

func test_fichier_corrompu() -> String:
	_wipe()
	DirAccess.make_dir_recursive_absolute("user://ia")
	var f: FileAccess = FileAccess.open(CHEMIN, FileAccess.WRITE)
	f.store_string("pas du json ]]")
	f.close()
	var m: RefCounted = _ms()
	if m.call("counter", "persiste") != 0:
		return "un fichier corrompu devrait donner un store vide"
	var r: Dictionary = m.call("record", "recree")
	if not bool(r.get("ok", false)):
		return "le store devrait se recreer apres corruption"
	return ""

func test_reset_et_report() -> String:
	_wipe()
	var m: RefCounted = _ms()
	m.call("record", "x", 2)
	m.call("reset")
	if m.call("counter", "x") != 0:
		return "apres reset les compteurs devraient etre vides"
	var texte: String = str(m.call("report"))
	if not texte.contains("aucun evenement"):
		return "le rapport devrait signaler l absence d evenements"
	m.call("record", "y")
	if not str(m.call("report")).contains("y : 1"):
		return "le rapport devrait lister les evenements"
	_wipe()
	return ""
