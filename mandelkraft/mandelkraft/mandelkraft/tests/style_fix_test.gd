
extends SceneTree

# Harnais headless pour StyleFix (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var s: Object = load("res://addons/mandelkrafter/ai/tools/style_fix.gd").new()
	s.rules(60, {"rapide": "expedie", "simple": "direct"})
	return s

func _verifier_rules_ok() -> bool:
	var s: Object = _fabriquer()
	var v: Dictionary = s.rules(80, {"lent": "differe"})
	return bool(v.get("ok", false))

func _verifier_longueur_invalide() -> bool:
	var s: Object = load("res://addons/mandelkrafter/ai/tools/style_fix.gd").new()
	var v: Dictionary = s.rules(5, {})
	return not bool(v.get("ok", true))

func _verifier_phrase_trop_longue() -> bool:
	var s: Object = _fabriquer()
	var longue: String = "mot "
	for i in range(20):
		longue = longue + "mot "
	var v: Dictionary = s.check(longue + ".")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("phrases_trop_longues", 0)) >= 1

func _verifier_mot_banni() -> bool:
	var s: Object = _fabriquer()
	var v: Dictionary = s.check("Un traitement rapide du lot.")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("bannis_trouves", []) as Array).size() == 1

func _verifier_suggestion() -> bool:
	var s: Object = _fabriquer()
	var v: Dictionary = s.check("Un traitement rapide du lot.")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var trouves: Array = res.get("bannis_trouves", []) as Array
	if trouves.size() != 1:
		return false
	return ((trouves[0] as Dictionary).get("suggestion", "") as String) == "expedie"

func _verifier_texte_vide() -> bool:
	var s: Object = _fabriquer()
	var v: Dictionary = s.check("")
	return not bool(v.get("ok", true))

func _verifier_bannis_remplaces() -> bool:
	var s: Object = _fabriquer()
	var v: Dictionary = s.rules(60, {"simple": "direct"})
	if not bool(v.get("ok", false)):
		return false
	var c: Dictionary = s.check("Un traitement rapide du lot.")
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	return (res.get("bannis_trouves", []) as Array).size() == 0

func _verifier_self_test() -> bool:
	var s: Object = _fabriquer()
	var st: Dictionary = s.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["rules_ok", _verifier_rules_ok],
		["longueur_invalide", _verifier_longueur_invalide],
		["phrase_trop_longue", _verifier_phrase_trop_longue],
		["mot_banni", _verifier_mot_banni],
		["suggestion", _verifier_suggestion],
		["texte_vide", _verifier_texte_vide],
		["bannis_remplaces", _verifier_bannis_remplaces],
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
	print("stylefix_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
