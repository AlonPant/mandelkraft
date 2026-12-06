
extends SceneTree

# Harnais headless pour Snippet (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/snippet.gd").new()

func _verifier_ajoute() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("tri_bulles", "gdscript", "pass")
	return bool(v.get("ok", false))

func _verifier_lit() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("tri_bulles", "gdscript", "pass")
	var v: Dictionary = r.lit("tri_bulles")
	return str(v.get("resultat", {}).get("langage", "")) == "gdscript"

func _verifier_cherche_nom() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("tri_bulles", "gdscript", "pass")
	r.ajoute("tri_rapide", "gdscript", "pass")
	var v: Dictionary = r.cherche("tri")
	return (v.get("resultat", {}).get("trouves", []) as Array).size() == 2

func _verifier_cherche_contenu() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("extrait_a", "gdscript", "func tri_rapide(liste: Array) -> Array:")
	r.ajoute("extrait_b", "gdscript", "pass")
	var v: Dictionary = r.cherche("rapide")
	return (v.get("resultat", {}).get("trouves", []) as Array).has("extrait_a")

func _verifier_supprime() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("tri_bulles", "gdscript", "pass")
	r.supprime("tri_bulles")
	var v: Dictionary = r.lit("tri_bulles")
	return not bool(v.get("ok", true))

func _verifier_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.lit("fantome")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 30:
		r.ajoute("s" + str(i), "gdscript", "pass")
		i += 1
	var v: Dictionary = r.ajoute("de_trop", "gdscript", "pass")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajoute", _verifier_ajoute],
		["lit", _verifier_lit],
		["cherche_nom", _verifier_cherche_nom],
		["cherche_contenu", _verifier_cherche_contenu],
		["supprime", _verifier_supprime],
		["inconnu", _verifier_inconnu],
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
	print("snippet_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
