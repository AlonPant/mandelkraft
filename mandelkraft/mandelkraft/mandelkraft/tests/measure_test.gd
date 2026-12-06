
extends SceneTree

# Harnais headless pour Measure (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/measure.gd").new()

func _verifier_moyenne() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.stats([10, 20, 30, 40])
	return int(v.get("resultat", {}).get("moyenne", 0)) == 25

func _verifier_min_max() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.stats([10, 20, 30, 40])
	return int(v.get("resultat", {}).get("min", 0)) == 10 and int(v.get("resultat", {}).get("max", 0)) == 40

func _verifier_liste_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.stats([])
	return not bool(v.get("ok", true))

func _verifier_negatifs() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.stats([-5, 5, 0])
	return int(v.get("resultat", {}).get("min", 9)) == -5

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: Array = []
	var i: int = 0
	while i <= 1000:
		gros.append(1)
		i += 1
	var v: Dictionary = r.stats(gros)
	return not bool(v.get("ok", true))

func _verifier_duree() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.duree(10, 70)
	return int(v.get("resultat", {}).get("duree", 0)) == 60

func _verifier_duree_negative() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.duree(70, 10)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["moyenne", _verifier_moyenne],
		["min_max", _verifier_min_max],
		["liste_vide", _verifier_liste_vide],
		["negatifs", _verifier_negatifs],
		["plafond", _verifier_plafond],
		["duree", _verifier_duree],
		["duree_negative", _verifier_duree_negative],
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
	print("measure_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
