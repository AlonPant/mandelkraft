
extends SceneTree

# Harnais headless pour Consolid (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/consolid.gd").new()

func _verifier_kit_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.kit("memkit", 8, 0)
	return bool(v.get("ok", false))

func _verifier_kit_en_echec() -> bool:
	var r: Object = _fabriquer()
	r.kit("logkit", 8, 2)
	var en_echec: Array = r.bilan().get("resultat", {}).get("en_echec", []) as Array
	return en_echec.has("logkit")

func _verifier_bilan() -> bool:
	var r: Object = _fabriquer()
	r.kit("a", 8, 0)
	r.kit("b", 8, 1)
	var v: Dictionary = r.bilan()
	return int(v.get("resultat", {}).get("tests", 0)) == 16 and int(v.get("resultat", {}).get("echecs", 0)) == 1

func _verifier_tous_ok() -> bool:
	var r: Object = _fabriquer()
	r.kit("a", 8, 0)
	r.kit("b", 8, 0)
	var en_echec: Array = r.bilan().get("resultat", {}).get("en_echec", ["x"]) as Array
	return en_echec.size() == 0

func _verifier_doublon() -> bool:
	var r: Object = _fabriquer()
	r.kit("a", 8, 0)
	var v: Dictionary = r.kit("a", 8, 0)
	return not bool(v.get("ok", true))

func _verifier_invalide() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.kit("", 8, 0)
	var b: Dictionary = r.kit("x", 8, 9)
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 200:
		r.kit("k" + str(i), 1, 0)
		i += 1
	var v: Dictionary = r.kit("de_trop", 1, 0)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["kit_ok", _verifier_kit_ok],
		["kit_en_echec", _verifier_kit_en_echec],
		["bilan", _verifier_bilan],
		["tous_ok", _verifier_tous_ok],
		["doublon", _verifier_doublon],
		["invalide", _verifier_invalide],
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
	print("consolid_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
