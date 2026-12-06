
extends SceneTree

# Harnais headless pour RandPick (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/rand_pick.gd").new(42)

func _verifier_intervalle() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.entier(1, 10)
	var n: int = int(v.get("resultat", {}).get("valeur", 0))
	return n >= 1 and n <= 10

func _verifier_reproductible() -> bool:
	var a: Object = _fabriquer()
	var b: Object = _fabriquer()
	var x: Dictionary = a.entier(1, 100)
	var y: Dictionary = b.entier(1, 100)
	return int(x.get("resultat", {}).get("valeur", 0)) == int(y.get("resultat", {}).get("valeur", 0))

func _verifier_sequences_differentes() -> bool:
	var a: Object = _fabriquer()
	var b: Object = load("res://addons/mandelkrafter/ai/core/rand_pick.gd").new(43)
	var x: Dictionary = a.entier(1, 100)
	var y: Dictionary = b.entier(1, 100)
	return int(x.get("resultat", {}).get("valeur", 0)) != int(y.get("resultat", {}).get("valeur", 0))

func _verifier_element_liste() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.element(["rouge", "vert", "bleu"])
	var ev: String = str(v.get("resultat", {}).get("valeur", ""))
	return ev == "rouge" or ev == "vert" or ev == "bleu"

func _verifier_liste_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.element([])
	return not bool(v.get("ok", true))

func _verifier_intervalle_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.entier(10, 1)
	return not bool(v.get("ok", true))

func _verifier_dans_bornes() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 50:
		var t: Dictionary = r.entier(5, 9)
		var n: int = int(t.get("resultat", {}).get("valeur", 0))
		if n < 5 or n > 9:
			return false
		i += 1
	return true

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["intervalle", _verifier_intervalle],
		["reproductible", _verifier_reproductible],
		["sequences_differentes", _verifier_sequences_differentes],
		["element_liste", _verifier_element_liste],
		["liste_vide", _verifier_liste_vide],
		["intervalle_invalide", _verifier_intervalle_invalide],
		["dans_bornes", _verifier_dans_bornes],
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
	print("randpick_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
