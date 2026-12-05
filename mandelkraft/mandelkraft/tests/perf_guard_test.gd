extends RefCounted
## Tests du garde-fou de ressources PerfGuard : coherence des profils,
## choix du mode selon la memoire, application du mode eco (variables
## d environnement lues par OllamaClient), refus d un mode inconnu.
## chaque methode test_ renvoie "" si le test passe, sinon le message.

func _make_guard() -> Node:
	var script: GDScript = load("res://addons/mandelkrafter/ai/core/perf_guard.gd")
	if script == null:
		return null
	return script.new()

func test_profils_coherents() -> String:
	var profiles: Dictionary = PerfGuard.get_profiles()
	if profiles.size() != 3:
		return "3 modes attendus (eco, equilibre, performance), obtenu : " + str(profiles.size())
	var eco: Dictionary = {}
	var equi: Dictionary = {}
	var perf: Dictionary = {}
	var ev: Variant = profiles.get("eco", {})
	if ev is Dictionary:
		eco = ev
	var qv: Variant = profiles.get("equilibre", {})
	if qv is Dictionary:
		equi = qv
	var pv: Variant = profiles.get("performance", {})
	if pv is Dictionary:
		perf = pv
	if int(eco.get("max_turns", 0)) > int(equi.get("max_turns", 0)) or int(equi.get("max_turns", 0)) > int(perf.get("max_turns", 0)):
		return "les tours doivent croitre de eco a performance"
	if int(eco.get("num_parallel", 0)) != 1:
		return "le mode eco doit limiter ollama a 1 requete parallele"
	return ""

func test_choix_auto_selon_memoire() -> String:
	if PerfGuard.pick_auto_mode(500) != "eco":
		return "500 mo disponible devrait donner eco"
	if PerfGuard.pick_auto_mode(1500) != "equilibre":
		return "1500 mo disponible devrait donner equilibre"
	if PerfGuard.pick_auto_mode(4000) != "performance":
		return "4000 mo disponible devrait donner performance"
	return ""

func test_mode_eco_applique() -> String:
	var guard: Node = _make_guard()
	if guard == null:
		return "perf_guard.gd introuvable"
	var summary: String = str(guard.call("set_mode", "eco"))
	if not summary.contains("eco"):
		return "le resume devrait mentionner le mode eco : " + summary
	if OS.get_environment("MK_NUM_PARALLEL") != "1":
		return "le mode eco devrait fixer MK_NUM_PARALLEL a 1"
	if OS.get_environment("MK_KEEP_ALIVE") != "2m":
		return "le mode eco devrait fixer MK_KEEP_ALIVE a 2m"
	return ""

func test_mode_inconnu_refuse() -> String:
	var guard: Node = _make_guard()
	if guard == null:
		return "perf_guard.gd introuvable"
	guard.call("set_mode", "equilibre")
	var err: String = str(guard.call("set_mode", "turbo"))
	if not err.begins_with("ERROR"):
		return "un mode inconnu devrait etre refuse, obtenu : " + err
	if OS.get_environment("MK_NUM_PARALLEL") != "1":
		return "le mode equilibre devrait fixer MK_NUM_PARALLEL a 1"
	return ""
