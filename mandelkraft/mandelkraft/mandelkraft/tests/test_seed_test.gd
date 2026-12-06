
extends SceneTree

# Harnais headless pour TestSeed (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/test_seed.gd").new(7)

func _verifier_graine_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.graine("lecture_fichier")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("graine", 0)) > 0

func _verifier_reproductible() -> bool:
	var r: Object = _fabriquer()
	var g1: Dictionary = r.graine("lecture_fichier")
	var g2: Dictionary = r.graine("lecture_fichier")
	return int(g1.get("resultat", {}).get("graine", 0)) == int(g2.get("resultat", {}).get("graine", 0))

func _verifier_noms_differents() -> bool:
	var r: Object = _fabriquer()
	var g1: Dictionary = r.graine("lecture_fichier")
	var g2: Dictionary = r.graine("ecriture_fichier")
	return int(g1.get("resultat", {}).get("graine", 0)) != int(g2.get("resultat", {}).get("graine", 0))

func _verifier_journal() -> bool:
	var r: Object = _fabriquer()
	r.graine("a")
	r.graine("b")
	var v: Dictionary = r.journal()
	return int(v.get("resultat", {}).get("entrees", 0)) == 2

func _verifier_graine_maitresse() -> bool:
	var a: Object = _fabriquer()
	var c: Object = load("res://addons/mandelkrafter/ai/core/test_seed.gd").new(99)
	var g1: Dictionary = a.graine("lecture_fichier")
	var g2: Dictionary = c.graine("lecture_fichier")
	return int(g1.get("resultat", {}).get("graine", 0)) != int(g2.get("resultat", {}).get("graine", 0))

func _verifier_nom_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.graine("")
	return not bool(v.get("ok", true))

func _verifier_graine_non_nulle() -> bool:
	var r: Object = _fabriquer()
	r.graine("a")
	var lignes: Array = r.journal().get("resultat", {}).get("lignes", []) as Array
	for e in lignes:
		if int((e as Dictionary).get("graine", 0)) <= 0:
			return false
	return true

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["graine_ok", _verifier_graine_ok],
		["reproductible", _verifier_reproductible],
		["noms_differents", _verifier_noms_differents],
		["journal", _verifier_journal],
		["graine_maitresse", _verifier_graine_maitresse],
		["nom_invalide", _verifier_nom_invalide],
		["graine_non_nulle", _verifier_graine_non_nulle],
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
	print("testseed_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
