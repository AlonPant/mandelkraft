
extends SceneTree

# Harnais headless pour Breadcrumb (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/breadcrumb.gd").new("projet")

func _verifier_segment_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.va("dossier")
	return bool(v.get("ok", false))

func _verifier_retour_dernier() -> bool:
	var r: Object = _fabriquer()
	r.va("dossier")
	var v: Dictionary = r.retour_dernier()
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("profondeur", 9)) == 0

func _verifier_retour_niveau() -> bool:
	var r: Object = _fabriquer()
	r.va("dossier")
	r.va("fichier")
	var v: Dictionary = r.retour_niveau(1)
	return str(v.get("resultat", {}).get("segment", "")) == "dossier"

func _verifier_rendu() -> bool:
	var r: Object = _fabriquer()
	r.va("dossier")
	var v: Dictionary = r.rendu()
	return (v.get("resultat", {}).get("texte", "") as String) == "projet > dossier"

func _verifier_troncature() -> bool:
	var r: Object = load("res://addons/mandelkrafter/ai/core/breadcrumb.gd").new("r")
	var dernier: Dictionary = {}
	for i in range(9):
		dernier = r.va("n" + str(i))
	return not bool(dernier.get("ok", true))

func _verifier_segment_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.va("")
	return not bool(v.get("ok", true))

func _verifier_racine() -> bool:
	var r: Object = _fabriquer()
	r.va("dossier")
	var v: Dictionary = r.retour_niveau(0)
	return str(v.get("resultat", {}).get("segment", "")) == "projet"

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["segment_ok", _verifier_segment_ok],
		["retour_dernier", _verifier_retour_dernier],
		["retour_niveau", _verifier_retour_niveau],
		["rendu", _verifier_rendu],
		["troncature", _verifier_troncature],
		["segment_vide", _verifier_segment_vide],
		["racine", _verifier_racine],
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
	print("breadcrumb_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
