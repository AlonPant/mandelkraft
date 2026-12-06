
extends SceneTree

# Harnais headless pour RotaKey (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/rotakey.gd").new(7)

func _verifier_premiere_cle() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.active()
	return bool(v.get("ok", false)) and (v.get("resultat", {}).get("cle", "").length() == 16)

func _verifier_rotation() -> bool:
	var r: Object = _fabriquer()
	var c1: String = r.active().get("resultat", {}).get("cle", "") as String
	var v: Dictionary = r.rotation()
	var c2: String = v.get("resultat", {}).get("cle", "") as String
	return c2 != c1

func _verifier_garde_generations() -> bool:
	var r: Object = _fabriquer()
	var c1: String = r.active().get("resultat", {}).get("cle", "") as String
	r.rotation()
	r.rotation()
	r.rotation()
	var v: Dictionary = r.verifie(c1)
	return (v.get("resultat", {}).get("statut", "") as String) == "inconnue"

func _verifier_cle_active() -> bool:
	var r: Object = _fabriquer()
	var c1: String = r.active().get("resultat", {}).get("cle", "") as String
	r.rotation()
	var v: Dictionary = r.verifie(c1)
	return (v.get("resultat", {}).get("statut", "") as String) == "expiree"

func _verifier_cle_inconnue() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie("ffffffffffffffff")
	return (v.get("resultat", {}).get("statut", "") as String) == "inconnue"

func _verifier_etiquettes() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rotation()
	return (v.get("resultat", {}).get("etiquette", "") as String) == "rotation_2"

func _verifier_graine_deterministe() -> bool:
	var a: Object = _fabriquer()
	var b: Object = _fabriquer()
	var ca: String = a.active().get("resultat", {}).get("cle", "") as String
	var cb: String = b.active().get("resultat", {}).get("cle", "") as String
	return ca == cb

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["premiere_cle", _verifier_premiere_cle],
		["rotation", _verifier_rotation],
		["garde_generations", _verifier_garde_generations],
		["cle_active", _verifier_cle_active],
		["cle_inconnue", _verifier_cle_inconnue],
		["etiquettes", _verifier_etiquettes],
		["graine_deterministe", _verifier_graine_deterministe],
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
	print("rotakey_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
