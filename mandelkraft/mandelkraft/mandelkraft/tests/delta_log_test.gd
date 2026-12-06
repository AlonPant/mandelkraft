
extends SceneTree

# Harnais headless pour DeltaLog (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/delta_log.gd").new()

func _verifier_delta_ok() -> bool:
	var r: Object = _fabriquer()
	var etat: Dictionary = {"a": "1"}
	var v: Dictionary = r.applique(etat, "a", "2")
	return bool(v.get("ok", false)) and str(etat.get("a", "")) == "2"

func _verifier_ajout() -> bool:
	var r: Object = _fabriquer()
	var etat: Dictionary = {}
	var v: Dictionary = r.applique(etat, "b", "x")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return str(res.get("avant", "y")) == "" and str(etat.get("b", "")) == "x"

func _verifier_valeur_avant() -> bool:
	var r: Object = _fabriquer()
	var etat: Dictionary = {"a": "1"}
	r.applique(etat, "a", "2")
	var j: Dictionary = r.journal()
	var lignes: Array = j.get("resultat", {}).get("lignes", []) as Array
	if lignes.size() != 1:
		return false
	return str((lignes[0] as Dictionary).get("avant", "")) == "1"

func _verifier_rejoue() -> bool:
	var r: Object = _fabriquer()
	var etat: Dictionary = {"a": "1"}
	r.applique(etat, "a", "2")
	var cible: Dictionary = {"a": "0"}
	var v: Dictionary = r.rejoue(cible, 0)
	var etat_final: Dictionary = v.get("resultat", {}).get("etat", {}) as Dictionary
	return str(etat_final.get("a", "")) == "2"

func _verifier_retour_arriere() -> bool:
	var r: Object = _fabriquer()
	var etat: Dictionary = {"a": "1"}
	r.applique(etat, "a", "2")
	var v: Dictionary = r.retour(etat, 1)
	var etat_final: Dictionary = v.get("resultat", {}).get("etat", {}) as Dictionary
	return str(etat_final.get("a", "")) == "1"

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: Dictionary = {}
	for i in range(105):
		r.applique(gros, "cle" + str(i), "v")
	var j: Dictionary = r.journal()
	return int(j.get("resultat", {}).get("entrees", 0)) == 100

func _verifier_cle_vide() -> bool:
	var r: Object = _fabriquer()
	var etat: Dictionary = {}
	var v: Dictionary = r.applique(etat, "", "v")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["delta_ok", _verifier_delta_ok],
		["ajout", _verifier_ajout],
		["valeur_avant", _verifier_valeur_avant],
		["rejoue", _verifier_rejoue],
		["retour_arriere", _verifier_retour_arriere],
		["plafond", _verifier_plafond],
		["cle_vide", _verifier_cle_vide],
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
	print("deltalog_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
