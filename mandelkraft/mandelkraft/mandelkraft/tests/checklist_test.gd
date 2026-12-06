
extends SceneTree

# Harnais headless pour Checklist (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/checklist.gd").new()

func _verifier_ajoute() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a")
	var v: Dictionary = r.progression()
	return int(v.get("resultat", {}).get("total", 0)) == 1

func _verifier_coche() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a")
	var v: Dictionary = r.coche("a", true)
	return bool(v.get("ok", false)) and bool(v.get("resultat", {}).get("coche", false))

func _verifier_decoche() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a")
	r.coche("a", true)
	r.coche("a", false)
	var v: Dictionary = r.progression()
	return int(v.get("resultat", {}).get("cochees", 9)) == 0

func _verifier_progression() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a")
	r.ajoute("b")
	r.coche("a", true)
	var v: Dictionary = r.progression()
	return int(v.get("resultat", {}).get("pourcent", 0)) == 50

func _verifier_tout_coche() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("a")
	r.ajoute("b")
	r.coche("a", true)
	r.coche("b", true)
	var v: Dictionary = r.progression()
	return bool(v.get("resultat", {}).get("termine", false))

func _verifier_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.coche("fantome", true)
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 50:
		r.ajoute("i" + str(i))
		i += 1
	var v: Dictionary = r.ajoute("de_trop")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajoute", _verifier_ajoute],
		["coche", _verifier_coche],
		["decoche", _verifier_decoche],
		["progression", _verifier_progression],
		["tout_coche", _verifier_tout_coche],
		["inconnu", _verifier_inconnu],
		["plafond", _verifier_plafond],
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
	print("checklist_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
