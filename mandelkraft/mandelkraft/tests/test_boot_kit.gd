extends RefCounted

## tests du BootstrapManager : enregistrement, plafond, execution,
## rapport, checkpoints avec session injectee (aucun disque, aucun reseau).

class FauxSession:
	var coups: int = 0

	func add_checkpoint(_label: String, _etat: Dictionary) -> Dictionary:
		coups += 1
		return {"ok": true, "index": 0, "error": ""}

class FauxRefus:
	func add_checkpoint(_label: String, _etat: Dictionary) -> Dictionary:
		return {"ok": false, "index": -1, "error": "refus"}

func _etape_ok() -> String:
	return ""

func _etape_err() -> String:
	return "boom"

func _etape_nombre() -> int:
	return 42

func _etape_note(nom: String, trace: Array) -> String:
	trace.append(nom)
	return ""

func _make_manager() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/bootstrap_manager.gd").new()

# --- enregistrement --------------------------------------------------------

func test_register_et_compte() -> String:
	var bm: RefCounted = _make_manager()
	if not bool(bm.call("register_step", "a", Callable(self, "_etape_ok"))):
		return "register_step devrait accepter une etape valide"
	if not bool(bm.call("register_step", "b", Callable(self, "_etape_ok"))):
		return "register_step devrait accepter une seconde etape"
	if int(bm.call("step_count")) != 2:
		return "step_count devrait valoir 2"
	if bool(bm.call("register_step", "", Callable(self, "_etape_ok"))):
		return "un nom vide devrait etre refuse"
	if bool(bm.call("register_step", "c", Callable())):
		return "un callable invalide devrait etre refuse"
	return ""

func test_doublon() -> String:
	var bm: RefCounted = _make_manager()
	bm.call("register_step", "a", Callable(self, "_etape_ok"))
	if bool(bm.call("register_step", "a", Callable(self, "_etape_ok"))):
		return "un nom deja enregistre devrait etre refuse"
	if int(bm.call("step_count")) != 1:
		return "le doublon ne devrait pas etre compte"
	return ""

func test_plafond() -> String:
	var bm: RefCounted = _make_manager()
	var i: int = 0
	while i < 64:
		bm.call("register_step", "etape_" + str(i), Callable(self, "_etape_ok"))
		i += 1
	if bool(bm.call("register_step", "en_trop", Callable(self, "_etape_ok"))):
		return "la 65e etape devrait etre refusee (plafond 64)"
	return ""

# --- execution -------------------------------------------------------------

func test_run_ok() -> String:
	var bm: RefCounted = _make_manager()
	bm.call("register_step", "a", Callable(self, "_etape_ok"))
	bm.call("register_step", "b", Callable(self, "_etape_ok"))
	if int(bm.call("run")) != 0:
		return "run devrait rendre 0 echec"
	if not bool(bm.call("is_done")):
		return "is_done devrait etre vrai apres run"
	var res: Array = bm.call("results")
	if res.size() != 2:
		return "results devrait contenir 2 entrees"
	if int(bm.call("failure_count")) != 0:
		return "failure_count devrait valoir 0"
	if not str(bm.call("get_report")).contains("[OK] a"):
		return "le rapport devrait marquer l etape a comme OK"
	return ""

func test_run_echec() -> String:
	var bm: RefCounted = _make_manager()
	bm.call("register_step", "bien", Callable(self, "_etape_ok"))
	bm.call("register_step", "mal", Callable(self, "_etape_err"))
	if int(bm.call("run")) != 1:
		return "run devrait rendre 1 echec"
	if int(bm.call("failure_count")) != 1:
		return "failure_count devrait valoir 1"
	var rapport: String = str(bm.call("get_report"))
	if not rapport.contains("[ECHEC] mal") or not rapport.contains("boom"):
		return "le rapport devrait contenir l echec et son message"
	return ""

func test_type_inattendu() -> String:
	var bm: RefCounted = _make_manager()
	bm.call("register_step", "nombre", Callable(self, "_etape_nombre"))
	if int(bm.call("run")) != 1:
		return "une etape qui ne rend pas une chaine devrait echouer"
	if not str(bm.call("get_report")).contains("type de retour inattendu"):
		return "le rapport devrait expliquer le type inattendu"
	return ""

func test_ordre() -> String:
	var trace: Array = []
	var bm: RefCounted = _make_manager()
	bm.call("register_step", "a", Callable(self, "_etape_note").bind("a", trace))
	bm.call("register_step", "b", Callable(self, "_etape_note").bind("b", trace))
	bm.call("register_step", "c", Callable(self, "_etape_note").bind("c", trace))
	bm.call("run")
	if trace.size() != 3 or str(trace[0]) != "a" or str(trace[1]) != "b" or str(trace[2]) != "c":
		return "les etapes devraient s executer dans l ordre d enregistrement"
	return ""

# --- checkpoints -----------------------------------------------------------

func test_checkpoint_avec_session() -> String:
	var bm: RefCounted = _make_manager()
	var faux: FauxSession = FauxSession.new()
	bm.set("session", faux)
	var v: Variant = bm.call("checkpoint", "demarrage IDE")
	if not (v is String) or not str(v).contains("demarrage IDE"):
		return "checkpoint devrait rendre un horodatage + libelle"
	if faux.coups != 1:
		return "le gestionnaire de session devrait avoir ete appele"
	return ""

func test_checkpoint_refus() -> String:
	var bm: RefCounted = _make_manager()
	bm.set("session", FauxRefus.new())
	if not str(bm.call("checkpoint", "x")).contains("(checkpoint refuse)"):
		return "un refus du gestionnaire de session devrait etre signale"
	return ""

func test_checkpoint_sans_session() -> String:
	var bm: RefCounted = _make_manager()
	if not str(bm.call("checkpoint", "x")).contains("x"):
		return "sans session, checkpoint devrait rendre l horodatage seul"
	return ""
