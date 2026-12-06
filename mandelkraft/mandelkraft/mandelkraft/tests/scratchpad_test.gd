
extends SceneTree

# Harnais headless pour Scratchpad (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/scratchpad.gd").new()

func _verifier_ecrit() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ecrit("brouillon", "idee")
	return bool(v.get("ok", false))

func _verifier_lit() -> bool:
	var r: Object = _fabriquer()
	r.ecrit("brouillon", "idee")
	var v: Dictionary = r.lit("brouillon")
	return str(v.get("resultat", {}).get("contenu", "")) == "idee"

func _verifier_ecrase() -> bool:
	var r: Object = _fabriquer()
	r.ecrit("brouillon", "premiere")
	r.ecrit("brouillon", "seconde")
	var v: Dictionary = r.lit("brouillon")
	return str(v.get("resultat", {}).get("contenu", "")) == "seconde"

func _verifier_supprime() -> bool:
	var r: Object = _fabriquer()
	r.ecrit("brouillon", "idee")
	var v: Dictionary = r.supprime("brouillon")
	return bool(v.get("ok", false)) and not bool(r.lit("brouillon").get("ok", true))

func _verifier_liste() -> bool:
	var r: Object = _fabriquer()
	r.ecrit("a", "1")
	r.ecrit("b", "2")
	var v: Dictionary = r.liste()
	return int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("fantome")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 20:
		r.ecrit("n" + str(i), "x")
		i += 1
	var v: Dictionary = r.ecrit("de_trop", "x")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ecrit", _verifier_ecrit],
		["lit", _verifier_lit],
		["ecrase", _verifier_ecrase],
		["supprime", _verifier_supprime],
		["liste", _verifier_liste],
		["inconnu", _verifier_inconnu],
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
	print("scratchpad_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
