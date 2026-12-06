
extends SceneTree

# Harnais headless pour PromptVers (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var p: Object = load("res://addons/mandelkrafter/ai/tools/prompt_vers.gd").new()
	p.save("systeme", "ligne un\nligne deux")
	p.save("systeme", "ligne un\nligne trois")
	return p

func _verifier_save_ok() -> bool:
	var p: Object = _fabriquer()
	var v: Dictionary = p.save("autre", "texte")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(v.get("ok", false)) and int(res.get("version", 0)) == 1

func _verifier_contenu_vide() -> bool:
	var p: Object = _fabriquer()
	var v: Dictionary = p.save("systeme", "")
	return not bool(v.get("ok", true))

func _verifier_diff_ajoute() -> bool:
	var p: Object = _fabriquer()
	var v: Dictionary = p.diff("systeme", 1, 2)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var ajoutes: Array = res.get("ajoutes", []) as Array
	return ajoutes.size() == 1 and (ajoutes[0] as String) == "ligne trois"

func _verifier_diff_retire() -> bool:
	var p: Object = _fabriquer()
	var v: Dictionary = p.diff("systeme", 1, 2)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var retires: Array = res.get("retires", []) as Array
	return retires.size() == 1 and (retires[0] as String) == "ligne deux"

func _verifier_rollback() -> bool:
	var p: Object = _fabriquer()
	var v: Dictionary = p.rollback("systeme", 1)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(v.get("ok", false)) and int(res.get("version", 0)) == 3

func _verifier_version_hors_bornes() -> bool:
	var p: Object = _fabriquer()
	var v: Dictionary = p.diff("systeme", 0, 2)
	return not bool(v.get("ok", true))

func _verifier_courant() -> bool:
	var p: Object = _fabriquer()
	var v: Dictionary = p.courant("systeme")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("version", 0)) == 2

func _verifier_self_test() -> bool:
	var p: Object = _fabriquer()
	var st: Dictionary = p.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["save_ok", _verifier_save_ok],
		["contenu_vide", _verifier_contenu_vide],
		["diff_ajoute", _verifier_diff_ajoute],
		["diff_retire", _verifier_diff_retire],
		["rollback", _verifier_rollback],
		["version_hors_bornes", _verifier_version_hors_bornes],
		["courant", _verifier_courant],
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
	print("promptvers_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
