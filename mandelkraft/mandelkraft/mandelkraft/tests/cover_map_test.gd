
extends SceneTree

# Harnais headless pour CoverMap (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/cover_map.gd").new()

func _verifier_declare() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.declare("lecture")
	return bool(v.get("ok", false))

func _verifier_marque() -> bool:
	var r: Object = _fabriquer()
	r.declare("lecture")
	var v: Dictionary = r.marque("lecture")
	return bool(v.get("ok", false)) and bool(v.get("resultat", {}).get("couvert", false))

func _verifier_pourcent() -> bool:
	var r: Object = _fabriquer()
	r.declare("a")
	r.declare("b")
	r.marque("a")
	var v: Dictionary = r.rapport()
	return int(v.get("resultat", {}).get("pourcent", 0)) == 50

func _verifier_manquants() -> bool:
	var r: Object = _fabriquer()
	r.declare("a")
	r.declare("b")
	r.marque("a")
	var v: Dictionary = r.rapport()
	return (v.get("resultat", {}).get("manquants", []) as Array).has("b")

func _verifier_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.marque("fantome")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	var dernier: Dictionary = {}
	while i < 200:
		dernier = r.declare("p" + str(i))
		i += 1
	return not bool(r.declare("de_trop").get("ok", true)) and bool(dernier.get("ok", false))

func _verifier_marque_double() -> bool:
	var r: Object = _fabriquer()
	r.declare("a")
	var v: Dictionary = r.declare("a")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["declare", _verifier_declare],
		["marque", _verifier_marque],
		["pourcent", _verifier_pourcent],
		["manquants", _verifier_manquants],
		["inconnu", _verifier_inconnu],
		["plafond", _verifier_plafond],
		["marque_double", _verifier_marque_double],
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
	print("covermap_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
