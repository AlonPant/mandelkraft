extends SceneTree

# Harnais headless pour TimeSlice (8 tests). Sans class_name. Sans reseau.

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/time_slice.gd").new()

func _verifier_plan() -> bool:
	var t: Object = _fabriquer()
	var v: Dictionary = t.planifier("tache", 10.0, 3.0)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(v.get("ok", false)) and int(res.get("tranches", 0)) == 4

func _verifier_nom_invalide() -> bool:
	var t: Object = _fabriquer()
	var v: Dictionary = t.planifier("t a c h e", 10.0, 3.0)
	return not bool(v.get("ok", true))

func _verifier_budget_invalide() -> bool:
	var t: Object = _fabriquer()
	var v: Dictionary = t.planifier("tache", 10.0, 11.0)
	return not bool(v.get("ok", true))

func _verifier_cycle() -> bool:
	var t: Object = _fabriquer()
	t.planifier("tache", 6.0, 2.0)
	t.demarrer_tranche()
	var v: Dictionary = t.terminer_tranche(true)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(v.get("ok", false))

func _verifier_double_demarrage() -> bool:
	var t: Object = _fabriquer()
	t.planifier("tache", 6.0, 2.0)
	t.demarrer_tranche()
	var v: Dictionary = t.demarrer_tranche()
	return not bool(v.get("ok", true))

func _verifier_point_reprise() -> bool:
	var t: Object = _fabriquer()
	t.planifier("tache", 6.0, 2.0)
	t.demarrer_tranche()
	t.terminer_tranche(true)
	var pr: Dictionary = t.point_reprise()
	var res: Dictionary = pr.get("resultat", {}) as Dictionary
	return int(res.get("index", -1)) == 1

func _verifier_status() -> bool:
	var t: Object = _fabriquer()
	t.planifier("tache", 6.0, 2.0)
	t.demarrer_tranche()
	t.terminer_tranche(true)
	var s: Dictionary = t.status()
	var res: Dictionary = s.get("resultat", {}) as Dictionary
	return int(res.get("faites", 0)) == 1 and int(res.get("total", 0)) == 3

func _verifier_self_test() -> bool:
	var t: Object = _fabriquer()
	var st: Dictionary = t.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["plan", _verifier_plan],
		["nom_invalide", _verifier_nom_invalide],
		["budget_invalide", _verifier_budget_invalide],
		["cycle", _verifier_cycle],
		["double_demarrage", _verifier_double_demarrage],
		["point_reprise", _verifier_point_reprise],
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
	print("timeslice_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
