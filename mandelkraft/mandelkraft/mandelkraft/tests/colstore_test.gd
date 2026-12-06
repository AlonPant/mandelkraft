
extends SceneTree

# Harnais headless pour ColStore (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/colstore.gd").new()

func _verifier_ajoute_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute({"nom": "alice", "age": "30"})
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("lignes", 0)) == 1

func _verifier_colonne() -> bool:
	var r: Object = _fabriquer()
	r.ajoute({"nom": "alice"})
	var v: Dictionary = r.colonne("nom")
	var valeurs: Array = v.get("resultat", {}).get("valeurs", []) as Array
	return bool(v.get("ok", false)) and str(valeurs[0]) == "alice"

func _verifier_ligne_reconstituee() -> bool:
	var r: Object = _fabriquer()
	r.ajoute({"nom": "alice"})
	r.ajoute({"nom": "bob", "ville": "paris"})
	var v: Dictionary = r.ligne(1)
	var ligne: Dictionary = v.get("resultat", {}).get("ligne", {}) as Dictionary
	return str(ligne.get("ville", "")) == "paris" and str(ligne.get("nom", "")) == "bob"

func _verifier_colonnes_croissantes() -> bool:
	var r: Object = _fabriquer()
	r.ajoute({"nom": "alice", "age": "30"})
	r.ajoute({"nom": "bob"})
	var v: Dictionary = r.colonne("age")
	var valeurs: Array = v.get("resultat", {}).get("valeurs", []) as Array
	return str(valeurs[1]) == "" and valeurs.size() == 2

func _verifier_compte() -> bool:
	var r: Object = _fabriquer()
	r.ajoute({"a": "1"})
	r.ajoute({"a": "2"})
	var v: Dictionary = r.compte()
	return int(v.get("resultat", {}).get("lignes", 0)) == 2

func _verifier_vide_refuse() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute({})
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/colstore.gd").new()
	var dernier: Dictionary = {}
	for i in range(501):
		dernier = r.ajoute({"i": str(i)})
	return not bool(dernier.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajoute_ok", _verifier_ajoute_ok],
		["colonne", _verifier_colonne],
		["ligne_reconstituee", _verifier_ligne_reconstituee],
		["colonnes_croissantes", _verifier_colonnes_croissantes],
		["compte", _verifier_compte],
		["vide_refuse", _verifier_vide_refuse],
		["plafond", _verifier_plafond],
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
	print("colstore_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
