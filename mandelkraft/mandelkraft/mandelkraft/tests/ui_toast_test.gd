extends RefCounted
## tests headless de UiToast. aucun fichier, aucun reseau.

func _ut() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/ui/ui_toast.gd").new()

func test_push_et_actifs() -> String:
	var ut: RefCounted = _ut()
	ut.call("push", "sauvegarde ok", 5.0, 100.0)
	var a: Array = ut.call("actifs", 101.0)
	if a.size() != 1:
		return "1 message actif attendu"
	var m: Dictionary = a[0] as Dictionary
	if str(m.get("texte", "")) != "sauvegarde ok":
		return "le texte du message devrait etre conserve"
	if float(m.get("reste_s", 0.0)) < 3.9 or float(m.get("reste_s", 0.0)) > 4.1:
		return "reste attendu : environ 4 secondes"
	return ""

func test_expiration_purge() -> String:
	var ut: RefCounted = _ut()
	ut.call("push", "bref", 2.0, 100.0)
	ut.call("push", "long", 20.0, 101.0)
	var a: Array = ut.call("actifs", 103.0)
	if a.size() != 1:
		return "le message expire devrait etre purge"
	var m: Dictionary = a[0] as Dictionary
	if str(m.get("texte", "")) != "long":
		return "le message long devrait rester actif"
	return ""

func test_duree_bornee() -> String:
	var ut: RefCounted = _ut()
	ut.call("push", "trop long", 500.0, 0.0)
	var a: Array = ut.call("actifs", 1.0)
	var m: Dictionary = a[0] as Dictionary
	if float(m.get("reste_s", 0.0)) > 30.1:
		return "la duree devrait etre plafonnee a DUREE_MAX"
	ut.call("push", "trop court", 0.01, 0.0)
	var b: Array = ut.call("actifs", 0.5)
	if b.size() != 2:
		return "les deux messages devraient etre actifs"
	var court: Dictionary = b[1] as Dictionary
	if str(court.get("texte", "")) != "trop court":
		return "le message court devrait etre le dernier"
	if float(court.get("reste_s", 0.0)) < 0.4 or float(court.get("reste_s", 0.0)) > 0.6:
		return "la duree devrait etre relevee a DUREE_MIN (reste d environ 0,5 s)"
	return ""

func test_plafond_evine_ancien() -> String:
	var ut: RefCounted = _ut()
	for i in range(7):
		ut.call("push", "m" + str(i), 60.0, float(i))
	var a: Array = ut.call("actifs", 0.5)
	if a.size() != 5:
		return "le plafond devrait limiter a 5 messages"
	var m: Dictionary = a[0] as Dictionary
	if str(m.get("texte", "")) != "m2":
		return "les plus anciens devraient etre evines (m2 attendu)"
	return ""

func test_texte_vide_ignore() -> String:
	var ut: RefCounted = _ut()
	ut.call("push", "   ", 5.0, 0.0)
	if not bool(ut.call("vide")):
		return "un texte vide devrait etre ignore"
	return ""

func test_vide() -> String:
	var ut: RefCounted = _ut()
	if not bool(ut.call("vide")):
		return "un UiToast neuf devrait etre vide"
	ut.call("push", "x", 1.0, 0.0)
	ut.call("actifs", 100.0)
	if not bool(ut.call("vide")):
		return "apres purge, le toast devrait etre vide"
	return ""

func test_ordre_chronologique() -> String:
	var ut: RefCounted = _ut()
	ut.call("push", "premier", 10.0, 0.0)
	ut.call("push", "second", 10.0, 1.0)
	var a: Array = ut.call("actifs", 2.0)
	var m: Dictionary = a[0] as Dictionary
	if str(m.get("texte", "")) != "premier":
		return "l ordre d arrivee devrait etre conserve"
	return ""
