extends SceneTree

# Harnais headless pour Estim (8 tests). Sans class_name. Sans reseau.

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/estim.gd").new()

func _verifier_add() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.add("t1", 1.0, 2.0)
	return bool(v.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.add("t 1", 1.0, 2.0)
	return not bool(v.get("ok", true))

func _verifier_plage_inversee() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.add("t1", 5.0, 2.0)
	return not bool(v.get("ok", true))

func _verifier_record() -> bool:
	var e: Object = _fabriquer()
	e.add("t1", 1.0, 3.0)
	var v: Dictionary = e.record_reel("t1", 2.0)
	return bool(v.get("ok", false))

func _verifier_double_record() -> bool:
	var e: Object = _fabriquer()
	e.add("t1", 1.0, 3.0)
	e.record_reel("t1", 2.0)
	var v: Dictionary = e.record_reel("t1", 3.0)
	return not bool(v.get("ok", true))

func _verifier_tache_inconnue() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.record_reel("fantome", 1.0)
	return not bool(v.get("ok", true))

func _verifier_facteur() -> bool:
	var e: Object = _fabriquer()
	e.add("t1", 2.0, 4.0)
	e.record_reel("t1", 6.0)
	var f: Dictionary = e.facteur_correction()
	var res: Dictionary = f.get("resultat", {}) as Dictionary
	return float(res.get("facteur", 0.0)) == 1.5

func _verifier_self_test() -> bool:
	var e: Object = _fabriquer()
	var st: Dictionary = e.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["add", _verifier_add],
		["nom_invalide", _verifier_nom_invalide],
		["plage_inversee", _verifier_plage_inversee],
		["record", _verifier_record],
		["double_record", _verifier_double_record],
		["tache_inconnue", _verifier_tache_inconnue],
		["facteur", _verifier_facteur],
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
	print("estim_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
