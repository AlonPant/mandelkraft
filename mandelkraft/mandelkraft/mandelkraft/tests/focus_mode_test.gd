
extends SceneTree

# Harnais headless pour FocusMode (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/focus_mode.gd").new()

func _verifier_active() -> bool:
	var r: Object = _fabriquer()
	r.active(100)
	var v: Dictionary = r.etat()
	return bool(v.get("resultat", {}).get("actif", false))

func _verifier_prioritaire_passe() -> bool:
	var r: Object = _fabriquer()
	r.active(100)
	var v: Dictionary = r.notifie("erreur", "disque plein")
	return bool(v.get("resultat", {}).get("passe", false))

func _verifier_non_prioritaire_bloquee() -> bool:
	var r: Object = _fabriquer()
	r.active(100)
	var v: Dictionary = r.notifie("info", "build termine")
	return not bool(v.get("resultat", {}).get("passe", true)) and int(v.get("resultat", {}).get("file", 0)) == 1

func _verifier_file_liberation() -> bool:
	var r: Object = _fabriquer()
	r.active(10)
	r.notifie("info", "a")
	r.notifie("info", "b")
	r.avancer(10)
	var v: Dictionary = r.libere()
	return int(v.get("resultat", {}).get("liberees", 0)) == 2

func _verifier_expire() -> bool:
	var r: Object = _fabriquer()
	r.active(10)
	r.avancer(10)
	var v: Dictionary = r.notifie("info", "apres")
	return bool(v.get("resultat", {}).get("passe", false))

func _verifier_categorie_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.notifie("", "x")
	return not bool(v.get("ok", true))

func _verifier_duree_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.active(0)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["active", _verifier_active],
		["prioritaire_passe", _verifier_prioritaire_passe],
		["non_prioritaire_bloquee", _verifier_non_prioritaire_bloquee],
		["file_liberation", _verifier_file_liberation],
		["expire", _verifier_expire],
		["categorie_vide", _verifier_categorie_vide],
		["duree_invalide", _verifier_duree_invalide],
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
	print("focusmode_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
