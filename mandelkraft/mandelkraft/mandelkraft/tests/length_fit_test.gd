

extends SceneTree

# Harnais headless pour LengthFit (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var f: Object = load("res://addons/mandelkrafter/ai/tools/length_fit.gd").new()
	f.set_budget("resume", 10, 40)
	return f

func _verifier_set_ok() -> bool:
	var f: Object = _fabriquer()
	var v: Dictionary = f.set_budget("titre", 5, 20)
	return bool(v.get("ok", false))

func _verifier_budget_invalide() -> bool:
	var f: Object = _fabriquer()
	var v: Dictionary = f.set_budget("titre", 50, 10)
	return not bool(v.get("ok", true))

func _verifier_contexte_inconnu() -> bool:
	var f: Object = _fabriquer()
	var v: Dictionary = f.fit("titre", "abc")
	return not bool(v.get("ok", true))

func _verifier_juste() -> bool:
	var f: Object = _fabriquer()
	var v: Dictionary = f.fit("resume", "abcdefghij")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("etat", "") as String) == "juste"

func _verifier_long_proposition() -> bool:
	var f: Object = _fabriquer()
	var long: String = "mot "
	for i in range(20):
		long = long + "mot "
	var v: Dictionary = f.fit("resume", long)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	if (res.get("etat", "") as String) != "long":
		return false
	return ((res.get("proposition", "x") as String).length()) <= 40

func _verifier_court() -> bool:
	var f: Object = _fabriquer()
	var v: Dictionary = f.fit("resume", "court")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("etat", "") as String) == "court"

func _verifier_budget_majore() -> bool:
	var f: Object = _fabriquer()
	var v: Dictionary = f.set_budget("resume", 5, 8)
	if not bool(v.get("ok", false)):
		return false
	var c: Dictionary = f.fit("resume", "abcdefghij")
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	return (res.get("etat", "") as String) == "long"

func _verifier_self_test() -> bool:
	var f: Object = _fabriquer()
	var st: Dictionary = f.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["set_ok", _verifier_set_ok],
		["budget_invalide", _verifier_budget_invalide],
		["contexte_inconnu", _verifier_contexte_inconnu],
		["juste", _verifier_juste],
		["long_proposition", _verifier_long_proposition],
		["court", _verifier_court],
		["budget_majore", _verifier_budget_majore],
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
	print("lengthfit_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
