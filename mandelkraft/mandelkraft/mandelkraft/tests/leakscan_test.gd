
extends SceneTree

# Harnais headless pour LeakScan (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/leakscan.gd").new()

func _verifier_detecte_cle() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.scan("ma cle est sk-abcdef12345678 ok")
	return not bool(v.get("resultat", {}).get("propre", true))

func _verifier_detecte_email() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.scan("ecrire a jules@exemple.com")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return not bool(res.get("propre", true)) and int(res.get("score", 0)) == 1

func _verifier_detecte_chemin() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.scan("voir /home/jules/projet/main.gd")
	return not bool(v.get("resultat", {}).get("propre", true))

func _verifier_texte_propre() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.scan("rien a signaler ici")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return bool(res.get("propre", false)) and int(res.get("score", 1)) == 0

func _verifier_score() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.scan("cle sk-aaaaaaaa11111111 et sk-bbbbbbbb22222222 et sk-cccccccc33333333")
	return int(v.get("resultat", {}).get("score", 0)) == 9

func _verifier_rapport_tronque() -> bool:
	var r: Object = _fabriquer()
	var gros: String = ""
	for i in range(8):
		gros += " u" + str(i) + "@mail.com"
	var v: Dictionary = r.scan(gros)
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return int(res.get("total", 0)) == 8 and int((res.get("rapport", []) as Array).size()) == 5

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.scan("")
	return not bool(v.get("ok", true))

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["detecte_cle", _verifier_detecte_cle],
		["detecte_email", _verifier_detecte_email],
		["detecte_chemin", _verifier_detecte_chemin],
		["texte_propre", _verifier_texte_propre],
		["score", _verifier_score],
		["rapport_tronque", _verifier_rapport_tronque],
		["texte_vide", _verifier_texte_vide],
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
	print("leakscan_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
