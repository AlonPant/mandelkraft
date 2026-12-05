extends RefCounted
## tests de BenchmarkSuite : enregistrement, doublons, plafond, mesures,
## refus pendant une activite lourde, historique et rapport. aucun reseau.

var _sink: int = 0

func _bs() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/benchmark_suite.gd").new()

func _bench_calcul() -> void:
	var total: int = 0
	var i: int = 0
	while i < 200:
		total += i * 2
		i += 1
	_sink = total

func test_register_et_liste() -> String:
	var b: RefCounted = _bs()
	var r: Dictionary = b.call("register", "calcul", Callable(self, "_bench_calcul"), 5)
	if not bool(r.get("ok", false)):
		return "enregistrement attendu ok : " + str(r.get("error", ""))
	if int(b.call("count")) != 1:
		return "compte 1 attendu"
	var noms: Array = b.call("list_benchs")
	if (noms as Array).size() != 1 or str(noms[0]) != "calcul":
		return "liste de bancs attendue : calcul"
	return ""

func test_doublon_et_nom_refuses() -> String:
	var b: RefCounted = _bs()
	b.call("register", "calcul", Callable(self, "_bench_calcul"), 5)
	var dbl: Dictionary = b.call("register", "calcul", Callable(self, "_bench_calcul"), 5)
	if bool(dbl.get("ok", true)):
		return "un doublon de banc devrait etre refuse"
	var vide: Dictionary = b.call("register", "", Callable(self, "_bench_calcul"), 5)
	if bool(vide.get("ok", true)):
		return "un nom vide devrait etre refuse"
	if int(b.call("count")) != 1:
		return "le compte ne devrait pas bouger apres les refus"
	return ""

func test_plafond_bancs() -> String:
	var b: RefCounted = _bs()
	var i: int = 0
	while i < 32:
		var r: Dictionary = b.call("register", "banc_" + str(i), Callable(self, "_bench_calcul"), 1)
		if not bool(r.get("ok", false)):
			return "les 32 premiers bancs devraient passer : " + str(r.get("error", ""))
		i += 1
	var trop: Dictionary = b.call("register", "banc_en_trop", Callable(self, "_bench_calcul"), 1)
	if bool(trop.get("ok", true)):
		return "le 33e banc devrait etre refuse (plafond 32)"
	if not bool(b.call("remove", "banc_0")):
		return "le retrait d un banc devrait reussir"
	if int(b.call("count")) != 31:
		return "compte 31 attendu apres retrait"
	return ""

func test_callable_invalide() -> String:
	var b: RefCounted = _bs()
	var r: Dictionary = b.call("register", "banccasse", Callable(), 5)
	if bool(r.get("ok", true)):
		return "un callable invalide devrait etre refuse"
	return ""

func test_run_mesures() -> String:
	var b: RefCounted = _bs()
	b.call("register", "calcul", Callable(self, "_bench_calcul"), 5)
	var r: Dictionary = b.call("run", "calcul")
	if not bool(r.get("ok", false)):
		return "run attendu ok : " + str(r.get("error", ""))
	if int(r.get("iterations", 0)) != 5:
		return "5 iterations attendues"
	var mn: int = int(r.get("min_us", -1))
	var mx: int = int(r.get("max_us", -1))
	if mn < 0 or mx < mn:
		return "mesures incoherentes : min " + str(mn) + " max " + str(mx)
	if float(r.get("moy_us", -1.0)) < float(mn) or float(r.get("moy_us", 0.0)) > float(mx):
		return "la moyenne devrait rester entre min et max"
	return ""

func test_run_inconnu() -> String:
	var b: RefCounted = _bs()
	var r: Dictionary = b.call("run", "inexistant")
	if bool(r.get("ok", true)):
		return "un banc inconnu devrait echouer"
	if str(r.get("error", "")).is_empty():
		return "un message d erreur est attendu"
	return ""

func test_busy_refuse() -> String:
	var b: RefCounted = _bs()
	b.set("busy_check", Callable(self, "_toujours_occupe"))
	b.call("register", "calcul", Callable(self, "_bench_calcul"), 5)
	var r: Dictionary = b.call("run", "calcul")
	if bool(r.get("ok", true)):
		return "un run pendant une activite lourde devrait etre refuse"
	b.set("busy_check", Callable())
	var r2: Dictionary = b.call("run", "calcul")
	if not bool(r2.get("ok", false)):
		return "sans busy_check le run devrait passer : " + str(r2.get("error", ""))
	return ""

func _toujours_occupe() -> bool:
	return true

func test_run_all_results_report() -> String:
	var b: RefCounted = _bs()
	b.call("register", "calcul", Callable(self, "_bench_calcul"), 2)
	b.call("register", "calcul2", Callable(self, "_bench_calcul"), 2)
	var tous: Array = b.call("run_all")
	if (tous as Array).size() != 2:
		return "run_all devrait retourner 2 resultats"
	var res: Array = b.call("results")
	if (res as Array).size() != 2:
		return "results devrait contenir 2 entrees"
	var rep: String = str(b.call("report"))
	if not rep.contains("calcul"):
		return "le rapport devrait citer les bancs"
	b.call("clear_results")
	if (b.call("results") as Array).size() != 0:
		return "results devrait etre vide apres clear_results"
	b.call("reset")
	if int(b.call("count")) != 0:
		return "compte 0 attendu apres reset"
	return ""
