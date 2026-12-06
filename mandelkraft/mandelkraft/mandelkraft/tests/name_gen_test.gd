
extends SceneTree

# Harnais headless pour NameGen (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/name_gen.gd").new()

func _verifier_nom_simple() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.suivant("test")
	return str(v.get("resultat", {}).get("nom", "")) == "test_1"

func _verifier_unicite() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.suivant("test")
	var b: Dictionary = r.suivant("test")
	return str(a.get("resultat", {}).get("nom", "")) != str(b.get("resultat", {}).get("nom", ""))

func _verifier_compteur_par_prefixe() -> bool:
	var r: Object = _fabriquer()
	r.suivant("test")
	r.suivant("test")
	var v: Dictionary = r.suivant("autre")
	return str(v.get("resultat", {}).get("nom", "")) == "autre_1"

func _verifier_journal() -> bool:
	var r: Object = _fabriquer()
	r.suivant("a")
	r.suivant("b")
	var v: Dictionary = r.journal()
	return int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_prefixe_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.suivant("")
	return not bool(v.get("ok", true))

func _verifier_prefixe_long() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.suivant("un_prefixe_beaucoup_trop_long_pour_etre_valide")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 200:
		r.suivant("m")
		i += 1
	var v: Dictionary = r.suivant("m")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["nom_simple", _verifier_nom_simple],
		["unicite", _verifier_unicite],
		["compteur_par_prefixe", _verifier_compteur_par_prefixe],
		["journal", _verifier_journal],
		["prefixe_vide", _verifier_prefixe_vide],
		["prefixe_long", _verifier_prefixe_long],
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
	print("namegen_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
