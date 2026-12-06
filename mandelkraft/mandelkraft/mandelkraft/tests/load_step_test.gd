
extends SceneTree

# Harnais headless pour LoadStep (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/load_step.gd").new()

func _verifier_palier_sous_budget() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.palier(10, 5.0)
	return bool(v.get("resultat", {}).get("conforme", false))

func _verifier_palier_depasse() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.palier(10, 50.0)
	return not bool(v.get("resultat", {}).get("conforme", true))

func _verifier_budget_par_requete() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/load_step.gd").new(0.5)
	var v: Dictionary = r.palier(100, 40.0)
	return bool(v.get("resultat", {}).get("conforme", false))

func _verifier_historique() -> bool:
	var r: Object = _fabriquer()
	r.palier(10, 1.0)
	var v: Dictionary = r.historique()
	return int(v.get("resultat", {}).get("paliers", 0)) == 1

func _verifier_paliers_croissants() -> bool:
	var r: Object = _fabriquer()
	r.palier(1, 1.0)
	r.palier(10, 1.0)
	r.palier(100, 1.0)
	var lignes: Array = r.historique().get("resultat", {}).get("lignes", []) as Array
	return int((lignes[0] as Dictionary).get("requetes", 0)) == 1 and int((lignes[2] as Dictionary).get("requetes", 0)) == 100

func _verifier_cout_negatif() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.palier(10, -1.0)
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	for i in range(21):
		r.palier(10, 1.0)
	var v: Dictionary = r.historique()
	return int(v.get("resultat", {}).get("paliers", 0)) == 20

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["palier_sous_budget", _verifier_palier_sous_budget],
		["palier_depasse", _verifier_palier_depasse],
		["budget_par_requete", _verifier_budget_par_requete],
		["historique", _verifier_historique],
		["paliers_croissants", _verifier_paliers_croissants],
		["cout_negatif", _verifier_cout_negatif],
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
	print("loadstep_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
