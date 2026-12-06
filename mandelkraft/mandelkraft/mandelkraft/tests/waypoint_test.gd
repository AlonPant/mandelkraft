extends SceneTree

# Harnais headless pour Waypoint (8 tests). Sans class_name. Sans reseau.

class HorlogeFactice:
	extends RefCounted
	var _t: float
	func _init(t: float) -> void:
		_t = t
	func maintenant() -> float:
		return _t

func _fabriquer(origine: float, maintenant: float) -> Object:
	return load("res://addons/mandelkrafter/ai/core/waypoint.gd").new(HorlogeFactice.new(maintenant), origine)

func _verifier_add() -> bool:
	var w: Object = _fabriquer(0.0, 1.0)
	var v: Dictionary = w.add("j1", "c", 1.0, 10.0)
	return bool(v.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var w: Object = _fabriquer(0.0, 1.0)
	var v: Dictionary = w.add("", "c", 1.0, 10.0)
	return not bool(v.get("ok", true))

func _verifier_echeance_invalide() -> bool:
	var w: Object = _fabriquer(0.0, 1.0)
	var v: Dictionary = w.add("j1", "c", 1.0, 0.0)
	return not bool(v.get("ok", true))

func _verifier_franchissement() -> bool:
	var w: Object = _fabriquer(0.0, 1.0)
	w.add("j1", "c", 5.0, 10.0)
	var v: Dictionary = w.check("j1", 5.0)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(res.get("franchi", false))

func _verifier_sous_seuil() -> bool:
	var w: Object = _fabriquer(0.0, 1.0)
	w.add("j1", "c", 5.0, 10.0)
	var v: Dictionary = w.check("j1", 4.0)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return not bool(res.get("franchi", true))

func _verifier_double() -> bool:
	var w: Object = _fabriquer(0.0, 1.0)
	w.add("j1", "c", 1.0, 10.0)
	w.check("j1", 1.0)
	var v: Dictionary = w.check("j1", 2.0)
	return not bool(v.get("ok", true))

func _verifier_retard() -> bool:
	var w: Object = _fabriquer(0.0, 100.0)
	w.add("j1", "c", 1.0, 10.0)
	var a: Dictionary = w.alertes_retard()
	var res: Dictionary = a.get("resultat", {}) as Dictionary
	return int(res.get("total", 0)) == 1

func _verifier_self_test() -> bool:
	var w: Object = _fabriquer(0.0, 1.0)
	var st: Dictionary = w.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["add", _verifier_add],
		["nom_invalide", _verifier_nom_invalide],
		["echeance_invalide", _verifier_echeance_invalide],
		["franchissement", _verifier_franchissement],
		["sous_seuil", _verifier_sous_seuil],
		["double", _verifier_double],
		["retard", _verifier_retard],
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
	print("waypoint_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
