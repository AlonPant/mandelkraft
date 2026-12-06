
extends SceneTree

# Harnais headless pour Confine (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/confine.gd").new(["projet/src"], ["secret", ".tmp"])

func _verifier_autorise() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("projet/src/main.gd")
	return bool(v.get("resultat", {}).get("autorise", false))

func _verifier_hors_perimetre() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("autre/main.gd")
	return not bool(v.get("resultat", {}).get("autorise", true))

func _verifier_pattern_interdit() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("projet/src/secret.gd")
	return (v.get("resultat", {}).get("motif", "") as String) == "motif interdit"

func _verifier_chemin_normalise() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("projet\\src\\main.gd")
	return bool(v.get("resultat", {}).get("autorise", false))

func _verifier_racine_exacte() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verdict("projet/src")
	return bool(v.get("resultat", {}).get("autorise", false))

func _verifier_perimetre_vide() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/confine.gd").new()
	var v: Dictionary = r.verdict("libre.gd")
	return not bool(v.get("resultat", {}).get("autorise", true))

func _verifier_journal() -> bool:
	var r: Object = _fabriquer()
	r.verdict("projet/src/main.gd")
	var v: Dictionary = r.journal()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("entrees", 0)) == 1

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["autorise", _verifier_autorise],
		["hors_perimetre", _verifier_hors_perimetre],
		["pattern_interdit", _verifier_pattern_interdit],
		["chemin_normalise", _verifier_chemin_normalise],
		["racine_exacte", _verifier_racine_exacte],
		["perimetre_vide", _verifier_perimetre_vide],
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
	print("confine_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
