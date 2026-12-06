
extends SceneTree

# Harnais headless pour EffortLog (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/effort_log.gd").new()

func _verifier_ajoute() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("scan", 30)
	var v: Dictionary = r.total("scan")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("minutes", 0)) == 30

func _verifier_total_par_tache() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("scan", 30)
	r.ajoute("scan", 20)
	var v: Dictionary = r.total("scan")
	return int(v.get("resultat", {}).get("minutes", 0)) == 50

func _verifier_total_global() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("scan", 30)
	r.ajoute("parse", 60)
	var v: Dictionary = r.total_global()
	return int(v.get("resultat", {}).get("minutes", 0)) == 90

func _verifier_invalide() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.ajoute("", 10)
	var b: Dictionary = r.ajoute("x", 0)
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_top() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("scan", 30)
	r.ajoute("parse", 60)
	var t: Array = r.top().get("resultat", {}).get("classement", []) as Array
	return str((t[0] as Dictionary).get("tache", "")) == "parse"

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 100:
		r.ajoute("t" + str(i), 1)
		i += 1
	var v: Dictionary = r.ajoute("de_trop", 1)
	return not bool(v.get("ok", true))

func _verifier_entrees_multiples() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("scan", 10)
	r.ajoute("scan", 10)
	r.ajoute("scan", 10)
	var v: Dictionary = r.total("scan")
	return int(v.get("resultat", {}).get("minutes", 0)) == 30

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajoute", _verifier_ajoute],
		["total_par_tache", _verifier_total_par_tache],
		["total_global", _verifier_total_global],
		["invalide", _verifier_invalide],
		["plafond", _verifier_plafond],
		["top", _verifier_top],
		["entrees_multiples", _verifier_entrees_multiples],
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
	print("effortlog_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
