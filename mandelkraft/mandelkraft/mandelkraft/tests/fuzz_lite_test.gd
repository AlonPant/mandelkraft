
extends SceneTree

# Harnais headless pour FuzzLite (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/fuzz_lite.gd").new(7)

func _verifier_cible_tolerante() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("tolerant", 40)
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("echecs", 1)) == 0

func _verifier_cible_stricte() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("strict", 40)
	return int(v.get("resultat", {}).get("echecs", 0)) > 0

func _verifier_entree_vide() -> bool:
	var r: Object = _fabriquer()
	r.lance("strict", 40)
	var lignes: Array = r.rechecs().get("resultat", {}).get("lignes", []) as Array
	for e in lignes:
		if (e as Dictionary).get("entree", "") == "":
			return true
	return false

func _verifier_chaine_longue() -> bool:
	var r: Object = _fabriquer()
	r.lance("strict", 40)
	var lignes: Array = r.rechecs().get("resultat", {}).get("lignes", []) as Array
	for e in lignes:
		if (e as Dictionary).get("entree", "").find("x") >= 0:
			return true
	return false

func _verifier_entier_extreme() -> bool:
	var r: Object = _fabriquer()
	r.lance("strict", 40)
	var lignes: Array = r.rechecs().get("resultat", {}).get("lignes", []) as Array
	for e in lignes:
		if int((e as Dictionary).get("nombre", 0)) == 2147483647:
			return true
	return false

func _verifier_echecs_enregistres() -> bool:
	var r: Object = _fabriquer()
	r.lance("strict", 100)
	var v: Dictionary = r.rechecs()
	return int(v.get("resultat", {}).get("entrees", 0)) <= 50

func _verifier_iterations_invalides() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("strict", 0)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["cible_tolerante", _verifier_cible_tolerante],
		["cible_stricte", _verifier_cible_stricte],
		["entree_vide", _verifier_entree_vide],
		["chaine_longue", _verifier_chaine_longue],
		["entier_extreme", _verifier_entier_extreme],
		["echecs_enregistres", _verifier_echecs_enregistres],
		["iterations_invalides", _verifier_iterations_invalides],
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
	print("fuzzlite_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
