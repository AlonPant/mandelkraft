
extends SceneTree

# Harnais headless pour SemCache (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var c: Object = load("res://addons/mandelkrafter/ai/core/sem_cache.gd").new()
	c.definir("comment compiler le projet", "lancer install_mandelkraft.ps1")
	return c

func _verifier_set_ok() -> bool:
	var c: Object = _fabriquer()
	var v: Dictionary = c.definir("autre question", "autre reponse")
	return bool(v.get("ok", false))

func _verifier_seuil_invalide() -> bool:
	var c: Object = _fabriquer()
	var v: Dictionary = c.set_seuil(0.1)
	return not bool(v.get("ok", true))

func _verifier_get_vide_miss() -> bool:
	var c: Object = load("res://addons/mandelkrafter/ai/core/sem_cache.gd").new()
	var v: Dictionary = c.lire("question quelconque")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return not bool(res.get("hit", true))

func _verifier_get_exact_hit() -> bool:
	var c: Object = _fabriquer()
	var v: Dictionary = c.lire("comment compiler le projet")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(res.get("hit", false))

func _verifier_get_proche_hit() -> bool:
	var c: Object = _fabriquer()
	var v: Dictionary = c.lire("comment compiler le projet entier")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(res.get("hit", false))

func _verifier_get_loin_miss() -> bool:
	var c: Object = _fabriquer()
	var v: Dictionary = c.lire("quelle heure est il")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return not bool(res.get("hit", true))

func _verifier_evict_fifo() -> bool:
	var c: Object = load("res://addons/mandelkrafter/ai/core/sem_cache.gd").new()
	for i in range(70):
		c.definir("question " + str(i), "reponse " + str(i))
	var v: Dictionary = c.lire("question 0")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return not bool(res.get("hit", true))

func _verifier_self_test() -> bool:
	var c: Object = _fabriquer()
	var st: Dictionary = c.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["set_ok", _verifier_set_ok],
		["seuil_invalide", _verifier_seuil_invalide],
		["get_vide_miss", _verifier_get_vide_miss],
		["get_exact_hit", _verifier_get_exact_hit],
		["get_proche_hit", _verifier_get_proche_hit],
		["get_loin_miss", _verifier_get_loin_miss],
		["evict_fifo", _verifier_evict_fifo],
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
	print("semcache_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
