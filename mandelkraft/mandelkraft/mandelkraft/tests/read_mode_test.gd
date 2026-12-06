
extends SceneTree

# Harnais headless pour ReadMode (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/read_mode.gd").new(["explorateur", "journal"])

func _verifier_activation() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.bascule()
	return bool(v.get("resultat", {}).get("actif", false))

func _verifier_desactivation() -> bool:
	var r: Object = _fabriquer()
	r.bascule()
	var v: Dictionary = r.bascule()
	return not bool(v.get("resultat", {}).get("actif", true))

func _verifier_largeur_plafonnee() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.largeur(200)
	return not bool(v.get("ok", true))

func _verifier_panneaux_masques() -> bool:
	var r: Object = _fabriquer()
	r.bascule()
	var v: Dictionary = r.etat()
	var masques: Array = v.get("resultat", {}).get("masques", []) as Array
	return masques.has("explorateur") and masques.has("journal")

func _verifier_etat_exporte() -> bool:
	var r: Object = _fabriquer()
	r.bascule()
	var v: Dictionary = r.etat()
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(res.get("actif", false)) and int(res.get("largeur", 0)) == 80

func _verifier_largeur_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.largeur(10)
	return not bool(v.get("ok", true))

func _verifier_panneaux_visibles() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.etat()
	return int((v.get("resultat", {}).get("masques", []) as Array).size()) == 0

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["activation", _verifier_activation],
		["desactivation", _verifier_desactivation],
		["largeur_plafonnee", _verifier_largeur_plafonnee],
		["panneaux_masques", _verifier_panneaux_masques],
		["etat_exporte", _verifier_etat_exporte],
		["largeur_invalide", _verifier_largeur_invalide],
		["panneaux_visibles", _verifier_panneaux_visibles],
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
	print("readmode_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
