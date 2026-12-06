extends RefCounted
## tests headless de NotificationCenter (notifykit). horloge injectee pour
## des horodatages deterministes. aucun reseau, aucun thread.

func _nc() -> RefCounted:
	var n: RefCounted = load("res://addons/mandelkrafter/ai/core/notification_center.gd").new()
	n.set("horloge", Callable(self, "_horloge"))
	return n

var _t: int = 1000

func _horloge() -> int:
	_t += 1
	return _t

func test_notify_et_non_lues() -> String:
	var n: RefCounted = _nc()
	var r: Dictionary = n.call("notify", "build termine", "export ok en 42 s", "info", "build")
	if not bool(r.get("ok", false)):
		return "notify refuse : " + str(r.get("error", ""))
	if int(r.get("id", 0)) != 1:
		return "le premier identifiant devrait valoir 1"
	if int(n.call("non_lues")) != 1:
		return "une notification non lue attendue"
	if int(n.call("count")) != 1:
		return "count devrait valoir 1"
	return ""

func test_dedoublonnage_consecutif() -> String:
	var n: RefCounted = _nc()
	n.call("notify", "gel detecte", "fil principal", "erreur", "crash")
	n.call("notify", "gel detecte", "fil principal", "erreur", "crash")
	if int(n.call("count")) != 1:
		return "le doublon consecutif devrait rafraichir l existante"
	var r3: Dictionary = n.call("notify", "gel detecte", "autre detail", "erreur", "crash")
	if not bool(r3.get("ok", false)) or int(n.call("count")) != 2:
		return "un detail different devrait creer une nouvelle notification"
	return ""

func test_gardes() -> String:
	var n: RefCounted = _nc()
	var r1: Dictionary = n.call("notify", "", "detail")
	if bool(r1.get("ok", true)):
		return "un titre vide devrait etre refuse"
	var r2: Dictionary = n.call("notify", "titre", "detail", "urgente")
	if bool(r2.get("ok", true)):
		return "une priorite inconnue devrait etre refusee"
	var r3: Dictionary = n.call("notify", "titre", "detail", "info", "MAUVAIS Nom")
	if bool(r3.get("ok", true)):
		return "une categorie invalide devrait etre refusee"
	if int(n.call("count")) != 0:
		return "aucune notification refusee ne devrait etre ajoutee"
	return ""

func test_detail_tronque() -> String:
	var n: RefCounted = _nc()
	var long: String = ""
	var i: int = 0
	while i < 300:
		long += "a"
		i += 1
	n.call("notify", "titre", long)
	var l: Array = n.call("list")
	var d: Dictionary = l[0] as Dictionary
	if str(d.get("detail", "")).length() != 200:
		return "le detail devrait etre tronque a 200 caracteres"
	return ""

func test_mark_read() -> String:
	var n: RefCounted = _nc()
	var r: Dictionary = n.call("notify", "a", "d")
	var id: int = int(r.get("id", 0))
	if not bool(n.call("mark_read", id)):
		return "mark_read devrait reussir"
	if int(n.call("non_lues")) != 0:
		return "plus de non lue apres mark_read"
	if bool(n.call("mark_read", 999)):
		return "mark_read d un identifiant inconnu devrait echouer"
	n.call("notify", "b", "d")
	if int(n.call("mark_all_read")) != 1:
		return "mark_all_read devrait marquer la nouvelle notification"
	return ""

func test_list_filtres() -> String:
	var n: RefCounted = _nc()
	n.call("notify", "un", "d", "info", "build")
	n.call("notify", "deux", "d", "erreur", "crash")
	n.call("notify", "trois", "d", "info", "crash")
	var tout: Array = n.call("list")
	if tout.size() != 3:
		return "3 notifications attendues"
	var premier: Dictionary = tout[0] as Dictionary
	if str(premier.get("titre", "")) != "trois":
		return "list devrait commencer par la plus recente"
	var crash: Array = n.call("list", "crash")
	if crash.size() != 2:
		return "le filtre categorie devrait rendre 2 notifications"
	var err: Array = n.call("list", "", "erreur")
	if err.size() != 1:
		return "le filtre priorite devrait rendre 1 notification"
	var lues: Array = n.call("list", "", "", true)
	if not lues.is_empty():
		return "aucune notification lue attendue"
	return ""

func test_search_et_categories() -> String:
	var n: RefCounted = _nc()
	n.call("notify", "build termine", "export ok", "info", "build")
	n.call("notify", "memoire basse", "8 Go atteints", "avertissement", "perf")
	if n.call("search", "EXPORT").size() != 1:
		return "la recherche devrait etre insensible a la casse"
	if n.call("search", "inexistant").size() != 0:
		return "aucun resultat attendu pour un mot absent"
	var cats: Array = n.call("categories")
	if cats.size() != 2 or str(cats[0]) != "build":
		return "categories devrait etre triee et dedupliquee"
	return ""

func test_plafond_et_report() -> String:
	var n: RefCounted = _nc()
	var i: int = 0
	while i < 135:
		n.call("notify", "n" + str(i), "d", "info", "flux")
		i += 1
	if int(n.call("count")) != 128:
		return "le plafond de 128 devrait tenir, obtenu : " + str(int(n.call("count")))
	var tout: Array = n.call("list")
	var premier: Dictionary = tout[0] as Dictionary
	if str(premier.get("titre", "")) != "n134":
		return "les plus anciennes devraient avoir ete evincees"
	if not bool(n.call("remove", int(premier.get("id", 0)))):
		return "remove devrait reussir"
	n.call("clear")
	if int(n.call("count")) != 0:
		return "clear devrait vider la file"
	var rep: String = str(n.call("report"))
	if not rep.contains("notifications : 0"):
		return "le report devrait refleter la file vide"
	return ""

