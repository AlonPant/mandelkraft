extends RefCounted

## tests unitaires de NetTools : liste blanche (dedup, plafond, vide),
## validation des demandes (pair, tag, outil, dispatch) et execution
## via dispatch injectable (charge JSON, troncature, echec remonte).
## aucun reseau, aucun fichier : testable headless.

func _make_kit() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/net/net_tools.gd").new()

func _dispatch_ok(outil: String, args: Dictionary) -> Variant:
	return {"ok": true, "outil": outil, "recu": str(args.get("a", ""))}

func test_autoriser_dedup() -> String:
	var k: RefCounted = _make_kit()
	k.call("autoriser", "memoire_lire")
	k.call("autoriser", "memoire_lire")
	if int(k.get("autorises").size()) != 1:
		return "un doublon ne devrait pas etre ajoute deux fois"
	return ""

func test_autoriser_plafond() -> String:
	var k: RefCounted = _make_kit()
	for i: int in range(70):
		k.call("autoriser", "outil_" + str(i))
	if int(k.get("autorises").size()) != 64:
		return "la liste blanche devrait etre plafonnee a 64, elle vaut " + str(k.get("autorises").size())
	return ""

func test_autoriser_nom_invalide() -> String:
	var k: RefCounted = _make_kit()
	k.call("autoriser", "  ")
	if int(k.get("autorises").size()) != 0:
		return "un nom vide devrait etre refuse"
	var long_nom: String = ""
	for i: int in range(60):
		long_nom += "a"
	k.call("autoriser", long_nom)
	if int(k.get("autorises").size()) != 0:
		return "un nom de plus de 48 caracteres devrait etre refuse"
	return ""

func test_executer_liste_vide_refuse() -> String:
	var k: RefCounted = _make_kit()
	k.set("dispatch", Callable(self, "_dispatch_ok"))
	var r: Dictionary = k.call("executer", 3, "t1", "memoire_lire", {})
	if bool(r.get("ok", true)):
		return "liste blanche vide devrait tout refuser"
	if not str(r.get("error", "")).contains("non autorise"):
		return "l erreur devrait nommer le refus de liste blanche"
	return ""

func test_executer_validation() -> String:
	var k: RefCounted = _make_kit()
	var r: Dictionary = k.call("executer", 0, "t", "o", {})
	if not str(r.get("error", "")).contains("pair"):
		return "un pair invalide devrait etre refuse"
	r = k.call("executer", 3, "  ", "o", {})
	if not str(r.get("error", "")).contains("tag"):
		return "un tag vide devrait etre refuse"
	r = k.call("executer", 3, "t", "", {})
	if not str(r.get("error", "")).contains("outil"):
		return "un nom d outil vide devrait etre refuse"
	return ""

func test_executer_dispatch_absent() -> String:
	var k: RefCounted = _make_kit()
	k.call("autoriser", "memoire_lire")
	var r: Dictionary = k.call("executer", 3, "t", "memoire_lire", {})
	if bool(r.get("ok", true)):
		return "sans dispatch la demande devrait etre refusee"
	if not str(r.get("error", "")).contains("dispatch"):
		return "l erreur devrait nommer le dispatch absent"
	return ""

func test_executer_succes() -> String:
	var k: RefCounted = _make_kit()
	k.call("autoriser", "memoire_lire")
	k.set("dispatch", Callable(self, "_dispatch_ok"))
	var r: Dictionary = k.call("executer", 3, "t1", "memoire_lire", {"a": "b"})
	if not bool(r.get("ok", false)):
		return "la demande valide devrait aboutir : " + str(r.get("error", ""))
	if not str(r.get("charge", "")).contains("memoire_lire"):
		return "la charge devrait contenir le nom d outil"
	return ""

func test_executer_charge_tronquee() -> String:
	var k: RefCounted = _make_kit()
	k.call("autoriser", "gros")
	k.set("dispatch", Callable(self, "_dispatch_gros"))
	var r: Dictionary = k.call("executer", 3, "t", "gros", {})
	if not bool(r.get("ok", false)):
		return "le dispatch devrait aboutir : " + str(r.get("error", ""))
	if str(r.get("charge", "")).length() > 12000:
		return "la charge devrait etre tronquee a 12000 caracteres"
	return ""

func _dispatch_gros(outil: String, args: Dictionary) -> Variant:
	var gros: String = ""
	for i: int in range(20000):
		gros += "x"
	return {"ok": true, "data": gros}

func test_executer_echec_dispatch() -> String:
	var k: RefCounted = _make_kit()
	k.call("autoriser", "rate")
	k.set("dispatch", Callable(self, "_dispatch_rate"))
	var r: Dictionary = k.call("executer", 3, "t", "rate", {})
	if bool(r.get("ok", true)):
		return "un dispatch en echec devrait rendre ok=false"
	if not str(r.get("error", "")).contains("cible introuvable"):
		return "l erreur du dispatch devrait etre remontee"
	return ""

func _dispatch_rate(outil: String, args: Dictionary) -> Variant:
	return {"ok": false, "error": "cible introuvable"}
func test_debit_limite() -> String:
	var k: RefCounted = _make_kit()
	var i: int = 0
	while i < 20:
		if not bool(k.call("autorise_debit", 5)):
			return "la demande " + str(i) + " devrait passer dans le plafond"
		i += 1
	if bool(k.call("autorise_debit", 5)):
		return "la 21e demande d affilee devrait etre refusee"
	return ""

func test_debit_par_pair() -> String:
	var k: RefCounted = _make_kit()
	var i: int = 0
	while i < 20:
		if not bool(k.call("autorise_debit", 7)):
			return "le pair 7 devrait avoir son propre plafond"
		i += 1
	if not bool(k.call("autorise_debit", 8)):
		return "le pair 8 ne devrait pas etre penalise par le pair 7"
	if bool(k.call("autorise_debit", 7)):
		return "le pair 7 devrait etre limite"
	return ""

func test_debit_reinitialisation() -> String:
	var k: RefCounted = _make_kit()
	var i: int = 0
	while i < 25:
		k.call("autorise_debit", 9)
		i += 1
	if bool(k.call("autorise_debit", 9)):
		return "le pair devrait etre limite"
	k.call("reinitialiser_debit")
	if not bool(k.call("autorise_debit", 9)):
		return "apres reinitialisation la demande devrait passer"
	return ""
