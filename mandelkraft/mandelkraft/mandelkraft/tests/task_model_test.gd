
extends SceneTree

# Harnais headless pour TaskModel (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var t: Object = load("res://addons/mandelkrafter/ai/core/task_model.gd").new()
	t.set_route("resume", "mini", "nano")
	return t

func _verifier_set_ok() -> bool:
	var t: Object = _fabriquer()
	var v: Dictionary = t.set_route("traduction", "mini", "nano")
	return bool(v.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var t: Object = _fabriquer()
	var v: Dictionary = t.set_route("x invalide", "mini", "nano")
	return not bool(v.get("ok", true))

func _verifier_type_inconnu() -> bool:
	var t: Object = _fabriquer()
	var v: Dictionary = t.route("inconnu", ["mini"])
	return not bool(v.get("ok", true))

func _verifier_route_directe() -> bool:
	var t: Object = _fabriquer()
	var v: Dictionary = t.route("resume", ["mini", "nano"])
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("choix", "") as String) == "mini"

func _verifier_route_repli() -> bool:
	var t: Object = _fabriquer()
	var v: Dictionary = t.route("resume", ["nano"])
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("choix", "") as String) == "nano" and bool(res.get("repli_utilise", false))

func _verifier_rien_disponible() -> bool:
	var t: Object = _fabriquer()
	var v: Dictionary = t.route("resume", ["autre"])
	return not bool(v.get("ok", true))

func _verifier_journal() -> bool:
	var t: Object = _fabriquer()
	t.route("resume", ["mini"])
	var v: Dictionary = t.journal()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 1

func _verifier_self_test() -> bool:
	var t: Object = _fabriquer()
	var st: Dictionary = t.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["set_ok", _verifier_set_ok],
		["nom_invalide", _verifier_nom_invalide],
		["type_inconnu", _verifier_type_inconnu],
		["route_directe", _verifier_route_directe],
		["route_repli", _verifier_route_repli],
		["rien_disponible", _verifier_rien_disponible],
		["journal", _verifier_journal],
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
	print("taskmodel_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
