
extends SceneTree

# Harnais headless pour UserGuide (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/user_guide.gd").new()

func _verifier_section() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.section("Demarrage", "contenu")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("position", 0)) == 1

func _verifier_lit() -> bool:
	var r: Object = _fabriquer()
	r.section("Demarrage", "contenu")
	var v: Dictionary = r.lit("Demarrage")
	return str(v.get("resultat", {}).get("contenu", "")) == "contenu"

func _verifier_tdm() -> bool:
	var r: Object = _fabriquer()
	r.section("Demarrage", "a")
	r.section("Diagnostics", "b")
	var t: Array = r.tdm().get("resultat", {}).get("tdm", []) as Array
	return str(t[0]) == "1. Demarrage" and str(t[1]) == "2. Diagnostics"

func _verifier_rendu_ordonne() -> bool:
	var r: Object = _fabriquer()
	r.section("b", "1")
	r.section("a", "2")
	var t: Array = r.tdm().get("resultat", {}).get("tdm", []) as Array
	return str(t[0]) == "1. b" and str(t[1]) == "2. a"

func _verifier_inconnue() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("fantome")
	return not bool(v.get("ok", true))

func _verifier_double() -> bool:
	var r: Object = _fabriquer()
	r.section("Demarrage", "a")
	var v: Dictionary = r.section("Demarrage", "b")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 30:
		r.section("s" + str(i), "x")
		i += 1
	var v: Dictionary = r.section("de_trop", "x")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["section", _verifier_section],
		["lit", _verifier_lit],
		["tdm", _verifier_tdm],
		["rendu_ordonne", _verifier_rendu_ordonne],
		["inconnue", _verifier_inconnue],
		["double", _verifier_double],
		["plafond", _verifier_plafond],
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
	print("userguide_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
