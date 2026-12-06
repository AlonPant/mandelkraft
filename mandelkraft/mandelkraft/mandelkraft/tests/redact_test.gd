
extends SceneTree

# Harnais headless pour Redact (8 tests). Sans class_name. Sans reseau.
func _fabriquer() -> Object:
	return load("res://addons/mandelkrafter/ai/core/redact.gd").new()

func _verifier_email_masque() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.redige("ecrire a jules@exemple.com merci")
	var t: String = v.get("resultat", {}).get("texte", "@") as String
	return t.find("@") < 0 and t.find("<<JETON_") >= 0

func _verifier_cle_masquee() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.redige("cle sk-abcdef12345678 fin")
	var t: String = v.get("resultat", {}).get("texte", "sk-") as String
	return t.find("sk-") < 0

func _verifier_restaure() -> bool:
	var r: Object = _fabriquer()
	var v1: Dictionary = r.redige("ecrire a jules@exemple.com merci")
	var t1: String = v1.get("resultat", {}).get("texte", "") as String
	var v2: Dictionary = r.restaure(t1)
	var t2: String = v2.get("resultat", {}).get("texte", "") as String
	return t2.find("jules@exemple.com") >= 0

func _verifier_aucun_motif() -> bool:
	var r: Object = _fabriquer()
	var v: Dictionary = r.redige("rien a signaler")
	var res: Dictionary = v.get("resultat", {}) as Dictionary
	return (res.get("texte", "x") as String) == "rien a signaler" and int(res.get("masques", 1)) == 0

func _verifier_jetons_distincts() -> bool:
	var r: Object = _fabriquer()
	r.redige("ecrire a jules@exemple.com")
	r.redige("cle sk-abcdef12345678")
	var v: Dictionary = r.redige("a x@y.com b z@w.com")
	return int(v.get("resultat", {}).get("jetons", 0)) == 4

func _verifier_texte_vide() -> bool:
	var r: Object = _fabriquer()
	return not bool(r.redige("").get("ok", true))

func _verifier_plafond() -> bool:
	var r: Object = _fabriquer()
	var gros: String = ""
	for i in range(60):
		gros += " u" + str(i) + "@mail.com"
	var v: Dictionary = r.redige(gros)
	return int(v.get("resultat", {}).get("jetons", 99)) == 50

func _verifier_self_test() -> bool:
	var r: Object = _fabriquer()
	var st: Dictionary = r.self_test()
	return bool(st.get("ok", false))

func _initialize() -> void:
	var tests: Array = [
		["email_masque", _verifier_email_masque],
		["cle_masquee", _verifier_cle_masquee],
		["restaure", _verifier_restaure],
		["aucun_motif", _verifier_aucun_motif],
		["jetons_distincts", _verifier_jetons_distincts],
		["texte_vide", _verifier_texte_vide],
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
	print("redact_test : " + str(tests.size() - echecs) + "/" + str(tests.size()))
	if echecs == 0:
		quit(0)
	else:
		quit(1)
