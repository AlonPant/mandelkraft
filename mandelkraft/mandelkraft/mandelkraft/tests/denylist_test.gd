
extends SceneTree

# Harnais headless pour DenyList (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/denylist.gd").new(["secret", "admin"])

func _verifier_refuse_souschaine() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie("lire secret.gd")
	return not bool(v.get("resultat", {}).get("autorise", true))

func _verifier_autorise_autre() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie("main.gd")
	return bool(v.get("resultat", {}).get("autorise", false))

func _verifier_doublon() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("secret")
	return not bool(v.get("ok", true))

func _verifier_retire_absent() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.retire("inconnu")
	return not bool(v.get("ok", true))

func _verifier_motif_trop_court() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("x")
	return not bool(v.get("ok", true))

func _verifier_cible_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie("")
	return not bool(v.get("ok", true))

func _verifier_journal() -> bool:
	var r: Object = _fabriquer()
	r.verifie("lire secret.gd")
	var v: Dictionary = r.journal()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 1

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["refuse_souschaine", _verifier_refuse_souschaine],
		["autorise_autre", _verifier_autorise_autre],
		["doublon", _verifier_doublon],
		["retire_absent", _verifier_retire_absent],
		["motif_trop_court", _verifier_motif_trop_court],
		["cible_vide", _verifier_cible_vide],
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
	print("denylist_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
