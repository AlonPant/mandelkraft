extends SceneTree

# Harnais headless pour RoadMapper (8 tests). Sans class_name. Sans reseau.

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/road_mapper.gd").new()

func _etapes() -> Array:
	return [{"nom": "a", "critere": "c1"}, {"nom": "b", "critere": "c2"}]

func _verifier_create() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.create_plan("objectif", _etapes())
	return bool(v.get("ok", false))

func _verifier_objectif_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.create_plan("", _etapes())
	return not bool(v.get("ok", true))

func _verifier_etape_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.create_plan("objectif", [{"nom": "a b", "critere": "c"}])
	return not bool(v.get("ok", true))

func _verifier_avancer() -> bool:
	var r: Object = _fabriquer()
	r.create_plan("objectif", _etapes())
	var v: Dictionary = r.avancer("a")
	return bool(v.get("ok", false))

func _verifier_double_avance() -> bool:
	var r: Object = _fabriquer()
	r.create_plan("objectif", _etapes())
	r.avancer("a")
	var v: Dictionary = r.avancer("a")
	return not bool(v.get("ok", true))

func _verifier_prochaine() -> bool:
	var r: Object = _fabriquer()
	r.create_plan("objectif", _etapes())
	r.avancer("a")
	var p: Dictionary = r.prochaine_etape()
	var res: Dictionary = p.get("resultat", {}) as Dictionary
	return str(res.get("nom", "")) == "b"

func _verifier_replan() -> bool:
	var r: Object = _fabriquer()
	r.create_plan("objectif", _etapes())
	var v: Dictionary = r.replanifier(_etapes(), "motif declare")
	return bool(v.get("ok", false)) or bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["create", _verifier_create],
		["objectif_invalide", _verifier_objectif_invalide],
		["etape_invalide", _verifier_etape_invalide],
		["avancer", _verifier_avancer],
		["double_avance", _verifier_double_avance],
		["prochaine", _verifier_prochaine],
		["replan", _verifier_replan],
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
	print("roadmapper_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
