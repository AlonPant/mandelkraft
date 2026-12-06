
extends SceneTree

# Harnais headless pour DiffText (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/diff_text.gd").new()

func _verifier_identiques() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare("ligne1\nligne2", "ligne1\nligne2")
	return int(v.get("resultat", {}).get("communes", 0)) == 2

func _verifier_ajoute() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare("ligne1", "ligne1\nligne2")
	return (v.get("resultat", {}).get("ajoutees", []) as Array).has("ligne2")

func _verifier_supprime() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare("ligne1\nligne2", "ligne1")
	return (v.get("resultat", {}).get("supprimees", []) as Array).has("ligne2")

func _verifier_mixte() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare("a\nb\nc", "a\nx\nc")
	return (v.get("resultat", {}).get("ajoutees", []) as Array).has("x") and (v.get("resultat", {}).get("supprimees", []) as Array).has("b")

func _verifier_resume() -> bool:
	var r: Object = _fabriquer()
	var d: Dictionary = r.compare("a", "a\nb")
	var v: Dictionary = r.resume(d.get("resultat", {}))
	return str(v.get("resultat", {}).get("verdict", "")) == "ajout"

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare("", "x")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: String = "l\n"
	var i: int = 0
	while i <= 500:
		gros += "x" + str(i) + "\n"
		i += 1
	var v: Dictionary = r.compare(gros, "y")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["identiques", _verifier_identiques],
		["ajoute", _verifier_ajoute],
		["supprime", _verifier_supprime],
		["mixte", _verifier_mixte],
		["resume", _verifier_resume],
		["texte_vide", _verifier_texte_vide],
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
	print("difftext_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
