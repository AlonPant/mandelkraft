
extends SceneTree

# Harnais headless pour BinIndex (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/bin_index.gd").new()

func _verifier_marque_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.marque("a", true)
	return bool(v.get("ok", false))

func _verifier_present_absent() -> bool:
	var r: Object = _fabriquer()
	r.marque("a", true)
	var v: Dictionary = r.presents()
	var cles: Array = v.get("resultat", {}).get("cles", []) as Array
	return cles.has("a")

func _verifier_bascule() -> bool:
	var r: Object = _fabriquer()
	r.marque("a", true)
	var v: Dictionary = r.bascule("a")
	return bool(v.get("ok", false)) and not bool(v.get("resultat", {}).get("present", true))

func _verifier_presents() -> bool:
	var r: Object = _fabriquer()
	r.marque("a", false)
	r.marque("b", true)
	var v: Dictionary = r.presents()
	return int(v.get("resultat", {}).get("total", 0)) == 1

func _verifier_absents_intervalle() -> bool:
	var r: Object = _fabriquer()
	r.marque("a", true)
	r.marque("b", false)
	r.marque("c", true)
	r.marque("d", false)
	var v: Dictionary = r.absents(0, 4)
	return int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_doublon_ok() -> bool:
	var r: Object = _fabriquer()
	r.marque("a", true)
	var v: Dictionary = r.marque("a", false)
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("total", 0)) == 1

func _verifier_cle_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.marque("mauvaise cle!", true)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["marque_ok", _verifier_marque_ok],
		["present_absent", _verifier_present_absent],
		["bascule", _verifier_bascule],
		["presents", _verifier_presents],
		["absents_intervalle", _verifier_absents_intervalle],
		["doublon_ok", _verifier_doublon_ok],
		["cle_invalide", _verifier_cle_invalide],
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
	print("binindex_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
