
extends SceneTree

# Harnais headless pour UpgradePath (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var r: Object = load("res://addons/mandelkrafter/ai/core/upgrade_path.gd").new()
	r.version("v1", 1, "base")
	r.version("v2", 2, "migration")
	r.version("v3", 3, "format")
	return r

func _verifier_version() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/upgrade_path.gd").new()
	var v: Dictionary = r.version("v1", 1, "base")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("rang", 0)) == 1

func _verifier_chemin_simple() -> bool:
	var r: Object = _fabriquer()
	var c: Dictionary = r.chemin("v1", "v2")
	return (c.get("resultat", {}).get("etapes", []) as Array).size() == 1

func _verifier_chemin_multi() -> bool:
	var r: Object = _fabriquer()
	var c: Dictionary = r.chemin("v1", "v3")
	var etapes: Array = c.get("resultat", {}).get("etapes", []) as Array
	return etapes.size() == 2 and str(etapes[0]).begins_with("v2")

func _verifier_saut_refuse() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/upgrade_path.gd").new()
	r.version("v1", 1, "a")
	r.version("v3", 3, "c")
	var v: Dictionary = r.chemin("v1", "v3")
	return not bool(v.get("ok", true))

func _verifier_descendant() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.chemin("v3", "v1")
	return not bool(v.get("ok", true))

func _verifier_inconnue() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.chemin("v1", "v99")
	return not bool(v.get("ok", true))

func _verifier_double() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.version("v1", 9, "x")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["version", _verifier_version],
		["chemin_simple", _verifier_chemin_simple],
		["chemin_multi", _verifier_chemin_multi],
		["saut_refuse", _verifier_saut_refuse],
		["descendant", _verifier_descendant],
		["inconnue", _verifier_inconnue],
		["double", _verifier_double],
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
	print("upgradepath_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
