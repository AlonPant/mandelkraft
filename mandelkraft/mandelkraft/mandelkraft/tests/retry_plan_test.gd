
extends SceneTree

# Harnais headless pour RetryPlan (8 tests). Sans class_name. Sans reseau.
func _fabriquer_lineaire() -> Object:
	var r: Object = load("res://addons/mandelkrafter/ai/core/retry_plan.gd").new()
	r.configure("lineaire", 10)
	return r

func _verifier_lineaire() -> bool:
	var r: Object = _fabriquer_lineaire()
	var a: Dictionary = r.delai(0)
	var b: Dictionary = r.delai(2)
	return int(a.get("resultat", {}).get("delai", 0)) == 10 and int(b.get("resultat", {}).get("delai", 0)) == 30

func _verifier_exponentiel() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/retry_plan.gd").new()
	r.configure("exponentiel", 10)
	var a: Dictionary = r.delai(0)
	var b: Dictionary = r.delai(3)
	return int(a.get("resultat", {}).get("delai", 0)) == 10 and int(b.get("resultat", {}).get("delai", 0)) == 80

func _verifier_plafond_delai() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/retry_plan.gd").new()
	r.configure("exponentiel", 600)
	var v: Dictionary = r.delai(4)
	return int(v.get("resultat", {}).get("delai", 0)) == 3600

func _verifier_max_echecs() -> bool:
	var r: Object = _fabriquer_lineaire()
	var v: Dictionary = r.delai(5)
	return bool(v.get("resultat", {}).get("abandon", false)) and int(v.get("resultat", {}).get("delai", 9)) == 0

func _verifier_echecs_zero() -> bool:
	var r: Object = _fabriquer_lineaire()
	var v: Dictionary = r.delai(0)
	return int(v.get("resultat", {}).get("delai", 0)) == 10

func _verifier_plan_invalide() -> bool:
	var r: Object = _fabriquer_lineaire()
	var a: Dictionary = r.configure("au_pif", 10)
	var b: Dictionary = r.configure("lineaire", 0)
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_plan_complet() -> bool:
	var r: Object = _fabriquer_lineaire()
	var delais: Array = r.plan().get("resultat", {}).get("delais", []) as Array
	return delais.size() == 5 and int(delais[4]) == 0

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer_lineaire()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["lineaire", _verifier_lineaire],
		["exponentiel", _verifier_exponentiel],
		["plafond_delai", _verifier_plafond_delai],
		["max_echecs", _verifier_max_echecs],
		["echecs_zero", _verifier_echecs_zero],
		["plan_invalide", _verifier_plan_invalide],
		["plan_complet", _verifier_plan_complet],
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
	print("retryplan_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
