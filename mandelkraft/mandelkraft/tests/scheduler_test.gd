extends RefCounted
## tests du Scheduler : soumission synchrone, gardes, budget borne, ordre
## de file par priorite (faux pool), annulation, depassement de budget.

class FauxPool extends RefCounted:
	## faux pool de threads : accepte les travaux sans les executer.
	var ids: int = 0

	func run(tag: String, callable: Callable) -> int:
		ids += 1
		return ids

	func poll() -> void:
		pass

	func results() -> Dictionary:
		return {}

func _job_const() -> int:
	return 42

func _job_lent() -> int:
	var debut: int = Time.get_ticks_msec()
	while Time.get_ticks_msec() - debut < 150:
		pass
	return 1

func test_submit_sync() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	s.set("force_sync", true)
	var r: Dictionary = s.call("submit", "t1", Callable(self, "_job_const"))
	if not bool(r.get("ok", false)):
		return "soumission attendue ok : " + str(r.get("error", ""))
	s.call("poll")
	var res: Array = s.call("take_results")
	if res.size() != 1:
		return "un resultat attendu, obtenu : " + str(res.size())
	var d: Dictionary = res[0]
	if int(d.get("resultat", 0)) != 42:
		return "resultat attendu 42"
	if bool(d.get("budget_depasse", true)):
		return "le budget ne devrait pas etre depasse"
	return ""

func test_tag_vide() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	var r: Dictionary = s.call("submit", "  ", Callable(self, "_job_const"))
	if bool(r.get("ok", true)):
		return "un tag vide devrait etre refuse"
	if str(r.get("error", "")) == "":
		return "l erreur devrait etre explicite"
	return ""

func test_callable_invalide() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	var r: Dictionary = s.call("submit", "t1", Callable(self, "methode_absente_xyz"))
	if bool(r.get("ok", true)):
		return "un callable invalide devrait etre refuse"
	return ""

func test_priorite_inconnue() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	var r: Dictionary = s.call("submit", "t1", Callable(self, "_job_const"), "urgente")
	if bool(r.get("ok", true)):
		return "une priorite inconnue devrait etre refusee"
	return ""

func test_budget_clamp() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	var r1: Dictionary = s.call("submit", "t1", Callable(self, "_job_const"), "normale", 999999)
	if int(r1.get("budget", 0)) != 60000:
		return "le budget devrait etre borne a 60000"
	var r2: Dictionary = s.call("submit", "t2", Callable(self, "_job_const"), "normale", 1)
	if int(r2.get("budget", 0)) != 100:
		return "le budget devrait etre borne a 100"
	return ""

func test_ordre_file() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	s.set("pool", FauxPool.new())
	var r1: Dictionary = s.call("submit", "a_basse", Callable(self, "_job_const"), "basse")
	var r2: Dictionary = s.call("submit", "b_haute", Callable(self, "_job_const"), "haute")
	var r3: Dictionary = s.call("submit", "c_normale", Callable(self, "_job_const"), "normale")
	if not bool(r1.get("ok", false)) or not bool(r2.get("ok", false)) or not bool(r3.get("ok", false)):
		return "les trois soumissions devraient etre acceptees"
	var tags: PackedStringArray = s.call("queue_tags")
	if tags.size() != 3:
		return "trois taches attendues en file, obtenu : " + str(tags.size())
	if str(tags[0]) != "b_haute" or str(tags[1]) != "c_normale" or str(tags[2]) != "a_basse":
		return "ordre attendu haute, normale, basse : " + " ".join(tags)
	s.call("poll")
	if int(s.call("pending_count")) != 2:
		return "deux taches actives attendues, obtenu : " + str(int(s.call("pending_count")))
	if int(s.call("queue_count")) != 1:
		return "une tache devrait rester en file"
	return ""

func test_cancel() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	s.set("pool", FauxPool.new())
	s.call("submit", "t1", Callable(self, "_job_const"))
	s.call("submit", "t2", Callable(self, "_job_const"))
	if not bool(s.call("cancel", "t1")):
		return "l annulation en file devrait reussir"
	if bool(s.call("cancel", "inconnu_xyz")):
		return "l annulation d un tag inconnu devrait echouer"
	if int(s.call("queue_count")) != 1:
		return "une tache devrait rester en file apres annulation"
	return ""

func test_depassement() -> String:
	var s: RefCounted = load("res://addons/mandelkrafter/ai/core/scheduler.gd").new()
	s.set("force_sync", true)
	s.call("submit", "lent", Callable(self, "_job_lent"), "normale", 100)
	s.call("poll")
	var res: Array = s.call("take_results")
	if res.size() != 1:
		return "un resultat attendu"
	var d: Dictionary = res[0]
	if not bool(d.get("budget_depasse", false)):
		return "le budget devrait etre signale depasse"
	if int(s.call("depassements")) != 1:
		return "un depassement attendu au compteur"
	return ""
