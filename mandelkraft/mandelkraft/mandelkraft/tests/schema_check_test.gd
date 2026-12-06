
extends SceneTree

# Harnais headless pour SchemaCheck (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	var schema: Dictionary = {
		"nom": {"type": "texte", "obligatoire": true},
		"actif": {"type": "booleen", "obligatoire": true}
	}
	return load("res://addons/mandelkrafter/ai/core/schema_check.gd").new(schema)

func _verifier_valide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie({"nom": "alice", "actif": true})
	return bool(v.get("resultat", {}).get("valide", false))

func _verifier_champ_manquant() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie({"actif": true})
	return not bool(v.get("resultat", {}).get("valide", true))

func _verifier_type_faux() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie({"nom": 12, "actif": true})
	return not bool(v.get("resultat", {}).get("valide", true))

func _verifier_champ_surplus() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie({"nom": "a", "actif": true, "xyz": 1})
	return not bool(v.get("resultat", {}).get("valide", true))

func _verifier_optionnel() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie({"nom": "a", "actif": true})
	return bool(v.get("resultat", {}).get("valide", false))

func _verifier_ecarts_plafonnes() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/schema_check.gd").new({"a": {"type": "texte", "obligatoire": true}})
	var gros: Dictionary = {}
	for i in range(25):
		gros["champ" + str(i)] = 1
	r.verifie(gros)
	var e: Array = r.ecarts().get("resultat", {}).get("ecarts", []) as Array
	return e.size() == 20

func _verifier_schema_vide() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/schema_check.gd").new()
	var v: Dictionary = r.verifie({"nimporte": 1})
	return not bool(v.get("resultat", {}).get("valide", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["valide", _verifier_valide],
		["champ_manquant", _verifier_champ_manquant],
		["type_faux", _verifier_type_faux],
		["champ_surplus", _verifier_champ_surplus],
		["optionnel", _verifier_optionnel],
		["ecarts_plafonnes", _verifier_ecarts_plafonnes],
		["schema_vide", _verifier_schema_vide],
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
	print("schemacheck_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
