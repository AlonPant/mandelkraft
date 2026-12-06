
extends SceneTree

# Harnais headless pour Blocker (8 tests). Sans class_name. Sans reseau.
class HorlogeFactice:
	extends RefCounted
	var _t: float
	func _init(t: float) -> void:
		_t = t
	func maintenant() -> float:
		return _t
	func avancer(delta: float) -> void:
		_t += delta

func _fabriquer(maintenant: float) -> Object:
	return load("res://addons/mandelkrafter/ai/core/blocker.gd").new(HorlogeFactice.new(maintenant))

func _verifier_declare() -> bool:
	var b: Object = _fabriquer(1.0)
	var v: Dictionary = b.declare("bloq_a", "cause", "jules", "mineur", 60.0)
	return bool(v.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var b: Object = _fabriquer(1.0)
	var v: Dictionary = b.declare("", "cause", "jules", "mineur", 60.0)
	return not bool(v.get("ok", true))

func _verifier_severite_invalide() -> bool:
	var b: Object = _fabriquer(1.0)
	var v: Dictionary = b.declare("bloq_a", "cause", "jules", "grave", 60.0)
	return not bool(v.get("ok", true))

func _verifier_doublon() -> bool:
	var b: Object = _fabriquer(1.0)
	b.declare("bloq_a", "cause", "jules", "mineur", 60.0)
	var v: Dictionary = b.declare("bloq_a", "cause", "jules", "mineur", 60.0)
	return not bool(v.get("ok", true))

func _verifier_liste_escalade() -> bool:
	var horloge: HorlogeFactice = HorlogeFactice.new(1.0)
	var b: Object = load("res://addons/mandelkrafter/ai/core/blocker.gd").new(horloge)
	b.declare("bloq_a", "cause", "jules", "critique", 10.0)
	horloge.avancer(100.0)
	var l: Dictionary = b.list()
	var res: Dictionary = l.get("resultat", {}) as Dictionary
	var escalades: Array = res.get("escalades", []) as Array
	return int(res.get("total", 0)) == 1 and escalades.size() == 1

func _verifier_resoudre() -> bool:
	var b: Object = _fabriquer(1.0)
	b.declare("bloq_a", "cause", "jules", "mineur", 60.0)
	var v: Dictionary = b.resoudre("bloq_a")
	return bool(v.get("ok", false))

func _verifier_historique() -> bool:
	var b: Object = _fabriquer(1.0)
	b.declare("bloq_a", "cause", "jules", "mineur", 60.0)
	b.resoudre("bloq_a")
	var h: Dictionary = b.historique()
	var res: Dictionary = h.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 1

func _verifier_self_test() -> bool:
	var b: Object = _fabriquer(1.0)
	var st: Dictionary = b.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["declare", _verifier_declare],
		["nom_invalide", _verifier_nom_invalide],
		["severite_invalide", _verifier_severite_invalide],
		["doublon", _verifier_doublon],
		["liste_escalade", _verifier_liste_escalade],
		["resoudre", _verifier_resoudre],
		["historique", _verifier_historique],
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
	print("blocker_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
