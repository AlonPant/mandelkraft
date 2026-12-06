
extends SceneTree

# Harnais headless pour Exemplar (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var e: Object = load("res://addons/mandelkrafter/ai/core/exemplar.gd").new()
	e.add("resume", "un resume clair du module", true)
	e.add("resume", "autre texte sans rapport", false)
	return e

func _verifier_add_ok() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.add("resume", "troisieme exemple", true)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(v.get("ok", false)) and int(res.get("total", 0)) == 3

func _verifier_texte_vide() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.add("resume", "", true)
	return not bool(v.get("ok", true))

func _verifier_pick_ok() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.pick("resume", "un resume clair", 1)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var ex: Array = res.get("exemples", []) as Array
	return ex.size() == 1 and (ex[0] as String) == "un resume clair du module"

func _verifier_plafond_injectes() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.pick("resume", "x", 4)
	return not bool(v.get("ok", true))

func _verifier_succes_prio() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.pick("resume", "n importe quoi", 2)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var ex: Array = res.get("exemples", []) as Array
	return ex.size() == 2 and (ex[0] as String) == "un resume clair du module"

func _verifier_similarite_prio() -> bool:
	var e: Object = load("res://addons/mandelkrafter/ai/core/exemplar.gd").new()
	e.add("traduction", "traduire le fichier en anglais", true)
	e.add("traduction", "resume le module", true)
	var v: Dictionary = e.pick("traduction", "traduire un fichier", 1)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	var ex: Array = res.get("exemples", []) as Array
	return ex.size() == 1 and (ex[0] as String) == "traduire le fichier en anglais"

func _verifier_tache_inconnue() -> bool:
	var e: Object = _fabriquer()
	var v: Dictionary = e.pick("inconnu", "x", 1)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var e: Object = _fabriquer()
	var st: Dictionary = e.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["add_ok", _verifier_add_ok],
		["texte_vide", _verifier_texte_vide],
		["pick_ok", _verifier_pick_ok],
		["plafond_injectes", _verifier_plafond_injectes],
		["succes_prio", _verifier_succes_prio],
		["similarite_prio", _verifier_similarite_prio],
		["tache_inconnue", _verifier_tache_inconnue],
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
	print("exemplar_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
