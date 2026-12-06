
extends SceneTree

# Harnais headless pour FastNav (9 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/fast_nav.gd").new()

func _verifier_enregistre_resout() -> bool:
	var r: Object = _fabriquer()
	r.enregistre("g", "fichiers/grep")
	var v: Dictionary = r.resout("g")
	return bool(v.get("resultat", {}).get("trouve", false)) and str(v.get("resultat", {}).get("cible", "")) == "fichiers/grep"

func _verifier_conflit() -> bool:
	var r: Object = _fabriquer()
	r.enregistre("g", "a")
	var v: Dictionary = r.enregistre("g", "b")
	return not bool(v.get("ok", true))

func _verifier_supprime() -> bool:
	var r: Object = _fabriquer()
	r.enregistre("g", "a")
	var v: Dictionary = r.supprime("g")
	return bool(v.get("ok", false))

func _verifier_inconnue() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.resout("z")
	return not bool(v.get("resultat", {}).get("trouve", true))

func _verifier_touche_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.enregistre("ctrl+g", "x")
	return not bool(v.get("ok", true))

func _verifier_cible_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.enregistre("x", "mauvaise cible!")
	return not bool(v.get("ok", true))

func _verifier_reassociation() -> bool:
	var r: Object = _fabriquer()
	r.enregistre("g", "a")
	var v: Dictionary = r.enregistre("g", "b", true)
	return bool(v.get("ok", false)) and str(r.resout("g").get("resultat", {}).get("cible", "")) == "b"

func _verifier_liste() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.liste()
	return bool(v.get("ok", false))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["enregistre_resout", _verifier_enregistre_resout],
		["conflit", _verifier_conflit],
		["supprime", _verifier_supprime],
		["inconnue", _verifier_inconnue],
		["touche_invalide", _verifier_touche_invalide],
		["cible_invalide", _verifier_cible_invalide],
		["reassociation", _verifier_reassociation],
		["liste", _verifier_liste],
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
	print("fastnav_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
