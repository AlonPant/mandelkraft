
extends SceneTree

# Harnais headless pour FlatFile (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/flat_file.gd").new()

func _verifier_sections() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("[general]\nnom = alice\n[reseau]\nport = 8080\n")
	var sections: Dictionary = v.get("resultat", {}).get("sections", {}) as Dictionary
	return sections.size() == 2

func _verifier_cles_valeurs() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("[general]\nnom = alice\n")
	var sections: Dictionary = v.get("resultat", {}).get("sections", {}) as Dictionary
	return str((sections.get("general", {}) as Dictionary).get("nom", "")) == "alice"

func _verifier_dupliquee() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("[a]\nx = 1\nx = 2\n")
	return not bool(v.get("ok", true))

func _verifier_sans_section() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("racine = oui\n")
	var sections: Dictionary = v.get("resultat", {}).get("sections", {}) as Dictionary
	return str((sections.get("", {}) as Dictionary).get("racine", "")) == "oui"

func _verifier_ecrit_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ecrit({"general": {"nom": "alice"}})
	var t: String = v.get("resultat", {}).get("texte", "") as String
	return t.find("[general]") >= 0 and t.find("nom = alice") >= 0

func _verifier_aller_retour() -> bool:
	var r: Object = _fabriquer()
	var e: Dictionary = r.ecrit({"a": {"x": "1"}})
	var t: String = e.get("resultat", {}).get("texte", "") as String
	var l: Dictionary = r.lit(t)
	var sections: Dictionary = l.get("resultat", {}).get("sections", {}) as Dictionary
	return str((sections.get("a", {}) as Dictionary).get("x", "")) == "1"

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
		["sections", _verifier_sections],
		["cles_valeurs", _verifier_cles_valeurs],
		["dupliquee", _verifier_dupliquee],
		["sans_section", _verifier_sans_section],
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
	print("flatfile_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
