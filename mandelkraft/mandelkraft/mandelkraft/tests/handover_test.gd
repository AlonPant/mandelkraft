
extends SceneTree

# Harnais headless pour Handover (8 tests). Sans class_name. Sans reseau.
class HorlogeFactice:
	extends RefCounted
	var _t: float
	func _init(t: float) -> void:
		_t = t
	func maintenant() -> float:
		return _t

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/tools/handover.gd").new(HorlogeFactice.new(1.0))

func _verifier_read_vide() -> bool:
	var h: Object = _fabriquer()
	var v: Dictionary = h.read()
	return not bool(v.get("ok", true))

func _verifier_write() -> bool:
	var h: Object = _fabriquer()
	var v: Dictionary = h.write(["etat"], ["decision"], ["reste"], ["piege"])
	return bool(v.get("ok", false))

func _verifier_write_invalide() -> bool:
	var h: Object = _fabriquer()
	var trop: Array = []
	for i in range(33):
		trop.append("item")
	var v: Dictionary = h.write(trop, [], [], [])
	return not bool(v.get("ok", true))

func _verifier_read_derniere() -> bool:
	var h: Object = _fabriquer()
	h.write(["e1"], ["d1"], ["r1"], ["p1"])
	h.write(["e2"], ["d2"], ["r2"], ["p2"])
	var v: Dictionary = h.read()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var dossier: Dictionary = res.get("dossier", {}) as Dictionary
	var etat: Array = dossier.get("etat", []) as Array
	return etat.size() == 1 and (etat[0] as String) == "e2"

func _verifier_manques() -> bool:
	var h: Object = _fabriquer()
	h.write(["etat"], [], ["reste"], [])
	var v: Dictionary = h.read()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var manques: Array = res.get("manques", []) as Array
	return bool(res.get("complet", true)) == false and manques.size() == 2

func _verifier_export() -> bool:
	var h: Object = _fabriquer()
	h.write(["etat"], ["decision"], ["reste"], ["piege"])
	var v: Dictionary = h.export_texte()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("total", 0)) == 8

func _verifier_historique() -> bool:
	var h: Object = _fabriquer()
	h.write(["e"], ["d"], ["r"], ["p"])
	h.write(["e"], ["d"], ["r"], ["p"])
	var v: Dictionary = h.historique()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 2

func _verifier_self_test() -> bool:
	var h: Object = _fabriquer()
	var st: Dictionary = h.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["read_vide", _verifier_read_vide],
		["write", _verifier_write],
		["write_invalide", _verifier_write_invalide],
		["read_derniere", _verifier_read_derniere],
		["manques", _verifier_manques],
		["export", _verifier_export],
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
	print("handover_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
