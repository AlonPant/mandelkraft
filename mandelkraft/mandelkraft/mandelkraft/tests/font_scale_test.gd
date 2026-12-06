
extends SceneTree

# Harnais headless pour FontScale (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/font_scale.gd").new()

func _verifier_niveau_defaut() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.pixels()
	return int(v.get("resultat", {}).get("pixels", 0)) == 16

func _verifier_arrondi_pas() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.regle(1.1)
	return int(v.get("resultat", {}).get("niveau", 0) * 100) == 100

func _verifier_plage_refusee() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.regle(9.0)
	return not bool(v.get("ok", true))

func _verifier_pixels() -> bool:
	var r: Object = _fabriquer()
	r.regle(1.5)
	var v: Dictionary = r.pixels()
	return int(v.get("resultat", {}).get("pixels", 0)) == 24

func _verifier_historique() -> bool:
	var r: Object = _fabriquer()
	r.regle(1.5)
	r.regle(2.0)
	var v: Dictionary = r.historique()
	return int(v.get("resultat", {}).get("entrees", 0)) == 2

func _verifier_serie_changements() -> bool:
	var r: Object = _fabriquer()
	for i in range(60):
		r.regle(1.0 + float(i % 5) * 0.25)
	var v: Dictionary = r.historique()
	return int(v.get("resultat", {}).get("entrees", 0)) == 50

func _verifier_retour_defaut() -> bool:
	var r: Object = _fabriquer()
	r.regle(2.0)
	r.regle(1.0)
	var v: Dictionary = r.pixels()
	return int(v.get("resultat", {}).get("pixels", 0)) == 16

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["niveau_defaut", _verifier_niveau_defaut],
		["arrondi_pas", _verifier_arrondi_pas],
		["plage_refusee", _verifier_plage_refusee],
		["pixels", _verifier_pixels],
		["historique", _verifier_historique],
		["serie_changements", _verifier_serie_changements],
		["retour_defaut", _verifier_retour_defaut],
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
	print("fontscale_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
