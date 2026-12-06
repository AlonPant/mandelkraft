
extends SceneTree

# Harnais headless pour StallWatch (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/stall_watch.gd").new()

func _verifier_actif() -> bool:
	var r: Object = _fabriquer()
	r.avance(10)
	var v: Dictionary = r.statut()
	return not bool(v.get("resultat", {}).get("bloque", true))

func _verifier_seuil_bloque() -> bool:
	var r: Object = _fabriquer()
	r.avance(10)
	var h: Object = r._horloge
	h.avance(100)
	var v: Dictionary = r.statut()
	return bool(v.get("resultat", {}).get("bloque", false))

func _verifier_reprise() -> bool:
	var r: Object = _fabriquer()
	r.avance(10)
	var h: Object = r._horloge
	h.avance(100)
	r.statut()
	r.avance(5)
	var v: Dictionary = r.statut()
	return not bool(v.get("resultat", {}).get("bloque", true))

func _verifier_progression() -> bool:
	var r: Object = _fabriquer()
	r.avance(10)
	r.avance(5)
	var v: Dictionary = r.statut()
	return int(v.get("resultat", {}).get("valeur", 0)) == 15

func _verifier_pas_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.avance(0)
	return not bool(v.get("ok", true))

func _verifier_horloge_injectee() -> bool:
	var r: Object = _fabriquer()
	r.avance(1)
	var v: Dictionary = r.statut()
	return bool(v.get("ok", false)) and not bool(v.get("resultat", {}).get("bloque", true))

func _verifier_blocages_comptes() -> bool:
	var r: Object = _fabriquer()
	r.avance(10)
	var h: Object = r._horloge
	h.avance(100)
	r.statut()
	r.avance(5)
	h.avance(100)
	var v: Dictionary = r.statut()
	return int(v.get("resultat", {}).get("blocages", 0)) == 2

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["actif", _verifier_actif],
		["seuil_bloque", _verifier_seuil_bloque],
		["reprise", _verifier_reprise],
		["progression", _verifier_progression],
		["horloge_injectee", _verifier_horloge_injectee],
		["pas_invalide", _verifier_pas_invalide],
		["blocages_comptes", _verifier_blocages_comptes],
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
	print("stallwatch_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
