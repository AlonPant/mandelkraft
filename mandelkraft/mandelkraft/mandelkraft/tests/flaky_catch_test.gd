
extends SceneTree

# Harnais headless pour FlakyCatch (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/flaky_catch.gd").new()

func _verifier_stable() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rejoue("lecture", [true, true, true])
	return bool(v.get("resultat", {}).get("stable", false))

func _verifier_fragile() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rejoue("ecriture", [true, false, true])
	return bool(v.get("resultat", {}).get("fragile", false))

func _verifier_compte_bascules() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rejoue("purge", [false, true, false, false])
	return int(v.get("resultat", {}).get("bascules", 0)) == 2

func _verifier_sequence_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rejoue("vide", [])
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: Array = []
	var i: int = 0
	while i <= 100:
		gros.append(true)
		i += 1
	var v: Dictionary = r.rejoue("gros", gros)
	return not bool(v.get("ok", true))

func _verifier_verdict() -> bool:
	var r: Object = _fabriquer()
	r.rejoue("ecriture", [true, false, true, true])
	var v: Dictionary = r.verdict("ecriture")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("tours", 0)) == 4

func _verifier_tour_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rejoue("vide", [])
	return not bool(v.get("ok", true))

func _verifier_nom_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rejoue("", [true])
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["stable", _verifier_stable],
		["fragile", _verifier_fragile],
		["compte_bascules", _verifier_compte_bascules],
		["tour_vide", _verifier_tour_vide],
		["sequence_vide", _verifier_sequence_vide],
		["plafond", _verifier_plafond],
		["verdict", _verifier_verdict],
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
	print("flakycatch_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
