
extends SceneTree

# Harnais headless pour Ndjson (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/ndjson.gd").new()

func _verifier_lit_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("{\"a\": 1}\n{\"a\": 2}\n")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_ligne_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("{\"a\": 1}\npas du json\n")
	return not bool(v.get("ok", true)) and int(v.get("resultat", {}).get("ligne", 0)) == 2

func _verifier_lignes_vides() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("{\"a\": 1}\n\n\n{\"a\": 2}\n")
	return int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_ecrit_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ecrit([{"a": 1}, {"a": 2}])
	var t: String = v.get("resultat", {}).get("texte", "") as String
	return bool(v.get("ok", false)) and t.find("\n") >= 0

func _verifier_aller_retour() -> bool:
	var r: Object = _fabriquer()
	var e: Dictionary = r.ecrit([{"a": 1}, {"b": [1, 2]}])
	var t: String = e.get("resultat", {}).get("texte", "") as String
	var l: Dictionary = r.lit(t)
	return bool(l.get("ok", false)) and int(l.get("resultat", {}).get("total", 0)) == 2

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: String = ""
	for i in range(501):
		gros += "{\"i\": " + str(i) + "}\n"
	var v: Dictionary = r.lit(gros)
	return not bool(v.get("ok", true))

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
		["ligne_invalide", _verifier_ligne_invalide],
		["lignes_vides", _verifier_lignes_vides],
		["ecrit_ok", _verifier_ecrit_ok],
		["aller_retour", _verifier_aller_retour],
		["plafond", _verifier_plafond],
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
	print("ndjson_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
