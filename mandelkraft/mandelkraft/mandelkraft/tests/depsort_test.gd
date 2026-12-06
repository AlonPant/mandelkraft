extends SceneTree

# Harnais headless pour DepSort (8 tests). Sans class_name. Sans reseau.

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/dep_sort.gd").new()

func _verifier_ajout() -> bool:
	var d: Object = _fabriquer()
	var v: Dictionary = d.ajouter_tache("a", [])
	return bool(v.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var d: Object = _fabriquer()
	var v: Dictionary = d.ajouter_tache("a b", [])
	return not bool(v.get("ok", true))

func _verifier_tri_simple() -> bool:
	var d: Object = _fabriquer()
	d.ajouter_tache("b", ["a"])
	d.ajouter_tache("a", [])
	var t: Dictionary = d.trier()
	var ordre: Array = (t.get("resultat", {}) as Dictionary).get("ordre", []) as Array
	return ordre.size() == 2 and str(ordre[0]) == "a"

func _verifier_cycle() -> bool:
	var d: Object = _fabriquer()
	d.ajouter_tache("x", ["y"])
	d.ajouter_tache("y", ["x"])
	var t: Dictionary = d.trier()
	return not bool(t.get("ok", true))

func _verifier_dependance_inconnue() -> bool:
	var d: Object = _fabriquer()
	d.ajouter_tache("a", ["fantome"])
	var t: Dictionary = d.trier()
	return not bool(t.get("ok", true))

func _verifier_niveaux() -> bool:
	var d: Object = _fabriquer()
	d.ajouter_tache("a", [])
	d.ajouter_tache("b", [])
	d.ajouter_tache("c", ["a", "b"])
	var t: Dictionary = d.trier()
	var res: Dictionary = t.get("resultat", {}) as Dictionary
	return int(res.get("parallelisme_max", 0)) == 2

func _verifier_verifier_cycles() -> bool:
	var d: Object = _fabriquer()
	d.ajouter_tache("a", [])
	var c: Dictionary = d.verifier_cycles()
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	return not bool(res.get("cycle", true))

func _verifier_self_test() -> bool:
	var d: Object = _fabriquer()
	var st: Dictionary = d.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajout", _verifier_ajout],
		["nom_invalide", _verifier_nom_invalide],
		["tri_simple", _verifier_tri_simple],
		["cycle", _verifier_cycle],
		["dependance_inconnue", _verifier_dependance_inconnue],
		["niveaux", _verifier_niveaux],
		["verifier_cycles", _verifier_verifier_cycles],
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
	print("depsort_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
