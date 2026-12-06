
extends SceneTree

# Harnais headless pour MainPath (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/main_path.gd").new()

func _verifier_chemin_complet() -> bool:
	var r: Object = _fabriquer()
	var chemin: Array = [{"nom": "preparation", "ok": true}, {"nom": "action", "ok": true}, {"nom": "verification", "ok": true}]
	var v: Dictionary = r.joue(chemin)
	return bool(v.get("resultat", {}).get("succes", false))

func _verifier_echec_au_milieu() -> bool:
	var r: Object = _fabriquer()
	var casse: Array = [{"nom": "preparation", "ok": true}, {"nom": "action", "ok": false}, {"nom": "verification", "ok": true}]
	var v: Dictionary = r.joue(casse)
	return str(v.get("resultat", {}).get("echec", "")) == "action"

func _verifier_arret_premier_echec() -> bool:
	var r: Object = _fabriquer()
	var casse: Array = [{"nom": "preparation", "ok": true}, {"nom": "action", "ok": false}, {"nom": "verification", "ok": false}]
	var v: Dictionary = r.joue(casse)
	return int((v.get("resultat", {}).get("passeees", []) as Array).size()) == 1

func _verifier_bilan() -> bool:
	var r: Object = _fabriquer()
	r.joue([{"nom": "a", "ok": true}])
	var b: Dictionary = r.bilan()
	return int(b.get("resultat", {}).get("passeees", 0)) == 1

func _verifier_etape_invalide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue([{"ok": true}])
	return not bool(v.get("ok", true))

func _verifier_etapes_vides() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.joue([])
	return not bool(v.get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: Array = []
	for i in range(51):
		gros.append({"nom": "e" + str(i), "ok": true})
	var v: Dictionary = r.joue(gros)
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["chemin_complet", _verifier_chemin_complet],
		["echec_au_milieu", _verifier_echec_au_milieu],
		["arret_premier_echec", _verifier_arret_premier_echec],
		["bilan", _verifier_bilan],
		["etape_invalide", _verifier_etape_invalide],
		["etapes_vides", _verifier_etapes_vides],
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
	print("mainpath_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
