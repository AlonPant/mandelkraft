
extends SceneTree

# Harnais headless pour NightWindow (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var r: Object = load("res://addons/mandelkrafter/ai/core/night_window.gd").new()
	r.configure(22, 6)
	return r

func _verifier_fenetre_simple() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/night_window.gd").new()
	r.configure(8, 12)
	var v: Dictionary = r.dedans(14)
	return not bool(v.get("resultat", {}).get("dedans", true))

func _verifier_cheval_minuit() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.dedans(23)
	var b: Dictionary = r.dedans(3)
	return bool(a.get("resultat", {}).get("dedans", false)) and bool(b.get("resultat", {}).get("dedans", false))

func _verifier_borne_debut() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.dedans(22)
	return bool(v.get("resultat", {}).get("dedans", false))

func _verifier_borne_fin() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.dedans(6)
	return not bool(v.get("resultat", {}).get("dedans", true))

func _verifier_restant() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.restant(23)
	return int(v.get("resultat", {}).get("heures_restantes", 0)) == 7

func _verifier_fenetre_invalide() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/night_window.gd").new()
	var a: Dictionary = r.configure(25, 6)
	var b: Dictionary = r.configure(9, 9)
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_heures_self() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.restant(2)
	return int(v.get("resultat", {}).get("heures_restantes", 0)) == 4

func _verifier_self_test() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/night_window.gd").new()
	r.configure(22, 6)
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["fenetre_simple", _verifier_fenetre_simple],
		["cheval_minuit", _verifier_cheval_minuit],
		["borne_debut", _verifier_borne_debut],
		["borne_fin", _verifier_borne_fin],
		["restant", _verifier_restant],
		["fenetre_invalide", _verifier_fenetre_invalide],
		["heures_self", _verifier_heures_self],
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
	print("nightwindow_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
