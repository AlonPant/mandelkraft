
extends SceneTree

# Harnais headless pour Scope (8 tests). Sans class_name. Sans reseau.
class HorlogeFactice:
	extends RefCounted
	var _t: float
	func _init(t: float) -> void:
		_t = t
	func maintenant() -> float:
		return _t

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/scope.gd").new(HorlogeFactice.new(1.0))

func _verifier_set_ok() -> bool:
	var s: Object = _fabriquer()
	var v: Dictionary = s.definir(["res://projet/"], [])
	return bool(v.get("ok", false))

func _verifier_prefixe_invalide() -> bool:
	var s: Object = _fabriquer()
	var v: Dictionary = s.definir([""], [])
	return not bool(v.get("ok", true))

func _verifier_dans_autorise() -> bool:
	var s: Object = _fabriquer()
	s.definir(["res://projet/"], [])
	var c: Dictionary = s.check("res://projet/ai/x.gd")
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	return bool(res.get("autorise", false))

func _verifier_hors_refuse() -> bool:
	var s: Object = _fabriquer()
	s.definir(["res://projet/"], ["res://projet/tmp/"])
	var c: Dictionary = s.check("res://projet/tmp/junk.txt")
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	return not bool(res.get("autorise", true))

func _verifier_non_declare() -> bool:
	var s: Object = _fabriquer()
	s.definir(["res://projet/"], [])
	var c: Dictionary = s.check("res://autre/x.gd")
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	return not bool(res.get("autorise", true))

func _verifier_chemin_vide() -> bool:
	var s: Object = _fabriquer()
	var c: Dictionary = s.check("")
	return not bool(c.get("ok", true))

func _verifier_journal() -> bool:
	var s: Object = _fabriquer()
	s.definir(["a/"], [])
	s.definir(["b/"], [])
	var j: Dictionary = s.journal()
	var res: Dictionary = j.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 2

func _verifier_self_test() -> bool:
	var s: Object = _fabriquer()
	var st: Dictionary = s.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["set_ok", _verifier_set_ok],
		["prefixe_invalide", _verifier_prefixe_invalide],
		["dans_autorise", _verifier_dans_autorise],
		["hors_refuse", _verifier_hors_refuse],
		["non_declare", _verifier_non_declare],
		["chemin_vide", _verifier_chemin_vide],
		["journal", _verifier_journal],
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
	print("scope_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
