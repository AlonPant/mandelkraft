extends SceneTree

# Harnais headless pour WarmUp (8 tests). Sans class_name. Sans reseau.

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/warmup.gd").new()

func _verifier_declare() -> bool:
	var w: Object = _fabriquer()
	var r: Dictionary = w.declare_etape("index", 1, 100, Callable(self, "_ok"))
	return bool(r.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var w: Object = _fabriquer()
	var r: Dictionary = w.declare_etape("", 1, 100, Callable(self, "_ok"))
	return not bool(r.get("ok", true))

func _verifier_ordre() -> bool:
	var w: Object = _fabriquer()
	w.declare_etape("c", 3, 100, Callable(self, "_ok"))
	w.declare_etape("a", 1, 100, Callable(self, "_ok"))
	w.declare_etape("b", 2, 100, Callable(self, "_ok"))
	var p: Dictionary = w.plan()
	var etapes: Array = (p.get("resultat", {}) as Dictionary).get("etapes", []) as Array
	return str((etapes[0] as Dictionary).get("nom", "")) == "a" and str((etapes[2] as Dictionary).get("nom", "")) == "c"

func _verifier_run() -> bool:
	var w: Object = _fabriquer()
	w.declare_etape("a", 1, 100, Callable(self, "_ok"))
	w.declare_etape("b", 2, 100, Callable(self, "_ko"))
	var r: Dictionary = w.run(5000)
	var res: Dictionary = r.get("resultat", {}) as Dictionary
	return int(res.get("faites", 0)) == 1 and int(res.get("sautees", 1)) == 0

func _verifier_budget_invalide() -> bool:
	var w: Object = _fabriquer()
	var r: Dictionary = w.declare_etape("x", 1, 99999999, Callable(self, "_ok"))
	return not bool(r.get("ok", true))

func _verifier_plafond_total() -> bool:
	var w: Object = _fabriquer()
	var r: Dictionary = w.run(-1)
	return not bool(r.get("ok", true))

func _verifier_redeclaration() -> bool:
	var w: Object = _fabriquer()
	w.declare_etape("index", 1, 100, Callable(self, "_ok"))
	var r: Dictionary = w.declare_etape("index", 5, 100, Callable(self, "_ko"))
	var p: Dictionary = w.plan()
	var etapes: Array = (p.get("resultat", {}) as Dictionary).get("etapes", []) as Array
	return bool(r.get("ok", false)) and etapes.size() == 1 and int((etapes[0] as Dictionary).get("priorite", 0)) == 5

func _verifier_self_test() -> bool:
	var w: Object = _fabriquer()
	var st: Dictionary = w.self_test()
	return bool(st.get("ok", false))

func _ok() -> bool:
	return true

func _ko() -> bool:
	return false

func _initialize() -> void:
	var tests: Array = [
		["declare", _verifier_declare],
		["nom_invalide", _verifier_nom_invalide],
		["ordre", _verifier_ordre],
		["run", _verifier_run],
		["budget_invalide", _verifier_budget_invalide],
		["plafond_total", _verifier_plafond_total],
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
	print("warmup_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
