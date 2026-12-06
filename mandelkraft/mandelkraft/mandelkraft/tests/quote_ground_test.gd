
extends SceneTree

# Harnais headless pour QuoteGround (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/tools/quote_ground.gd").new()

func _verifier_declare_ok() -> bool:
	var q: Object = _fabriquer()
	var v: Dictionary = q.declare_source("addons/mandelkrafter/ai/core/x.gd", 100)
	return bool(v.get("ok", false))

func _verifier_source_inconnue() -> bool:
	var q: Object = _fabriquer()
	var v: Dictionary = q.check("affirmation", "nulle_part.gd", 1)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return not bool(res.get("cite", true))

func _verifier_ligne_hors() -> bool:
	var q: Object = _fabriquer()
	q.declare_source("addons/mandelkrafter/ai/core/x.gd", 10)
	var v: Dictionary = q.check("affirmation", "addons/mandelkrafter/ai/core/x.gd", 11)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return not bool(res.get("cite", true))

func _verifier_citation_ok() -> bool:
	var q: Object = _fabriquer()
	q.declare_source("addons/mandelkrafter/ai/core/x.gd", 10)
	var v: Dictionary = q.check("affirmation", "addons/mandelkrafter/ai/core/x.gd", 5)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(res.get("cite", false))

func _verifier_affirmation_vide() -> bool:
	var q: Object = _fabriquer()
	var v: Dictionary = q.check("", "addons/mandelkrafter/ai/core/x.gd", 1)
	return not bool(v.get("ok", true))

func _verifier_report_couverture() -> bool:
	var q: Object = _fabriquer()
	q.declare_source("a.gd", 10)
	q.check("un", "a.gd", 1)
	q.check("deux", "a.gd", 999)
	var r: Dictionary = q.report()
	var res: Dictionary = r.get("resultat", {}) as Dictionary
	return int(res.get("total", 0)) == 2 and int(res.get("citees", 0)) == 1

func _verifier_deux_sources() -> bool:
	var q: Object = _fabriquer()
	q.declare_source("a.gd", 10)
	q.declare_source("b.gd", 10)
	var v1: Dictionary = q.check("un", "a.gd", 1)
	var v2: Dictionary = q.check("deux", "b.gd", 2)
	var r1: Dictionary = v1.get("resultat", {}) as Dictionary
	var r2: Dictionary = v2.get("resultat", {}) as Dictionary
	return bool(r1.get("cite", false)) and bool(r2.get("cite", false))

func _verifier_self_test() -> bool:
	var q: Object = _fabriquer()
	var st: Dictionary = q.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["declare_ok", _verifier_declare_ok],
		["source_inconnue", _verifier_source_inconnue],
		["ligne_hors", _verifier_ligne_hors],
		["citation_ok", _verifier_citation_ok],
		["affirmation_vide", _verifier_affirmation_vide],
		["report_couverture", _verifier_report_couverture],
		["deux_sources", _verifier_deux_sources],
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
	print("quoteground_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
