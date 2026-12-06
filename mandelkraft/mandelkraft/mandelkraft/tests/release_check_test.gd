
extends SceneTree

# Harnais headless pour ReleaseCheck (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/release_check.gd").new()

func _verifier_point_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.point("tests", true, true)
	return bool(v.get("ok", false)) and str(v.get("resultat", {}).get("statut", "")) == "ok"

func _verifier_point_ko() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.point("tests", true, false)
	return str(v.get("resultat", {}).get("statut", "")) == "ko"

func _verifier_verdict_pret() -> bool:
	var r: Object = _fabriquer()
	r.point("tests", true, true)
	r.point("docs", false, true)
	var v: Dictionary = r.verdict()
	return str(v.get("resultat", {}).get("verdict", "")) == "pret"

func _verifier_verdict_bloque() -> bool:
	var r: Object = _fabriquer()
	r.point("tests", true, false)
	var v: Dictionary = r.verdict()
	return str(v.get("resultat", {}).get("verdict", "")) == "bloque"

func _verifier_verdict_attente() -> bool:
	var r: Object = _fabriquer()
	r.point("tests", true, true)
	r.point("docs", false, false)
	var v: Dictionary = r.verdict()
	return str(v.get("resultat", {}).get("verdict", "")) == "en_attente"

func _verifier_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.point("", true, true)
	return not bool(v.get("ok", true))

func _verifier_double() -> bool:
	var r: Object = _fabriquer()
	r.point("tests", true, true)
	var v: Dictionary = r.point("tests", true, true)
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 50:
		r.point("p" + str(i), false, true)
		i += 1
	var v: Dictionary = r.point("de_trop", false, true)
	return not bool(v.get("ok", true))

func _initialize() -> void:
	var tests: Array = [
		["point_ok", _verifier_point_ok],
		["point_ko", _verifier_point_ko],
		["verdict_pret", _verifier_verdict_pret],
		["verdict_bloque", _verifier_verdict_bloque],
		["verdict_attente", _verifier_verdict_attente],
		["invalide", _verifier_invalide],
		["double", _verifier_double],
		["plafond", _verifier_plafond],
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
	print("releasecheck_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
