
extends SceneTree

# Harnais headless pour NumStyle (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/num_style.gd").new()

func _verifier_milliers() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.milliers(1234567)
	return str(v.get("resultat", {}).get("texte", "")) == "1 234 567"

func _verifier_petit_nombre() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.milliers(42)
	return str(v.get("resultat", {}).get("texte", "")) == "42"

func _verifier_negatif() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.milliers(-9876)
	return str(v.get("resultat", {}).get("texte", "")) == "-9 876"

func _verifier_zero() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.milliers(0)
	return str(v.get("resultat", {}).get("texte", "")) == "0"

func _verifier_pourcent() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.pourcent(1, 3)
	var b: Dictionary = r.pourcent(2, 4)
	return int(a.get("resultat", {}).get("pourcent", 0)) == 33 and int(b.get("resultat", {}).get("pourcent", 0)) == 50

func _verifier_octets_ko() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.octets(2048)
	return str(v.get("resultat", {}).get("texte", "")) == "2 Ko"

func _verifier_octets_mo() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.octets(3145728)
	return str(v.get("resultat", {}).get("texte", "")) == "3 Mo"

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["milliers", _verifier_milliers],
		["petit_nombre", _verifier_petit_nombre],
		["negatif", _verifier_negatif],
		["zero", _verifier_zero],
		["pourcent", _verifier_pourcent],
		["octets_ko", _verifier_octets_ko],
		["octets_mo", _verifier_octets_mo],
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
	print("numstyle_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
