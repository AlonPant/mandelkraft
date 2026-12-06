
extends SceneTree

# Harnais headless pour AuditTrail (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/audit_trail.gd").new()

func _verifier_evenement_ok() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.evenement("ecriture", "fichier x")
	return bool(v.get("ok", false)) and int(v.get("resultat", {}).get("quand", 0)) == 1000

func _verifier_horodatage() -> bool:
	var r: Object = _fabriquer()
	r.evenement("ecriture", "a")
	r.avancer(10)
	var v: Dictionary = r.evenement("lecture", "b")
	return int(v.get("resultat", {}).get("quand", 0)) == 1010

func _verifier_filtre_categorie() -> bool:
	var r: Object = _fabriquer()
	r.evenement("ecriture", "a")
	r.evenement("lecture", "b")
	var v: Dictionary = r.filtre("ecriture")
	return int(v.get("resultat", {}).get("entrees", 0)) == 1

func _verifier_export() -> bool:
	var r: Object = _fabriquer()
	r.evenement("ecriture", "a")
	r.evenement("lecture", "b")
	var v: Dictionary = r.export()
	var t: String = v.get("resultat", {}).get("texte", "") as String
	return t.find("[ecriture]") >= 0 and t.find("[lecture]") >= 0

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	for i in range(205):
		r.evenement("boucle", "e" + str(i))
	var v: Dictionary = r.filtre("boucle")
	return int(v.get("resultat", {}).get("entrees", 0)) == 200

func _verifier_categorie_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.evenement("", "x")
	return not bool(v.get("ok", true))

func _verifier_message_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.evenement("ecriture", "")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["evenement_ok", _verifier_evenement_ok],
		["horodatage", _verifier_horodatage],
		["filtre_categorie", _verifier_filtre_categorie],
		["export", _verifier_export],
		["plafond", _verifier_plafond],
		["categorie_vide", _verifier_categorie_vide],
		["message_vide", _verifier_message_vide],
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
	print("audittrail_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
