
extends SceneTree

# Harnais headless pour FixtureGen (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/fixture_gen.gd").new(7)

func _verifier_produit_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.produit("clients", 5)
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("total", 0)) == 5

func _verifier_determinisme() -> bool:
	var a: Object = _fabriquer()
	var b: Object = _fabriquer()
	var l1: Array = a.produit("clients", 5).get("resultat", {}).get("lignes", []) as Array
	var l2: Array = b.produit("clients", 5).get("resultat", {}).get("lignes", []) as Array
	var pareil: bool = true
	var i: int = 0
	while i < 5:
		if JSON.stringify(l1[i]) != JSON.stringify(l2[i]):
			pareil = false
		i += 1
	return pareil

func _verifier_taille_parametrable() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.produit("clients", 3)
	return int(v.get("resultat", {}).get("total", 0)) == 3

func _verifier_champ_varie() -> bool:
	var r: Object = _fabriquer()
	var lignes: Array = r.produit("clients", 10).get("resultat", {}).get("lignes", []) as Array
	var actifs: int = 0
	for l in lignes:
		if bool((l as Dictionary).get("actif", false)):
			actifs += 1
	return actifs > 0 and actifs < 10

func _verifier_catalogue() -> bool:
	var r: Object = _fabriquer()
	r.produit("clients", 2)
	var v: Dictionary = r.catalogue()
	return int(v.get("resultat", {}).get("fixtures", {}).get("clients", 0)) == 2

func _verifier_taille_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.produit("gros", 101)
	return not bool(v.get("ok", true))

func _verifier_nouvel_appel() -> bool:
	var r: Object = _fabriquer()
	r.produit("clients", 2)
	var v: Dictionary = r.produit("clients", 4)
	return int(v.get("resultat", {}).get("total", 0)) == 4

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["produit_ok", _verifier_produit_ok],
		["determinisme", _verifier_determinisme],
		["taille_parametrable", _verifier_taille_parametrable],
		["champ_varie", _verifier_champ_varie],
		["catalogue", _verifier_catalogue],
		["taille_invalide", _verifier_taille_invalide],
		["nouvel_appel", _verifier_nouvel_appel],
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
	print("fixturegen_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
