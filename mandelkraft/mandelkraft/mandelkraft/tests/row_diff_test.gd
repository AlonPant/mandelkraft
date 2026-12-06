
extends SceneTree

# Harnais headless pour RowDiff (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/row_diff.gd").new()

func _verifier_ajoutes() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare([{"id": "1"}], [{"id": "1"}, {"id": "2"}], "id")
	return (v.get("resultat", {}).get("ajoutees", []) as Array).has("2")

func _verifier_supprimees() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare([{"id": "1"}, {"id": "2"}], [{"id": "1"}], "id")
	return (v.get("resultat", {}).get("supprimees", []) as Array).has("2")

func _verifier_modifiees() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare([{"id": "1", "nom": "a"}], [{"id": "1", "nom": "b"}], "id")
	var modifiees: Array = v.get("resultat", {}).get("modifiees", []) as Array
	return modifiees.size() == 1 and ((modifiees[0] as Dictionary).get("champs", []) as Array).has("nom")

func _verifier_sans_changement() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare([{"id": "1"}], [{"id": "1"}], "id")
	var bilan: Dictionary = v.get("resultat", {}).get("bilan", {}) as Dictionary
	return int(bilan.get("ajoutees", 1)) == 0 and int(bilan.get("modifiees", 1)) == 0 and int(bilan.get("supprimees", 1)) == 0

func _verifier_cle_primaire_manquante() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare([{"nom": "a"}], [], "id")
	return not bool(v.get("ok", true))

func _verifier_doublon_refuse() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.compare([{"id": "1"}, {"id": "1"}], [], "id")
	return not bool(v.get("ok", true))

func _verifier_bilan() -> bool:
	var r: Object = _fabriquer()
	r.compare([{"id": "1"}], [{"id": "1"}, {"id": "2"}], "id")
	var b: Dictionary = r.bilan()
	return int(b.get("resultat", {}).get("ajoutees", 0)) == 1

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["ajoutes", _verifier_ajoutes],
		["supprimees", _verifier_supprimees],
		["modifiees", _verifier_modifiees],
		["sans_changement", _verifier_sans_changement],
		["cle_primaire_manquante", _verifier_cle_primaire_manquante],
		["doublon_refuse", _verifier_doublon_refuse],
		["bilan", _verifier_bilan],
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
	print("rowdiff_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
