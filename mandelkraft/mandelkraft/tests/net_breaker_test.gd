extends RefCounted
## tests headless de CircuitBreaker. aucun fichier, aucun reseau.

var _t: int = 1000

func _h() -> int:
	return _t

func _cb(seuil: int, repos: int) -> RefCounted:
	var cb: RefCounted = load("res://addons/mandelkrafter/ai/net/circuit_breaker.gd").new()
	cb.call("set_horloge", Callable(self, "_h"))
	cb.call("set_seuil", seuil)
	cb.call("set_repos", repos)
	return cb

func test_ferme_autorise() -> String:
	var cb: RefCounted = _cb(3, 60)
	if not bool(cb.call("autorise")):
		return "un coupe-circuit neuf devrait autoriser"
	if str(cb.get("etat")) != "ferme":
		return "etat initial attendu : ferme"
	return ""

func test_ouverture_apres_seuil() -> String:
	var cb: RefCounted = _cb(3, 60)
	cb.call("echec")
	cb.call("echec")
	if not bool(cb.call("autorise")):
		return "2 echecs sous le seuil devraient rester autorises"
	cb.call("echec")
	if bool(cb.call("autorise")):
		return "3 echecs devraient ouvrir le circuit"
	if str(cb.get("etat")) != "ouvert":
		return "etat attendu : ouvert"
	return ""

func test_sonde_apres_repos() -> String:
	var cb: RefCounted = _cb(1, 60)
	cb.call("echec")
	if bool(cb.call("autorise")):
		return "le circuit devrait etre ouvert"
	_t += 60
	if not bool(cb.call("autorise")):
		return "apres le repos, une sonde devrait etre autorisee"
	if str(cb.get("etat")) != "mi_ouvert":
		return "etat attendu : mi_ouvert"
	return ""

func test_succes_referme() -> String:
	var cb: RefCounted = _cb(1, 60)
	cb.call("echec")
	_t += 60
	cb.call("autorise")
	cb.call("succes")
	if str(cb.get("etat")) != "ferme":
		return "un succes en mi_ouvert devrait refermer"
	if int(cb.get("echecs")) != 0:
		return "le compteur d echecs devrait etre remis a zero"
	return ""

func test_echec_en_sonde_rouvre() -> String:
	var cb: RefCounted = _cb(1, 60)
	cb.call("echec")
	_t += 60
	cb.call("autorise")
	cb.call("echec")
	if str(cb.get("etat")) != "ouvert":
		return "un echec en mi_ouvert devrait rouvrir"
	if bool(cb.call("autorise")):
		return "le circuit rouvert devrait refuser"
	return ""

func test_succes_reset_compteur() -> String:
	var cb: RefCounted = _cb(3, 60)
	cb.call("echec")
	cb.call("echec")
	cb.call("succes")
	cb.call("echec")
	cb.call("echec")
	if str(cb.get("etat")) == "ouvert":
		return "apres un succes, 2 nouveaux echecs ne devraient pas suffire"
	return ""

func test_clamp_seuil() -> String:
	var cb: RefCounted = _cb(0, 0)
	if int(cb.get("seuil")) < 1:
		return "le seuil devrait etre borne a 1 minimum"
	if int(cb.get("repos_s")) < 1:
		return "le repos devrait etre borne a 1 seconde minimum"
	return ""
