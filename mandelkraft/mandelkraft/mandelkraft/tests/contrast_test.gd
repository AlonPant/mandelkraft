
extends SceneTree

# Harnais headless pour Contrast (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/contrast.gd").new()

func _verifier_ratio_noir_blanc() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("#000000", "#ffffff")
	return bool(v.get("resultat", {}).get("conforme", false))

func _verifier_couleur_validee() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("#808080", "#ffffff")
	return bool(v.get("ok", false))

func _verifier_hex_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("zzz", "#ffffff")
	return not bool(v.get("ok", true))

func _verifier_insuffisant() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("#777777", "#888888")
	return not bool(v.get("resultat", {}).get("conforme", true))

func _verifier_suggestion() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.suggestion("#eeeeee")
	return (v.get("resultat", {}).get("texte", "") as String) == "#000000"

func _verifier_noir_sur_noir() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("#0a0a0a", "#050505")
	return not bool(v.get("resultat", {}).get("conforme", true))

func _verifier_seuil() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("#303030", "#ffffff")
	return bool(v.get("resultat", {}).get("conforme", false))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ratio_noir_blanc", _verifier_ratio_noir_blanc],
		["couleur_validee", _verifier_couleur_validee],
		["hex_invalide", _verifier_hex_invalide],
		["insuffisant", _verifier_insuffisant],
		["suggestion", _verifier_suggestion],
		["noir_sur_noir", _verifier_noir_sur_noir],
		["seuil", _verifier_seuil],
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
	print("contrast_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
