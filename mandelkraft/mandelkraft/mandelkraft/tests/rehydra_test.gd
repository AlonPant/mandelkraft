extends SceneTree

# Harnais headless pour Rehydra (8 tests). Sans class_name. Sans reseau.

func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/rehydra.gd").new()

func _ecrire(chemin: String, contenu: String) -> void:
	var f: FileAccess = FileAccess.open(chemin, FileAccess.WRITE)
	f.store_string(contenu)
	f.close()

func _verifier_declare() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.declare_etape("prefs", "user://ia/rh_t1.json", ["a"])
	return bool(v.get("ok", false))

func _verifier_nom_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.declare_etape("", "x", [])
	return not bool(v.get("ok", true))

func _verifier_fichier_absent() -> bool:
	var r: Object = _fabriquer()
	r.declare_etape("a", "user://ia/rh_absent_t1.json", [])
	var run_v: Dictionary = r.run()
	var res: Dictionary = run_v.get("resultat", {}) as Dictionary
	return int(res.get("echecs", 0)) == 1

func _verifier_fichier_corrompu() -> bool:
	_ecrire("user://ia/rh_ko_t1.json", "xxxcorrompu")
	var r: Object = _fabriquer()
	r.declare_etape("a", "user://ia/rh_ko_t1.json", [])
	r.run()
	return FileAccess.file_exists("user://ia/rh_ko_t1.json.bak")

func _verifier_cle_requise() -> bool:
	_ecrire("user://ia/rh_ok_t1.json", "{\"a\":1}")
	var r: Object = _fabriquer()
	r.declare_etape("a", "user://ia/rh_ok_t1.json", ["a"])
	var run_v: Dictionary = r.run()
	return bool(run_v.get("ok", false))

func _verifier_cle_absente() -> bool:
	_ecrire("user://ia/rh_ok_t2.json", "{\"a\":1}")
	var r: Object = _fabriquer()
	r.declare_etape("a", "user://ia/rh_ok_t2.json", ["b"])
	var run_v: Dictionary = r.run()
	return not bool(run_v.get("ok", true))

func _verifier_status() -> bool:
	var r: Object = _fabriquer()
	r.declare_etape("a", "user://ia/rh_absent_t2.json", [])
	r.run()
	var s: Dictionary = r.status()
	var res: Dictionary = s.get("resultat", {}) as Dictionary
	return (res.get("dernier_rapport", {}) as Dictionary).has("echecs")

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["declare", _verifier_declare],
		["nom_invalide", _verifier_nom_invalide],
		["fichier_absent", _verifier_fichier_absent],
		["fichier_corrompu", _verifier_fichier_corrompu],
		["cle_requise", _verifier_cle_requise],
		["cle_absente", _verifier_cle_absente],
		["status", _verifier_status],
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
	print("rehydra_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
