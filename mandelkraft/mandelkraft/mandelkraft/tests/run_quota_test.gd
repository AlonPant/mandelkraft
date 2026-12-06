
extends SceneTree

# Harnais headless pour RunQuota (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var r: Object = load("res://addons/mandelkrafter/ai/core/run_quota.gd").new()
	r.configure(100)
	return r

func _verifier_consomme() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.consomme(30)
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("consomme", 0)) == 30

func _verifier_depasse() -> bool:
	var r: Object = _fabriquer()
	r.consomme(80)
	var v: Dictionary = r.consomme(30)
	return not bool(v.get("ok", true))

func _verifier_restant() -> bool:
	var r: Object = _fabriquer()
	r.consomme(30)
	var v: Dictionary = r.restant()
	return int(v.get("resultat", {}).get("restant", 0)) == 70

func _verifier_remise_zero() -> bool:
	var r: Object = _fabriquer()
	r.consomme(50)
	r.remise_zero()
	var v: Dictionary = r.restant()
	return int(v.get("resultat", {}).get("restant", 9)) == 100

func _verifier_quota_invalide() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/run_quota.gd").new()
	var a: Dictionary = r.configure(0)
	var b: Dictionary = r.configure(200000)
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_negative() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.consomme(-1)
	return not bool(v.get("ok", true))

func _verifier_consommations_cumulees() -> bool:
	var r: Object = _fabriquer()
	r.consomme(10)
	r.consomme(20)
	r.consomme(30)
	var v: Dictionary = r.restant()
	return int(v.get("resultat", {}).get("consomme", 0)) == 60

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["consomme", _verifier_consomme],
		["depasse", _verifier_depasse],
		["restant", _verifier_restant],
		["remise_zero", _verifier_remise_zero],
		["quota_invalide", _verifier_quota_invalide],
		["negative", _verifier_negative],
		["consommations_cumulees", _verifier_consommations_cumulees],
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
	print("runquota_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
