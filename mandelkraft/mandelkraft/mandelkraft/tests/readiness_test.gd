
extends SceneTree

# Harnais headless pour Readiness (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/readiness.gd").new()

func _verifier_score_pondere() -> bool:
	var r: Object = _fabriquer()
	r.critere("tests", 8, true)
	r.critere("docs", 2, false)
	var v: Dictionary = r.score()
	return int(v.get("resultat", {}).get("score", 0)) == 80

func _verifier_niveau_vert() -> bool:
	var r: Object = _fabriquer()
	r.critere("tests", 5, true)
	var v: Dictionary = r.score()
	return str(v.get("resultat", {}).get("niveau", "")) == "vert"

func _verifier_niveau_orange() -> bool:
	var r: Object = _fabriquer()
	r.critere("a", 1, true)
	r.critere("b", 1, false)
	var v: Dictionary = r.score()
	return str(v.get("resultat", {}).get("niveau", "")) == "orange"

func _verifier_niveau_rouge() -> bool:
	var r: Object = _fabriquer()
	r.critere("a", 1, false)
	var v: Dictionary = r.score()
	return str(v.get("resultat", {}).get("niveau", "")) == "rouge"

func _verifier_sans_criteres() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.score()
	return not bool(v.get("ok", true))

func _verifier_invalide() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.critere("x", 0, true)
	var b: Dictionary = r.critere("", 5, true)
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_double() -> bool:
	var r: Object = _fabriquer()
	r.critere("tests", 5, true)
	var v: Dictionary = r.critere("tests", 5, true)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["score_pondere", _verifier_score_pondere],
		["niveau_vert", _verifier_niveau_vert],
		["niveau_orange", _verifier_niveau_orange],
		["niveau_rouge", _verifier_niveau_rouge],
		["sans_criteres", _verifier_sans_criteres],
		["invalide", _verifier_invalide],
		["double", _verifier_double],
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
	print("readiness_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
