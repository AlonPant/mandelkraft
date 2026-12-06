
extends SceneTree

# Harnais headless pour EdgeCase (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/edgecase.gd").new()

func _verifier_cas_tolerant() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue("tolerant")
	return int(v.get("resultat", {}).get("refuses", 1)) == 0

func _verifier_cas_strict() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue("strict")
	return int(v.get("resultat", {}).get("refuses", 0)) == 3

func _verifier_taille_zero() -> bool:
	var r: Object = _fabriquer()
	r.joue("strict")
	var refuses: Array = r.rapport().get("resultat", {}).get("refuses", []) as Array
	return refuses.has("taille_zero")

func _verifier_un_element() -> bool:
	var r: Object = _fabriquer()
	r.joue("strict")
	var refuses: Array = r.rapport().get("resultat", {}).get("refuses", []) as Array
	return not refuses.has("un_element")

func _verifier_taille_max() -> bool:
	var r: Object = _fabriquer()
	r.joue("strict")
	var refuses: Array = r.rapport().get("resultat", {}).get("refuses", []) as Array
	return not refuses.has("taille_max")

func _verifier_negatif() -> bool:
	var r: Object = _fabriquer()
	r.joue("strict")
	var refuses: Array = r.rapport().get("resultat", {}).get("refuses", []) as Array
	return refuses.has("negatif")

func _verifier_rapport() -> bool:
	var r: Object = _fabriquer()
	r.joue("strict")
	var refuses: Array = r.rapport().get("resultat", {}).get("refuses", []) as Array
	return refuses.size() == 3

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["cas_tolerant", _verifier_cas_tolerant],
		["cas_strict", _verifier_cas_strict],
		["taille_zero", _verifier_taille_zero],
		["un_element", _verifier_un_element],
		["taille_max", _verifier_taille_max],
		["negatif", _verifier_negatif],
		["rapport", _verifier_rapport],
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
	print("edgecase_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
