
extends SceneTree

# Harnais headless pour TaskGraph (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/task_graph.gd").new()

func _verifier_tache_sans_dep() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("base", [])
	return bool(v.get("ok", false))

func _verifier_ordre_dependances() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("base", [])
	r.ajoute("milieu", ["base"])
	r.ajoute("fin", ["milieu"])
	var o: Array = r.ordre().get("resultat", {}).get("ordre", []) as Array
	return o.find("base") < o.find("milieu") and o.find("milieu") < o.find("fin")

func _verifier_cycle() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a", [])
	r.ajoute("b", ["a"])
	r.ajoute("c", ["b"])
	r._taches["a"] = ["c"]
	var v: Dictionary = r.ordre()
	return not bool(v.get("ok", true))

func _verifier_tache_inconnue() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("x", ["fantome"])
	return not bool(v.get("ok", true))

func _verifier_double() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("base", [])
	var v: Dictionary = r.ajoute("base", [])
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 50:
		r.ajoute("t" + str(i), [])
		i += 1
	var v: Dictionary = r.ajoute("de_trop", [])
	return not bool(v.get("ok", true))

func _verifier_ordre_complet() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a", [])
	r.ajoute("b", ["a"])
	var o: Array = r.ordre().get("resultat", {}).get("ordre", []) as Array
	return o.size() == 2

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["tache_sans_dep", _verifier_tache_sans_dep],
		["ordre_dependances", _verifier_ordre_dependances],
		["cycle", _verifier_cycle],
		["tache_inconnue", _verifier_tache_inconnue],
		["double", _verifier_double],
		["plafond", _verifier_plafond],
		["ordre_complet", _verifier_ordre_complet],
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
	print("taskgraph_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
