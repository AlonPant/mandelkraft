extends RefCounted
## tests de RateLimiter : 8 tests headless.

var _tic: int = 1000000

func _horloge_test() -> int:
	return _tic

func _avance(ms: int) -> void:
	_tic += ms

func _rl() -> RefCounted:
	var r: RefCounted = load("res://addons/mandelkrafter/ai/core/rate_limiter.gd").new()
	r.call("set_horloge", Callable(self, "_horloge_test"))
	return r

func test_allow_dans_limites() -> String:
	var r: RefCounted = _rl()
	r.call("configure", "ecriture", 3, 10)
	var a1: Dictionary = r.call("allow", "ecriture")
	var a2: Dictionary = r.call("allow", "ecriture")
	if not bool(a1.get("ok", false)) or not bool(a2.get("ok", false)):
		return "les 2 premiers appels devraient passer"
	if int(a2.get("minute", 0)) != 2:
		return "le compteur minute devrait valoir 2"
	return ""

func test_quota_minute() -> String:
	var r: RefCounted = _rl()
	r.call("configure", "cloud", 2, 100)
	r.call("allow", "cloud")
	r.call("allow", "cloud")
	var a3: Dictionary = r.call("allow", "cloud")
	if bool(a3.get("ok", true)):
		return "le 3e appel dans la minute devrait etre refuse"
	if not str(a3.get("error", "")).contains("minute"):
		return "l erreur devrait mentionner le quota minute"
	return ""

func test_fenetre_glissante() -> String:
	var r: RefCounted = _rl()
	r.call("configure", "cloud", 1, 100)
	r.call("allow", "cloud")
	var a2: Dictionary = r.call("allow", "cloud")
	if bool(a2.get("ok", true)):
		return "le 2e appel immediate devrait etre refuse"
	_avance(61000)
	var a3: Dictionary = r.call("allow", "cloud")
	if not bool(a3.get("ok", false)):
		return "apres 61 s le ticket devrait etre disponible"
	return ""

func test_quota_heure() -> String:
	var r: RefCounted = _rl()
	r.call("configure", "export", 100, 2)
	r.call("allow", "export")
	_avance(61000)
	r.call("allow", "export")
	_avance(61000)
	var a3: Dictionary = r.call("allow", "export")
	if bool(a3.get("ok", true)):
		return "le 3e appel de l heure devrait etre refuse"
	if not str(a3.get("error", "")).contains("heure"):
		return "l erreur devrait mentionner le quota heure"
	return ""

func test_categorie_non_configuree() -> String:
	var r: RefCounted = _rl()
	var a: Dictionary = r.call("allow", "inconnue")
	if bool(a.get("ok", true)):
		return "une categorie non configuree devrait etre refusee"
	return ""

func test_configure_bornage() -> String:
	var r: RefCounted = _rl()
	var c: Dictionary = r.call("configure", "test", 0, -5)
	if not bool(c.get("ok", false)):
		return "configure devrait reussir"
	var u: Dictionary = r.call("usage", "test")
	if int(u.get("max_minute", -1)) != 1 or int(u.get("max_heure", -1)) != 1:
		return "les limites devraient etre bornees a 1"
	return ""

func test_reset() -> String:
	var r: RefCounted = _rl()
	r.call("configure", "ecriture", 1, 100)
	r.call("allow", "ecriture")
	var a2: Dictionary = r.call("allow", "ecriture")
	if bool(a2.get("ok", true)):
		return "le 2e appel devrait etre refuse avant reset"
	r.call("reset", "ecriture")
	var a3: Dictionary = r.call("allow", "ecriture")
	if not bool(a3.get("ok", false)):
		return "apres reset le ticket devrait etre disponible"
	return ""

func test_categories_et_report() -> String:
	var r: RefCounted = _rl()
	r.call("configure", "b", 5, 5)
	r.call("configure", "a", 5, 5)
	var cats: Array = r.call("categories")
	if cats.size() != 2 or str(cats[0]) != "a":
		return "les categories devraient etre triees"
	var texte: String = str(r.call("report"))
	if texte.is_empty() or not texte.contains("a :"):
		return "un rapport lisible est attendu"
	return ""
