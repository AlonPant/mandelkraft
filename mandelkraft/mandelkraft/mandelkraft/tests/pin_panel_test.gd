
extends SceneTree

# Harnais headless pour PinPanel (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/pin_panel.gd").new()

func _verifier_epingle_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.epingle("explorateur")
	return bool(v.get("ok", false))

func _verifier_ordre() -> bool:
	var r: Object = _fabriquer()
	r.epingle("explorateur")
	r.epingle("journal")
	var v: Dictionary = r.liste()
	var epingles: Array = v.get("resultat", {}).get("epingles", []) as Array
	return str(epingles[0]) == "explorateur" and str(epingles[1]) == "journal"

func _verifier_retire() -> bool:
	var r: Object = _fabriquer()
	r.epingle("explorateur")
	var v: Dictionary = r.retire("explorateur")
	return bool(v.get("ok", false))

func _verifier_doublon() -> bool:
	var r: Object = _fabriquer()
	r.epingle("explorateur")
	var v: Dictionary = r.epingle("explorateur")
	return not bool(v.get("ok", true))

func _verifier_deplace() -> bool:
	var r: Object = _fabriquer()
	r.epingle("a")
	r.epingle("b")
	var v: Dictionary = r.deplace("a")
	var epingles: Array = r.liste().get("resultat", {}).get("epingles", []) as Array
	return bool(v.get("ok", false)) and str(epingles[1]) == "a"

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var dernier: Dictionary = {}
	for i in range(13):
		dernier = r.epingle("p" + str(i))
	return not bool(dernier.get("ok", true))

func _verifier_identifiant_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.epingle("mauvais id")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["epingle_ok", _verifier_epingle_ok],
		["ordre", _verifier_ordre],
		["retire", _verifier_retire],
		["doublon", _verifier_doublon],
		["deplace", _verifier_deplace],
		["plafond", _verifier_plafond],
		["identifiant_invalide", _verifier_identifiant_invalide],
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
	print("pinpanel_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
