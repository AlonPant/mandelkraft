
extends SceneTree

# Harnais headless pour AnswerCheck (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/tools/answer_check.gd").new()

func _contrat() -> Dictionary:
	return {"titre": {"type": "string", "requis": true, "min": 1, "max": 50}, "score": {"type": "int", "requis": true, "min": 0, "max": 100}}

func _verifier_set_ok() -> bool:
	var a: Object = _fabriquer()
	var v: Dictionary = a.set_contrat(_contrat())
	return bool(v.get("ok", false))

func _verifier_type_inconnu() -> bool:
	var a: Object = _fabriquer()
	var v: Dictionary = a.set_contrat({"x": {"type": "float"}})
	return not bool(v.get("ok", true))

func _verifier_sans_contrat() -> bool:
	var a: Object = _fabriquer()
	var v: Dictionary = a.run({})
	return not bool(v.get("ok", true))

func _verifier_verdict_ok() -> bool:
	var a: Object = _fabriquer()
	a.set_contrat(_contrat())
	var v: Dictionary = a.run({"titre": "t", "score": 10})
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("verdict", "") as String) == "ok"

func _verifier_champ_manquant() -> bool:
	var a: Object = _fabriquer()
	a.set_contrat(_contrat())
	var v: Dictionary = a.run({"titre": "t"})
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var motifs: Array = res.get("motifs", []) as Array
	return motifs.size() == 1

func _verifier_plage_hors() -> bool:
	var a: Object = _fabriquer()
	a.set_contrat(_contrat())
	var v: Dictionary = a.run({"titre": "t", "score": 999})
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("verdict", "ok") as String) == "ko"

func _verifier_type_faux() -> bool:
	var a: Object = _fabriquer()
	a.set_contrat(_contrat())
	var v: Dictionary = a.run({"titre": 5, "score": 10})
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("verdict", "ok") as String) == "ko"

func _verifier_self_test() -> bool:
	var a: Object = _fabriquer()
	var st: Dictionary = a.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["set_ok", _verifier_set_ok],
		["type_inconnu", _verifier_type_inconnu],
		["sans_contrat", _verifier_sans_contrat],
		["verdict_ok", _verifier_verdict_ok],
		["champ_manquant", _verifier_champ_manquant],
		["plage_hors", _verifier_plage_hors],
		["type_faux", _verifier_type_faux],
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
	print("answercheck_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
