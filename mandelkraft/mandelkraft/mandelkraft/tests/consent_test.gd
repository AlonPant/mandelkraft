
extends SceneTree

# Harnais headless pour Consent (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/consent.gd").new()

func _verifier_demande_accorde() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.accorde("fichiers", 100)
	return bool(v.get("ok", false))

func _verifier_verifie_refuse() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.verifie("reseau")
	return not bool(v.get("resultat", {}).get("accorde", true))

func _verifier_retire() -> bool:
	var r: Object = _fabriquer()
	r.accorde("fichiers", 100)
	r.retire("fichiers")
	var v: Dictionary = r.verifie("fichiers")
	return not bool(v.get("resultat", {}).get("accorde", true))

func _verifier_expire() -> bool:
	var r: Object = _fabriquer()
	r.accorde("fichiers", 10)
	r.avancer(10)
	var v: Dictionary = r.verifie("fichiers")
	return not bool(v.get("resultat", {}).get("accorde", true))

func _verifier_domaines_separes() -> bool:
	var r: Object = _fabriquer()
	r.accorde("fichiers", 100)
	r.accorde("reseau", 100)
	r.retire("fichiers")
	var v: Dictionary = r.verifie("reseau")
	return bool(v.get("resultat", {}).get("accorde", false))

func _verifier_double_accord() -> bool:
	var r: Object = _fabriquer()
	r.accorde("fichiers", 100)
	var v: Dictionary = r.accorde("fichiers", 200)
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("jusqu_a", 0)) == 200

func _verifier_duree_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.accorde("fichiers", -5)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["demande_accorde", _verifier_demande_accorde],
		["verifie_refuse", _verifier_verifie_refuse],
		["retire", _verifier_retire],
		["expire", _verifier_expire],
		["domaines_separes", _verifier_domaines_separes],
		["double_accord", _verifier_double_accord],
		["duree_invalide", _verifier_duree_invalide],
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
	print("consent_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
