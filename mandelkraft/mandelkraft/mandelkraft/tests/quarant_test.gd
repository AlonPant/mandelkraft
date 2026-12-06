
extends SceneTree

# Harnais headless pour Quarant (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/quarant.gd").new()

func _verifier_isole_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.mets("tmp/suspect.gd", "signature inconnue")
	return bool(v.get("ok", false))

func _verifier_deja_isole() -> bool:
	var r: Object = _fabriquer()
	r.mets("tmp/suspect.gd", "raison")
	var v: Dictionary = r.mets("tmp/suspect.gd", "autre")
	return not bool(v.get("ok", true))

func _verifier_motif_obligatoire() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.mets("tmp/autre.gd", "x")
	return not bool(v.get("ok", true))

func _verifier_libere() -> bool:
	var r: Object = _fabriquer()
	r.mets("tmp/suspect.gd", "raison")
	var v: Dictionary = r.libere("tmp/suspect.gd")
	return bool(v.get("ok", false))

func _verifier_purge() -> bool:
	var r: Object = _fabriquer()
	r.mets("a.gd", "raison un")
	r.mets("b.gd", "raison deux")
	var v: Dictionary = r.purge()
	return int(v.get("resultat", {}).get("purges", 0)) == 2

func _verifier_liste() -> bool:
	var r: Object = _fabriquer()
	r.mets("c.gd", "raison trois")
	var v: Dictionary = r.liste()
	return int(v.get("resultat", {}).get("total", 9)) == 1

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var dernier: Dictionary = {}
	for i in range(101):
		dernier = r.mets("f" + str(i) + ".gd", "raison")
	return not bool(dernier.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["isole_ok", _verifier_isole_ok],
		["deja_isole", _verifier_deja_isole],
		["motif_obligatoire", _verifier_motif_obligatoire],
		["libere", _verifier_libere],
		["purge", _verifier_purge],
		["liste", _verifier_liste],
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
	print("quarant_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
