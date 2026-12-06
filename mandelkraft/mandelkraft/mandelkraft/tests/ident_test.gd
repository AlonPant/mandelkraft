
extends SceneTree

# Harnais headless pour Ident (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/ident.gd").new()

func _verifier_cle_stable() -> bool:
	var r: Object = _fabriquer()
	var c1: Dictionary = r.cle("fichier_alpha")
	var c2: Dictionary = r.cle("fichier_alpha")
	return int(c1.get("resultat", {}).get("cle", 0)) == int(c2.get("resultat", {}).get("cle", 0))

func _verifier_cles_differentes() -> bool:
	var r: Object = _fabriquer()
	var c1: Dictionary = r.cle("fichier_alpha")
	var c2: Dictionary = r.cle("fichier_beta")
	return int(c1.get("resultat", {}).get("cle", 0)) != int(c2.get("resultat", {}).get("cle", 0))

func _verifier_chaine_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.cle("")
	return not bool(v.get("ok", true))

func _verifier_verifie_ok() -> bool:
	var r: Object = _fabriquer()
	var c: Dictionary = r.cle("fichier_alpha")
	var v: Dictionary = r.verifie("fichier_alpha", int(c.get("resultat", {}).get("cle", 0)))
	return bool(v.get("resultat", {}).get("correspond", false))

func _verifier_verifie_ko() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie("fichier_alpha", 12345)
	return not bool(v.get("resultat", {}).get("correspond", true))

func _verifier_casse() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.cle("alpha")
	var b: Dictionary = r.cle("Alpha")
	return int(a.get("resultat", {}).get("cle", 0)) != int(b.get("resultat", {}).get("cle", 0))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 100:
		r.cle("c" + str(i))
		i += 1
	var v: Dictionary = r.cle("de_trop")
	return bool(v.get("ok", false))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["cle_stable", _verifier_cle_stable],
		["cles_differentes", _verifier_cles_differentes],
		["chaine_vide", _verifier_chaine_vide],
		["verifie_ok", _verifier_verifie_ok],
		["verifie_ko", _verifier_verifie_ko],
		["casse", _verifier_casse],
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
	print("ident_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
