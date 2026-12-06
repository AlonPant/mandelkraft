
extends SceneTree

# Harnais headless pour DataPort (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/data_port.gd").new()

func _verifier_exporte_ndjson() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.exporte([{"a": "1"}], "ndjson")
	var t: String = v.get("resultat", {}).get("texte", "") as String
	return bool(v.get("ok", false)) and t.find("{\"a\":\"1\"}") >= 0

func _verifier_exporte_csv() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.exporte([{"a": "1", "b": "2"}], "csv")
	var t: String = v.get("resultat", {}).get("texte", "") as String
	return t.begins_with("a,b\n1,2")

func _verifier_importe_ndjson() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.importe("{\"a\": \"1\"}\n{\"a\": \"2\"}\n", "ndjson")
	return int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_importe_csv() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.importe("a,b\n1,2\n", "csv")
	var donnees: Array = v.get("resultat", {}).get("donnees", []) as Array
	return str((donnees[0] as Dictionary).get("b", "")) == "2"

func _verifier_aller_retour() -> bool:
	var r: Object = _fabriquer()
	var e: Dictionary = r.exporte([{"a": "1"}], "ndjson")
	var t: String = e.get("resultat", {}).get("texte", "") as String
	var i: Dictionary = r.importe(t, "ndjson")
	var donnees: Array = i.get("resultat", {}).get("donnees", []) as Array
	return str((donnees[0] as Dictionary).get("a", "")) == "1"

func _verifier_format_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.exporte([{"a": "1"}], "xml")
	return not bool(v.get("ok", true))

func _verifier_donnees_vides() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.exporte([], "ndjson")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["exporte_ndjson", _verifier_exporte_ndjson],
		["exporte_csv", _verifier_exporte_csv],
		["importe_ndjson", _verifier_importe_ndjson],
		["importe_csv", _verifier_importe_csv],
		["aller_retour", _verifier_aller_retour],
		["format_inconnu", _verifier_format_inconnu],
		["donnees_vides", _verifier_donnees_vides],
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
	print("dataport_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
