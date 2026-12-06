extends SceneTree

# Harnais headless pour MemMap (8 tests). Sans class_name. Sans reseau.

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/mem_map.gd").new()

func _verifier_declare() -> bool:
	var m: Object = _fabriquer()
	var r: Dictionary = m.declarer_store("agent", "cache", 100, 5)
	return bool(r.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var m: Object = _fabriquer()
	var r: Dictionary = m.declarer_store("Agent", "cache", 1, 1)
	return not bool(r.get("ok", true))

func _verifier_hors_bornes() -> bool:
	var m: Object = _fabriquer()
	var r1: Dictionary = m.declarer_store("agent", "cache", -1, 1)
	var r2: Dictionary = m.declarer_store("agent", "cache", 1, -1)
	return (not bool(r1.get("ok", true))) and (not bool(r2.get("ok", true)))

func _verifier_carte() -> bool:
	var m: Object = _fabriquer()
	m.declarer_store("agent", "cache_a", 100, 5)
	m.declarer_store("ui", "cache_b", 50, 2)
	var c: Dictionary = m.carte()
	var res: Dictionary = c.get("resultat", {}) as Dictionary
	return int(res.get("total_taille", 0)) == 150 and int(res.get("total_entrees", 0)) == 7

func _verifier_export() -> bool:
	var m: Object = _fabriquer()
	m.declarer_store("agent", "cache", 100, 5)
	var ex: Dictionary = m.export_texte()
	var texte: String = str((ex.get("resultat", {}) as Dictionary).get("texte", ""))
	return texte.begins_with("CARTE MEMOIRE") and texte.contains("cache")

func _verifier_diff() -> bool:
	var m: Object = _fabriquer()
	m.declarer_store("agent", "cache", 100, 5)
	var c1: Dictionary = m.carte()
	m.declarer_store("agent", "cache", 120, 5)
	var d: Dictionary = m.diff(c1, m.carte())
	var res: Dictionary = d.get("resultat", {}) as Dictionary
	return (res.get("changes", []) as Array).size() == 1

func _verifier_diff_ajout_suppression() -> bool:
	var m: Object = _fabriquer()
	m.declarer_store("agent", "a", 1, 1)
	var c1: Dictionary = m.carte()
	var m2: Object = _fabriquer()
	m2.declarer_store("ui", "b", 1, 1)
	var d: Dictionary = m.diff(c1, m2.carte())
	var res: Dictionary = d.get("resultat", {}) as Dictionary
	return (res.get("supprimes", []) as Array).has("agent/a") and (res.get("ajoutes", []) as Array).has("ui/b")

func _verifier_self_test() -> bool:
	var m: Object = _fabriquer()
	var st: Dictionary = m.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["declare", _verifier_declare],
		["nom_invalide", _verifier_nom_invalide],
		["hors_bornes", _verifier_hors_bornes],
		["carte", _verifier_carte],
		["export", _verifier_export],
		["diff", _verifier_diff],
		["diff_ajout_suppression", _verifier_diff_ajout_suppression],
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
	print("memmap_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
