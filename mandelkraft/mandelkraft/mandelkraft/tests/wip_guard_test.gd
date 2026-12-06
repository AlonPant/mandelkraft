
extends SceneTree

# Harnais headless pour WipGuard (8 tests). Sans class_name. Sans reseau.
class HorlogeFactice:
	extends RefCounted
	var _t: float
	func _init(t: float) -> void:
		_t = t
	func maintenant() -> float:
		return _t

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/wip_guard.gd").new(HorlogeFactice.new(1.0))

func _verifier_set_ok() -> bool:
	var w: Object = _fabriquer()
	var v: Dictionary = w.set_limite("agents", 3)
	return bool(v.get("ok", false))

func _verifier_limite_invalide() -> bool:
	var w: Object = _fabriquer()
	var v: Dictionary = w.set_limite("agents", 0)
	return not bool(v.get("ok", true))

func _verifier_demarrer_ok() -> bool:
	var w: Object = _fabriquer()
	w.set_limite("agents", 2)
	var v: Dictionary = w.demarrer("agents", "jules", "t1")
	return bool(v.get("ok", false))

func _verifier_plafond_refuse() -> bool:
	var w: Object = _fabriquer()
	w.set_limite("agents", 1)
	w.demarrer("agents", "jules", "t1")
	var v: Dictionary = w.demarrer("agents", "jules", "t2")
	return not bool(v.get("ok", true))

func _verifier_terminer_libere() -> bool:
	var w: Object = _fabriquer()
	w.set_limite("agents", 1)
	w.demarrer("agents", "jules", "t1")
	w.terminer("t1")
	var v: Dictionary = w.demarrer("agents", "jules", "t2")
	return bool(v.get("ok", false))

func _verifier_status_rapport() -> bool:
	var w: Object = _fabriquer()
	w.set_limite("agents", 2)
	w.demarrer("agents", "jules", "t1")
	var s: Dictionary = w.status()
	var res: Dictionary = s.get("resultat", {}) as Dictionary
	return int(res.get("taches", 0)) == 1

func _verifier_tache_deja_active() -> bool:
	var w: Object = _fabriquer()
	w.set_limite("agents", 2)
	w.demarrer("agents", "jules", "t1")
	var v: Dictionary = w.demarrer("agents", "jules", "t1")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var w: Object = _fabriquer()
	var st: Dictionary = w.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["set_ok", _verifier_set_ok],
		["limite_invalide", _verifier_limite_invalide],
		["demarrer_ok", _verifier_demarrer_ok],
		["tache_deja_active", _verifier_tache_deja_active],
		["plafond_refuse", _verifier_plafond_refuse],
		["terminer_libere", _verifier_terminer_libere],
		["status_rapport", _verifier_status_rapport],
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
	print("wipguard_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
