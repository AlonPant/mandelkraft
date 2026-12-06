
extends SceneTree

# Harnais headless pour CsvFlow (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/csv_flow.gd").new()

func _verifier_lit_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("nom,age\nalice,30\nbob,25\n")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_guillemets() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("nom,note\n\"Durand, Jean\",15\n")
	var lignes: Array = v.get("resultat", {}).get("lignes", []) as Array
	if lignes.size() != 1:
		return false
	return str((lignes[0] as Dictionary).get("nom", "")) == "Durand, Jean"

func _verifier_separateur() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("a;b\n1;2\n", ";")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("total", 0)) == 1

func _verifier_ligne_inegale() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("a,b\n1\n2,3\n")
	return int(v.get("resultat", {}).get("inegales", 0)) == 2

func _verifier_ecrit_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ecrit(["nom", "age"], [{"nom": "alice", "age": "30"}])
	var t: String = v.get("resultat", {}).get("texte", "") as String
	return t.begins_with("nom,age\nalice,30")

func _verifier_aller_retour() -> bool:
	var r: Object = _fabriquer()
	var e: Dictionary = r.ecrit(["a", "b"], [{"a": "1", "b": "2"}])
	var t: String = e.get("resultat", {}).get("texte", "") as String
	var l: Dictionary = r.lit(t)
	var lignes: Array = l.get("resultat", {}).get("lignes", []) as Array
	return bool(l.get("ok", false)) and str((lignes[0] as Dictionary).get("a", "")) == "1"

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["lit_ok", _verifier_lit_ok],
		["guillemets", _verifier_guillemets],
		["separateur", _verifier_separateur],
		["ligne_inegale", _verifier_ligne_inegale],
		["ecrit_ok", _verifier_ecrit_ok],
		["aller_retour", _verifier_aller_retour],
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
	print("csvflow_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
