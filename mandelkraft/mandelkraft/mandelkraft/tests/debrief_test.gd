
extends SceneTree

# Harnais headless pour Debrief (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/debrief.gd").new()

func _verifier_point_succes() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("succes", "couverture en hausse")
	return bool(v.get("ok", false))

func _verifier_point_echec() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("echec", "test flaky")
	return str(v.get("resultat", {}).get("categorie", "")) == "echec"

func _verifier_point_action() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("action", "isoler le test")
	return str(v.get("resultat", {}).get("categorie", "")) == "action"

func _verifier_rendu() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("echec", "b")
	r.ajoute("succes", "a")
	var lignes: Array = r.rendu().get("resultat", {}).get("lignes", []) as Array
	return str(lignes[0]).begins_with("succes :") and lignes.size() == 2

func _verifier_comptage() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("succes", "a")
	r.ajoute("action", "b")
	r.ajoute("action", "c")
	var compte: Dictionary = r.rendu().get("resultat", {}).get("compte", {})
	return int(compte.get("action", 0)) == 2

func _verifier_categorie_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("au_pif", "texte")
	return not bool(v.get("ok", true))

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("succes", "")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["point_succes", _verifier_point_succes],
		["point_echec", _verifier_point_echec],
		["point_action", _verifier_point_action],
		["rendu", _verifier_rendu],
		["comptage", _verifier_comptage],
		["categorie_invalide", _verifier_categorie_invalide],
		["texte_vide", _verifier_texte_vide],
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
	print("debrief_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
