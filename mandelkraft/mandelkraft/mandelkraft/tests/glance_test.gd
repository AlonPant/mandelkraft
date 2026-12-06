
extends SceneTree

# Harnais headless pour Glance (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/glance.gd").new()

func _verifier_compteur_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compteur("taches", 5, 1)
	return bool(v.get("ok", false))

func _verifier_mise_a_jour() -> bool:
	var r: Object = _fabriquer()
	r.compteur("taches", 5)
	r.compteur("taches", 7)
	var v: Dictionary = r.resume()
	var entrees: Array = v.get("resultat", {}).get("entrees", []) as Array
	return entrees.size() == 1 and int((entrees[0] as Dictionary).get("valeur", 0)) == 7

func _verifier_tri_priorite() -> bool:
	var r: Object = _fabriquer()
	r.compteur("taches", 5, 1)
	r.compteur("alertes", 2, 5)
	var v: Dictionary = r.resume()
	var entrees: Array = v.get("resultat", {}).get("entrees", []) as Array
	return str((entrees[0] as Dictionary).get("nom", "")) == "alertes"

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var dernier: Dictionary = {}
	for i in range(21):
		dernier = r.compteur("c" + str(i), i)
	return not bool(dernier.get("ok", true))

func _verifier_horodatage() -> bool:
	var r: Object = _fabriquer()
	r.compteur("taches", 5, 1)
	r.avancer(30)
	r.compteur("taches", 6, 1)
	var v: Dictionary = r.resume()
	var entrees: Array = v.get("resultat", {}).get("entrees", []) as Array
	return int((entrees[0] as Dictionary).get("quand", 0)) == 30

func _verifier_nom_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compteur("", 1)
	return not bool(v.get("ok", true))

func _verifier_suppression() -> bool:
	var r: Object = _fabriquer()
	r.compteur("taches", 5)
	r.supprime("taches")
	var v: Dictionary = r.resume()
	return int(v.get("resultat", {}).get("total", 9)) == 0

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["compteur_ok", _verifier_compteur_ok],
		["mise_a_jour", _verifier_mise_a_jour],
		["tri_priorite", _verifier_tri_priorite],
		["plafond", _verifier_plafond],
		["horodatage", _verifier_horodatage],
		["nom_invalide", _verifier_nom_invalide],
		["suppression", _verifier_suppression],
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
	print("glance_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
