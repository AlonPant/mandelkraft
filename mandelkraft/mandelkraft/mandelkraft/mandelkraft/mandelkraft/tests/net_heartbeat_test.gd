extends RefCounted
## tests du NetHeartbeat : vivance, rupture par horloge injectee, purge,
## plafond, doublon, pair inconnu, borne du delai, pairs independants.
## aucune horloge reelle : Callable deterministe.

var _t: int = 1000

func _clock() -> int:
	return _t

func _hb() -> RefCounted:
	var h: RefCounted = load("res://addons/mandelkrafter/ai/net/net_heartbeat.gd").new()
	h.set("timeout_ms", 15000)
	h.set("clock", Callable(self, "_clock"))
	return h

func test_enregistrement() -> String:
	var h: RefCounted = _hb()
	var r: Dictionary = h.call("register_peer", "client_a")
	if not bool(r.get("ok", false)):
		return "enregistrement attendu ok : " + str(r.get("error", ""))
	if int(h.call("peer_count")) != 1:
		return "un pair attendu"
	return ""

func test_doublon() -> String:
	var h: RefCounted = _hb()
	h.call("register_peer", "client_a")
	var r: Dictionary = h.call("register_peer", "client_a")
	if bool(r.get("ok", true)):
		return "un doublon devrait etre refuse"
	return ""

func test_vivant_puis_rupture() -> String:
	var h: RefCounted = _hb()
	h.call("register_peer", "client_a")
	if not bool(h.call("is_alive", "client_a")):
		return "un pair fraichement enregistre devrait etre vivant"
	_t += 10000
	if not bool(h.call("is_alive", "client_a")):
		return "vivant attendu a 10 s sans reponse (delai 15 s)"
	_t += 6000
	if bool(h.call("is_alive", "client_a")):
		return "rupture attendue a 16 s sans reponse"
	return ""

func test_pong_maintient_la_vivance() -> String:
	var h: RefCounted = _hb()
	h.call("register_peer", "client_a")
	_t += 10000
	h.call("mark_pong", "client_a")
	_t += 14000
	if not bool(h.call("is_alive", "client_a")):
		return "vivant attendu 14 s apres le pong"
	_t += 2000
	if bool(h.call("is_alive", "client_a")):
		return "rupture attendue 16 s apres le pong"
	return ""

func test_purge_dead() -> String:
	var h: RefCounted = _hb()
	h.call("register_peer", "vivant")
	h.call("register_peer", "mort")
	_t += 20000
	h.call("mark_pong", "vivant")
	var morts: Array = h.call("purge_dead")
	if morts.size() != 1 or str(morts[0]) != "mort":
		return "purge attendue du seul pair mort, obtenu : " + str(morts)
	if int(h.call("peer_count")) != 1:
		return "un seul pair devrait rester"
	if not bool(h.call("is_alive", "vivant")):
		return "le pair vivant devrait rester"
	return ""

func test_plafond() -> String:
	var h: RefCounted = _hb()
	var i: int = 0
	while i < 64:
		var r: Dictionary = h.call("register_peer", "pair_" + str(i))
		if not bool(r.get("ok", false)):
			return "enregistrement " + str(i) + " attendu ok"
		i += 1
	var r2: Dictionary = h.call("register_peer", "en_trop")
	if bool(r2.get("ok", true)):
		return "le 65e pair devrait etre refuse (plafond 64)"
	return ""

func test_pair_inconnu() -> String:
	var h: RefCounted = _hb()
	if bool(h.call("is_alive", "fantome")):
		return "un pair inconnu ne devrait pas etre vivant"
	var r: Dictionary = h.call("mark_pong", "fantome")
	if bool(r.get("ok", true)):
		return "un pong d un pair inconnu devrait etre refuse"
	var r2: Dictionary = h.call("unregister_peer", "fantome")
	if bool(r2.get("ok", true)):
		return "le retrait d un pair inconnu devrait echouer"
	return ""

func test_borne_delai_et_independance() -> String:
	var h: RefCounted = _hb()
	h.set("timeout_ms", -5)
	if int(h.get("timeout_ms")) != 1000:
		return "un delai negatif devrait etre borne au minimum 1000"
	h.set("timeout_ms", 5000)
	h.call("register_peer", "a")
	h.call("register_peer", "b")
	_t += 3000
	h.call("mark_pong", "b")
	_t += 3000
	if bool(h.call("is_alive", "a")):
		return "le pair a (6 s sans signal, delai 5 s) devrait etre mort"
	if not bool(h.call("is_alive", "b")):
		return "le pair b (pong il y a 3 s) devrait etre vivant"
	return ""
