
extends SceneTree

# Harnais headless pour MockClock (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/mock_clock.gd").new()

func _verifier_temps_zero() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.maintenant()
	return int(v.get("resultat", {}).get("maintenant", 9)) == 0

func _verifier_avance() -> bool:
	var r: Object = _fabriquer()
	r.avance(30)
	var v: Dictionary = r.maintenant()
	return int(v.get("resultat", {}).get("maintenant", 0)) == 30

func _verifier_minuteur_expire() -> bool:
	var r: Object = _fabriquer()
	r.programme("sync", 10)
	r.avance(10)
	var v: Dictionary = r.expirees()
	return (v.get("resultat", {}).get("expirees", []) as Array).has("sync")

func _verifier_minuteurs_pas_encore() -> bool:
	var r: Object = _fabriquer()
	r.programme("sync", 10)
	r.avance(5)
	var v: Dictionary = r.expirees()
	return int(v.get("resultat", {}).get("total", 9)) == 0

func _verifier_annule() -> bool:
	var r: Object = _fabriquer()
	r.programme("sync", 10)
	var v: Dictionary = r.annule("sync")
	return bool(v.get("ok", false))

func _verifier_minuteurs_dupliques() -> bool:
	var r: Object = _fabriquer()
	r.programme("sync", 10)
	var v: Dictionary = r.programme("sync", 10)
	return not bool(v.get("ok", true))

func _verifier_expirees() -> bool:
	var r: Object = _fabriquer()
	r.programme("a", 5)
	r.programme("b", 50)
	r.avance(10)
	var v: Dictionary = r.expirees()
	return int(v.get("resultat", {}).get("total", 0)) == 1 and str((v.get("resultat", {}).get("expirees", [])[0] as String)) == "a"

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["temps_zero", _verifier_temps_zero],
		["avance", _verifier_avance],
		["minuteur_expire", _verifier_minuteur_expire],
		["minuteur_pas_encore", _verifier_minuteurs_pas_encore],
		["annule", _verifier_annule],
		["minuteurs_dupliques", _verifier_minuteurs_dupliques],
		["expirees", _verifier_expirees],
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
	print("mockclock_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
