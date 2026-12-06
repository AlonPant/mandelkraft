
extends SceneTree

# Harnais headless pour RetryDivers (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/retry_divers.gd").new(7)

func _verifier_next_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.next("traduction")
	return bool(v.get("ok", false))

func _verifier_cible_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.next("cible invalide")
	return not bool(v.get("ok", true))

func _verifier_determinisme() -> bool:
	var a: Object = _fabriquer()
	var b: Object = _fabriquer()
	a.next("x")
	var v1: Dictionary = a.next("x")
	var v2: Dictionary = b.next("x")
	var v3: Dictionary = b.next("x")
	return int(v1.get("resultat", {}).get("graine", 0)) == int(v3.get("resultat", {}).get("graine", 0))

func _verifier_formulation_variee() -> bool:
	var r: Object = _fabriquer()
	var v1: Dictionary = r.next("x")
	var v2: Dictionary = r.next("x")
	return (v1.get("resultat", {}).get("formulation", "") as String) != (v2.get("resultat", {}).get("formulation", "") as String)

func _verifier_temperature_plafonnee() -> bool:
	var r: Object = _fabriquer()
	var max_t: float = 0.0
	for i in range(8):
		var v: Dictionary = r.next("x")
		max_t = float(v.get("resultat", {}).get("temperature", 0.0))
	return max_t <= 2.0

func _verifier_trop_essais() -> bool:
	var r: Object = _fabriquer()
	var dernier: Dictionary = {}
	for i in range(9):
		dernier = r.next("x")
	return not bool(dernier.get("ok", true))

func _verifier_journal() -> bool:
	var r: Object = _fabriquer()
	r.next("x")
	var v: Dictionary = r.log()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 1

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["next_ok", _verifier_next_ok],
		["cible_invalide", _verifier_cible_invalide],
		["determinisme", _verifier_determinisme],
		["formulation_variee", _verifier_formulation_variee],
		["temperature_plafonnee", _verifier_temperature_plafonnee],
		["trop_essais", _verifier_trop_essais],
		["journal", _verifier_journal],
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
	print("retrydivers_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
