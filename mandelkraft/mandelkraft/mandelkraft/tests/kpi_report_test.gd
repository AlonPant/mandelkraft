
extends SceneTree

# Harnais headless pour KpiReport (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/kpi_report.gd").new()

func _verifier_kpi_atteint() -> bool:
	var r: Object = _fabriquer()
	r.kpi("couverture", 90, 80)
	var kpis: Array = r.rapport().get("resultat", {}).get("kpis", []) as Array
	return bool((kpis[0] as Dictionary).get("atteint", false))

func _verifier_kpi_rate() -> bool:
	var r: Object = _fabriquer()
	r.kpi("latence", 200, 100)
	var kpis: Array = r.rapport().get("resultat", {}).get("kpis", []) as Array
	return not bool((kpis[0] as Dictionary).get("atteint", true))

func _verifier_rapport_tri() -> bool:
	var r: Object = _fabriquer()
	r.kpi("couverture", 90, 80)
	r.kpi("latence", 200, 100)
	var kpis: Array = r.rapport().get("resultat", {}).get("kpis", []) as Array
	return str((kpis[0] as Dictionary).get("nom", "")) == "latence"

func _verifier_rapport_complet() -> bool:
	var r: Object = _fabriquer()
	r.kpi("couverture", 90, 80)
	r.kpi("latence", 200, 100)
	var v: Dictionary = r.rapport()
	return int(v.get("resultat", {}).get("atteints", 0)) == 1 and int(v.get("resultat", {}).get("total", 0)) == 2

func _verifier_invalide() -> bool:
	var r: Object = _fabriquer()
	var a: Dictionary = r.kpi("x", -1, 10)
	var b: Dictionary = r.kpi("", 1, 1)
	return not bool(a.get("ok", true)) and not bool(b.get("ok", true))

func _verifier_inconnu() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.rapport()
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var i: int = 0
	while i < 30:
		r.kpi("k" + str(i), 1, 1)
		i += 1
	var v: Dictionary = r.kpi("de_trop", 1, 1)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["kpi_atteint", _verifier_kpi_atteint],
		["kpi_rate", _verifier_kpi_rate],
		["rapport_tri", _verifier_rapport_tri],
		["rapport_complet", _verifier_rapport_complet],
		["invalide", _verifier_invalide],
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
	print("kpireport_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
