
extends SceneTree

# Harnais headless pour ReleaseNotes (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/release_notes.gd").new()

func _verifier_ajoute() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("ajoute", "nouveau panneau")
	return bool(v.get("ok", false))

func _verifier_type_valide() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.ajoute("modifie", "x")
	var b: Dictionary = r.ajoute("corrige", "y")
	var c: Dictionary = r.ajoute("retire", "z")
	return bool(a.get("ok", false)) and bool(b.get("ok", false)) and bool(c.get("ok", false))

func _verifier_rendu() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("corrige", "plantage")
	r.ajoute("ajoute", "panneau")
	var lignes: Array = r.rendu().get("resultat", {}).get("lignes", []) as Array
	return str(lignes[0]).begins_with("ajoute :") and lignes.size() == 2

func _verifier_comptage() -> bool:
	var r: Object = _fabriquer()
	r.ajoute("ajoute", "a")
	r.ajoute("ajoute", "b")
	r.ajoute("corrige", "c")
	var compte: Dictionary = r.rendu().get("resultat", {}).get("compte", {})
	return int(compte.get("ajoute", 0)) == 2 and int(compte.get("corrige", 0)) == 1

func _verifier_type_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("au_pif", "texte")
	return not bool(v.get("ok", true))

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.ajoute("ajoute", "")
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 100:
		r.ajoute("ajoute", "entree " + str(i))
		i += 1
	var v: Dictionary = r.ajoute("ajoute", "de trop")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajoute", _verifier_ajoute],
		["type_valide", _verifier_type_valide],
		["rendu", _verifier_rendu],
		["comptage", _verifier_comptage],
		["type_invalide", _verifier_type_invalide],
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
	print("releasenotes_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
