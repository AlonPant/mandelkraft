
extends SceneTree

# Harnais headless pour AllowList (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/allowlist.gd").new()

func _verifier_ajoute_verifie() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("git")
	var v: Dictionary = r.verifie("git")
	return bool(v.get("resultat", {}).get("autorise", false))

func _verifier_absent() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie("curl")
	return not bool(v.get("resultat", {}).get("autorise", true))

func _verifier_prefixe() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("git")
	var v: Dictionary = r.verifie("git/push", true)
	return bool(v.get("resultat", {}).get("autorise", false))

func _verifier_retire() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("git")
	r.retire("git")
	var v: Dictionary = r.verifie("git")
	return not bool(v.get("resultat", {}).get("autorise", true))

func _verifier_doublon() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("git")
	var v: Dictionary = r.ajoute("git")
	return not bool(v.get("ok", true))

func _verifier_nom_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("mauvais nom!")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var dernier: Dictionary = {}
	for i in range(201):
		dernier = r.ajoute("out_" + str(i))
	return not bool(dernier.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajoute_verifie", _verifier_ajoute_verifie],
		["absent", _verifier_absent],
		["prefixe", _verifier_prefixe],
		["retire", _verifier_retire],
		["doublon", _verifier_doublon],
		["nom_invalide", _verifier_nom_invalide],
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
	print("allowlist_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
