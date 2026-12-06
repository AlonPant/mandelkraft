
extends SceneTree

# Harnais headless pour SoakLite (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/soak_lite.gd").new()

func _verifier_stable_sans_fuite() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("propre", 500)
	return bool(v.get("resultat", {}).get("stable", false))

func _verifier_derive_avec_fuite() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("fuite", 500)
	return bool(v.get("resultat", {}).get("derive", false))

func _verifier_seuil() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("fuite", 40)
	return not bool(v.get("resultat", {}).get("derive", true))

func _verifier_compteur_iterations() -> bool:
	var r: Object = _fabriquer()
	r.lance("fuite", 40)
	var v: Dictionary = r.verdict()
	return int(v.get("resultat", {}).get("iterations", 0)) == 40

func _verifier_iterations_invalides() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("fuite", 0)
	return not bool(v.get("ok", true))

func _verifier_mode_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("mou", 10)
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lance("fuite", 10000)
	return bool(v.get("ok", false))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["stable_sans_fuite", _verifier_stable_sans_fuite],
		["derive_avec_fuite", _verifier_derive_avec_fuite],
		["seuil", _verifier_seuil],
		["compteur_iterations", _verifier_compteur_iterations],
		["iterations_invalides", _verifier_iterations_invalides],
		["mode_inconnu", _verifier_mode_inconnu],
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
	print("soaklite_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
