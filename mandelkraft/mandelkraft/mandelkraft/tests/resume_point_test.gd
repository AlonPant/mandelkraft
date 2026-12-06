
extends SceneTree

# Harnais headless pour ResumePoint (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/resume_point.gd").new()

func _verifier_marque() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.marque("scan", 10)
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("position", 0)) == 10

func _verifier_dernier() -> bool:
	var r: Object = _fabriquer()
	r.marque("scan", 10)
	r.marque("parse", 40)
	var v: Dictionary = r.dernier()
	return str(v.get("resultat", {}).get("etape", "")) == "parse"

func _verifier_liste() -> bool:
	var r: Object = _fabriquer()
	r.marque("scan", 10)
	r.marque("parse", 40)
	var v: Dictionary = r.liste()
	return int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_supprime_apres() -> bool:
	var r: Object = _fabriquer()
	r.marque("scan", 10)
	r.marque("parse", 40)
	r.marque("write", 90)
	var v: Dictionary = r.supprime_apres(40)
	return int(v.get("resultat", {}).get("supprimes", 0)) == 1

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 50:
		r.marque("e" + str(i), i)
		i += 1
	var v: Dictionary = r.marque("de_trop", 99)
	return not bool(v.get("ok", true))

func _verifier_position_negative() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.marque("x", -1)
	return not bool(v.get("ok", true))

func _verifier_etape_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.marque("", 5)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["marque", _verifier_marque],
		["dernier", _verifier_dernier],
		["liste", _verifier_liste],
		["supprime_apres", _verifier_supprime_apres],
		["plafond", _verifier_plafond],
		["position_negative", _verifier_position_negative],
		["etape_invalide", _verifier_etape_invalide],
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
	print("resumepoint_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
