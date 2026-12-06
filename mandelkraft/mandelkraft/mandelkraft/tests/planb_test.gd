
extends SceneTree

# Harnais headless pour PlanB (8 tests). Sans class_name. Sans reseau.
class HorlogeFactice:
	extends RefCounted
	var _t: float
	func _init(t: float) -> void:
		_t = t
	func maintenant() -> float:
		return _t

func _fabriquer(maintenant: float) -> Object:
	return load("res://addons/mandelkrafter/ai/core/planb.gd").new(HorlogeFactice.new(maintenant))

func _verifier_add() -> bool:
	var p: Object = _fabriquer(1.0)
	var v: Dictionary = p.add("plan_a", "c", ["x"])
	return bool(v.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var p: Object = _fabriquer(1.0)
	var v: Dictionary = p.add("", "c", ["x"])
	return not bool(v.get("ok", true))

func _verifier_etapes_vides() -> bool:
	var p: Object = _fabriquer(1.0)
	var v: Dictionary = p.add("plan_a", "c", [])
	return not bool(v.get("ok", true))

func _verifier_inconnu() -> bool:
	var p: Object = _fabriquer(1.0)
	var v: Dictionary = p.activate("nulle_part")
	return not bool(v.get("ok", true))

func _verifier_activation() -> bool:
	var p: Object = _fabriquer(1.0)
	p.add("plan_a", "c", ["x"])
	var v: Dictionary = p.activate("plan_a")
	return bool(v.get("ok", false))

func _verifier_double_activation() -> bool:
	var p: Object = _fabriquer(1.0)
	p.add("plan_a", "c", ["x"])
	p.activate("plan_a")
	var v: Dictionary = p.activate("plan_a")
	return not bool(v.get("ok", true))

func _verifier_actifs() -> bool:
	var p: Object = _fabriquer(1.0)
	p.add("plan_a", "c", ["x"])
	p.activate("plan_a")
	var a: Dictionary = p.actifs()
	var res: Dictionary = a.get("resultat", {}) as Dictionary
	return int(res.get("total", 0)) == 1

func _verifier_self_test() -> bool:
	var p: Object = _fabriquer(1.0)
	var st: Dictionary = p.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["add", _verifier_add],
		["nom_invalide", _verifier_nom_invalide],
		["etapes_vides", _verifier_etapes_vides],
		["inconnu", _verifier_inconnu],
		["activation", _verifier_activation],
		["double_activation", _verifier_double_activation],
		["actifs", _verifier_actifs],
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
	print("planb_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
