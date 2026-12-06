
extends SceneTree

# Harnais headless pour DataMigr (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var plan: Array = [
		{"action": "renomme", "champ": "nom", "vers": "identite"},
		{"action": "defaut", "champ": "statut", "valeur": "nouveau"},
		{"action": "supprime", "champ": "vieux"}
	]
	return load("res://addons/mandelkrafter/ai/core/data_migr.gd").new(plan)

func _verifier_renomme_champ() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue([{"nom": "alice"}])
	var sorties: Array = v.get("resultat", {}).get("sorties", []) as Array
	var sortie: Dictionary = sorties[0] as Dictionary
	return sortie.has("identite") and not sortie.has("nom")

func _verifier_valeur_defaut() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue([{"nom": "alice"}])
	var sorties: Array = v.get("resultat", {}).get("sorties", []) as Array
	return str((sorties[0] as Dictionary).get("statut", "")) == "nouveau"

func _verifier_supprime_champ() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue([{"nom": "alice", "vieux": 1}])
	var sorties: Array = v.get("resultat", {}).get("sorties", []) as Array
	return not (sorties[0] as Dictionary).has("vieux")

func _verifier_ordre_etapes() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue([{"nom": "a", "vieux": 1}])
	var sorties: Array = v.get("resultat", {}).get("sorties", []) as Array
	var sortie: Dictionary = sorties[0] as Dictionary
	return sortie.has("identite") and str(sortie.get("statut", "")) == "nouveau" and not sortie.has("vieux")

func _verifier_enregistrement_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue([{}])
	var sorties: Array = v.get("resultat", {}).get("sorties", []) as Array
	return str((sorties[0] as Dictionary).get("statut", "")) == "nouveau"

func _verifier_bilan() -> bool:
	var r: Object = _fabriquer()
	r.joue([{"nom": "a"}])
	var b: Dictionary = r.bilan()
	var etapes: Array = b.get("resultat", {}).get("etapes", []) as Array
	return etapes.size() == 3

func _verifier_plan_vide() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/data_migr.gd").new()
	var v: Dictionary = r.joue([{"a": 1}])
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["renomme_champ", _verifier_renomme_champ],
		["valeur_defaut", _verifier_valeur_defaut],
		["supprime_champ", _verifier_supprime_champ],
		["ordre_etapes", _verifier_ordre_etapes],
		["enregistrement_vide", _verifier_enregistrement_vide],
		["bilan", _verifier_bilan],
		["plan_vide", _verifier_plan_vide],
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
	print("datamigr_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
