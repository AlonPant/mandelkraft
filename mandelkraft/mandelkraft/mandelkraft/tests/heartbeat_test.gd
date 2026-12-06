
extends SceneTree

# Harnais headless pour Heartbeat (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/heartbeat.gd").new()

func _verifier_premier_bat() -> bool:
	var r: Object = _fabriquer()
	r.bat()
	var v: Dictionary = r.historique()
	return int(v.get("resultat", {}).get("battements", 0)) == 1

func _verifier_vivant() -> bool:
	var r: Object = _fabriquer()
	r.bat()
	var v: Dictionary = r.vivant()
	return bool(v.get("resultat", {}).get("vivant", false))

func _verifier_mort() -> bool:
	var r: Object = _fabriquer()
	r.bat()
	var h: Object = r._horloge
	h.avance(100)
	var v: Dictionary = r.vivant()
	return not bool(v.get("resultat", {}).get("vivant", true))

func _verifier_seuil() -> bool:
	var r: Object = _fabriquer()
	r.bat()
	var h: Object = r._horloge
	h.avance(30)
	var v: Dictionary = r.vivant()
	return bool(v.get("resultat", {}).get("vivant", false)) and int(v.get("resultat", {}).get("ecart", 0)) == 30

func _verifier_historique() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 60:
		r.bat()
		i += 1
	var v: Dictionary = r.historique()
	return int(v.get("resultat", {}).get("battements", 0)) == 50

func _verifier_horloge_injectee() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.vivant()
	return bool(v.get("ok", false))

func _verifier_ecart() -> bool:
	var r: Object = _fabriquer()
	r.bat()
	var h: Object = r._horloge
	h.avance(10)
	var v: Dictionary = r.vivant()
	return int(v.get("resultat", {}).get("ecart", 0)) == 10

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["premier_bat", _verifier_premier_bat],
		["vivant", _verifier_vivant],
		["mort", _verifier_mort],
		["seuil", _verifier_seuil],
		["historique", _verifier_historique],
		["horloge_injectee", _verifier_horloge_injectee],
		["ecart", _verifier_ecart],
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
	print("heartbeat_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
