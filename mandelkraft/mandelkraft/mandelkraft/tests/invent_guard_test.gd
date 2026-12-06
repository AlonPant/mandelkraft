
extends SceneTree

# Harnais headless pour InventGuard (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var g: Object = load("res://addons/mandelkrafter/ai/tools/invent_guard.gd").new()
	g.declare_inventaire(["scope", "blocker", "waypoint"])
	return g

func _verifier_declare_ok() -> bool:
	var g: Object = _fabriquer()
	return g._inventaire.size() == 3

func _verifier_ref_invalide() -> bool:
	var g: Object = _fabriquer()
	var v: Dictionary = g.scan([""])
	return not bool(v.get("ok", true))

func _verifier_existant_ok() -> bool:
	var g: Object = _fabriquer()
	var v: Dictionary = g.scan(["scope"])
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("existants", []) as Array).size() == 1

func _verifier_invente_sans_suggestion() -> bool:
	var g: Object = _fabriquer()
	var v: Dictionary = g.scan(["zzzzzzzzzzzz"])
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var inv: Array = res.get("inventes", []) as Array
	if inv.size() != 1:
		return false
	return ((inv[0] as Dictionary).get("suggestion", "x") as String) == ""

func _verifier_invente_avec_suggestion() -> bool:
	var g: Object = _fabriquer()
	var v: Dictionary = g.scan(["scoep"])
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var inv: Array = res.get("inventes", []) as Array
	if inv.size() != 1:
		return false
	return ((inv[0] as Dictionary).get("suggestion", "") as String) == "scope"

func _verifier_inventaire_vide() -> bool:
	var g: Object = load("res://addons/mandelkrafter/ai/tools/invent_guard.gd").new()
	var v: Dictionary = g.scan(["scope"])
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("inventes", []) as Array).size() == 1

func _verifier_scan_plafonne() -> bool:
	var g: Object = _fabriquer()
	var refs: Array = []
	for i in range(300):
		refs.append("ref" + str(i))
	var v: Dictionary = g.scan(refs)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var g: Object = _fabriquer()
	var st: Dictionary = g.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["declare_ok", _verifier_declare_ok],
		["ref_invalide", _verifier_ref_invalide],
		["existant_ok", _verifier_existant_ok],
		["invente_sans_suggestion", _verifier_invente_sans_suggestion],
		["invente_avec_suggestion", _verifier_invente_avec_suggestion],
		["inventaire_vide", _verifier_inventaire_vide],
		["scan_plafonne", _verifier_scan_plafonne],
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
	print("inventguard_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
