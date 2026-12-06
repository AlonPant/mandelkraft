
extends SceneTree

# Harnais headless pour PasteStack (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/paste_stack.gd").new()

func _verifier_copie_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.copie("premiere")
	return bool(v.get("resultat", {}).get("empile", false))

func _verifier_colle() -> bool:
	var r: Object = _fabriquer()
	r.copie("premiere")
	var v: Dictionary = r.colle()
	return str(v.get("resultat", {}).get("texte", "")) == "premiere"

func _verifier_dedoublonne() -> bool:
	var r: Object = _fabriquer()
	r.copie("a")
	var v: Dictionary = r.copie("a")
	return not bool(v.get("resultat", {}).get("empile", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	for i in range(25):
		r.copie("texte " + str(i))
	var v: Dictionary = r.apercu()
	return int(v.get("resultat", {}).get("total", 0)) == 20

func _verifier_apercu() -> bool:
	var r: Object = _fabriquer()
	r.copie("un texte vraiment beaucoup trop long pour l apercu")
	var v: Dictionary = r.apercu()
	var lignes: Array = v.get("resultat", {}).get("lignes", []) as Array
	return str(lignes[0]).ends_with("...")

func _verifier_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.colle()
	return not bool(v.get("ok", true))

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.copie("")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["copie_ok", _verifier_copie_ok],
		["colle", _verifier_colle],
		["dedoublonne", _verifier_dedoublonne],
		["plafond", _verifier_plafond],
		["apercu", _verifier_apercu],
		["vide", _verifier_vide],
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
	print("pastestack_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
