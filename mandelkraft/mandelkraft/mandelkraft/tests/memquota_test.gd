extends SceneTree

# Harnais headless pour MemQuota (8 tests). Sans class_name. Sans reseau.

func _verifier_set_quota() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	var r: Dictionary = q.set_quota("agent", 500)
	return bool(r.get("ok", false))

func _verifier_domaine_invalide() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	var r: Dictionary = q.set_quota("Domaine Majuscule", 500)
	return not bool(r.get("ok", true))

func _verifier_budget_hors_bornes() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	var r1: Dictionary = q.set_quota("ui", -1)
	var r2: Dictionary = q.set_quota("ui", 2000000000)
	return (not bool(r1.get("ok", true))) and (not bool(r2.get("ok", true)))

func _verifier_consume_refus() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	q.set_quota("tests", 100)
	q.consume("tests", 90)
	var r: Dictionary = q.consume("tests", 90)
	var res: Dictionary = r.get("resultat", {}) as Dictionary
	return int(res.get("consomme", 1)) == 0

func _verifier_mode_degrader() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	q.set_quota("index", 100, 1)
	q.consume("index", 60)
	var r: Dictionary = q.consume("index", 60)
	var res: Dictionary = r.get("resultat", {}) as Dictionary
	return int(res.get("consomme", 0)) == 40 and bool(res.get("degrade", false))

func _verifier_release() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	q.set_quota("agent", 100)
	q.consume("agent", 100)
	var r: Dictionary = q.release("agent", 40)
	var res: Dictionary = r.get("resultat", {}) as Dictionary
	return int(res.get("consommation", -1)) == 60

func _verifier_status() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	q.set_quota("agent", 200)
	q.set_quota("ui", 300)
	var st: Dictionary = q.status()
	var res: Dictionary = st.get("resultat", {}) as Dictionary
	return (res.get("lignes", []) as Array).size() == 2 and int(res.get("total_budget", 0)) == 500

func _verifier_self_test() -> bool:
	var q: Object = load("res://addons/mandelkrafter/ai/core/mem_quota.gd").new()
	var st: Dictionary = q.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["set_quota", _verifier_set_quota],
		["domaine_invalide", _verifier_domaine_invalide],
		["budget_hors_bornes", _verifier_budget_hors_bornes],
		["consume_refus", _verifier_consume_refus],
		["mode_degrader", _verifier_mode_degrader],
		["release", _verifier_release],
		["status", _verifier_status],
		["self_test", _verifier_self_test],
	]
	var echecs: int = 0
	for t in tests:
		var nom: String = (t as Array)[0] as String
		var fn: Callable = (t as Array)[1] as Callable
		var ok: bool = bool(fn.call())
		if ok:
			print("OK   " + nom)
		else:
			print("KO   " + nom)
			echecs += 1
	print("memquota_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
