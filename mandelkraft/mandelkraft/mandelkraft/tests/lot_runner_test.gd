
extends SceneTree

# Harnais headless pour LotRunner (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/lot_runner.gd").new()

func _verifier_lot_simple() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.execute(["a", "b", "c"], LotActionOk.new(), false)
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("succes", 0)) == 3

func _verifier_lots_avec_echec() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.execute(["a", "b", "c"], LotActionEchecB.new(), false)
	return int(v.get("resultat", {}).get("succes", 9)) == 2 and int(v.get("resultat", {}).get("echecs", 9)) == 1

func _verifier_strict_arret() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.execute(["a", "b", "c"], LotActionEchecB.new(), true)
	return bool(v.get("resultat", {}).get("arret", false)) and int(v.get("resultat", {}).get("succes", 9)) == 1

func _verifier_rapport() -> bool:
	var r: Object = _fabriquer()
	r.execute(["a", "b"], LotActionEchecB.new(), false)
	var v: Dictionary = r.rapport()
	return int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_lot_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.execute([], LotActionOk.new(), false)
	return not bool(v.get("ok", true))

func _verifier_action_injectee() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.execute(["a"], null, false)
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: Array = []
	var i: int = 0
	while i <= 50:
		gros.append("t" + str(i))
		i += 1
	var v: Dictionary = r.execute(gros, LotActionOk.new(), false)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

class LotActionOk:
	extends RefCounted

	var tests: Array = [
	var echecs: int = 0
	func executer(nom: String) -> bool:
		return true

class LotActionEchecB:
	extends RefCounted

	func executer(nom: String) -> bool:
		return nom != "b"

func _initialize() -> void:
		["lot_simple", _verifier_lot_simple],
		["lots_avec_echec", _verifier_lots_avec_echec],
		["strict_arret", _verifier_strict_arret],
		["rapport", _verifier_rapport],
		["lot_vide", _verifier_lot_vide],
		["plafond", _verifier_plafond],
		["action_injectee", _verifier_action_injectee],
		["self_test", _verifier_self_test],
	]
	for t in tests:
		var nom: String = (t as Array)[0] as String
		var fn: Callable = (t as Array)[1] as Callable
		var ok: bool = bool(fn.call())
		if ok:
			print("OK   " + nom)
		else:
			print("KO   " + nom)
			echecs += 1
	print("lotrunner_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
