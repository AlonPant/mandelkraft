extends RefCounted
## tests de ModelRouter : chaines par defaut, enregistrement, degradation
## par charge, ecartement apres echecs repetes, reset, historique, stats.
## aucun reseau : le routeur ne fait que choisir.

func _mr() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/model_router.gd").new()

func test_chaine_defaut() -> String:
	var r: RefCounted = _mr()
	var p: Dictionary = r.call("pick", "tache_inconnue", 0)
	if not bool(p.get("ok", false)):
		return "la chaine par defaut devrait repondre : " + str(p.get("error", ""))
	if str(p.get("model", "")) != "qwen2.5-coder:1.5b":
		return "modele de tete de la chaine par defaut attendu"
	if bool(p.get("degrade", true)):
		return "aucune degradation attendue a charge nulle"
	return ""

func test_register_et_pick() -> String:
	var r: RefCounted = _mr()
	var reg: Dictionary = r.call("register_chain", "code", ["modele_a", "modele_b"])
	if not bool(reg.get("ok", false)):
		return "enregistrement attendu ok : " + str(reg.get("error", ""))
	var p: Dictionary = r.call("pick", "code", 10)
	if not bool(p.get("ok", false)) or str(p.get("model", "")) != "modele_a":
		return "le modele de tete de la chaine code est attendu"
	if int(p.get("rang", -1)) != 0:
		return "rang 0 attendu"
	return ""

func test_register_refus() -> String:
	var r: RefCounted = _mr()
	var vide: Dictionary = r.call("register_chain", "", ["modele_a"])
	if bool(vide.get("ok", true)):
		return "une tache vide devrait etre refusee"
	var trop: Dictionary = r.call("register_chain", "code", ["a", "b", "c", "d", "e"])
	if bool(trop.get("ok", true)):
		return "une chaine de 5 modeles devrait etre refusee (4 maximum)"
	var vide2: Dictionary = r.call("register_chain", "code", [])
	if bool(vide2.get("ok", true)):
		return "une chaine vide devrait etre refusee"
	return ""

func test_plafond_chaines() -> String:
	var r: RefCounted = _mr()
	var i: int = 0
	while i < 15:
		var reg: Dictionary = r.call("register_chain", "tache_" + str(i), ["modele_x"])
		if not bool(reg.get("ok", false)):
			return "les 15 chaines supplementaires devraient passer : " + str(reg.get("error", ""))
		i += 1
	var trop: Dictionary = r.call("register_chain", "tache_en_trop", ["modele_x"])
	if bool(trop.get("ok", true)):
		return "la 17e chaine devrait etre refusee (plafond 16)"
	var remp: Dictionary = r.call("register_chain", "tache_0", ["modele_y"])
	if not bool(remp.get("ok", false)):
		return "remplacer une chaine existante devrait rester possible"
	var p: Dictionary = r.call("pick", "tache_0", 0)
	if str(p.get("model", "")) != "modele_y":
		return "la chaine remplacee devrait etre utilisee"
	return ""

func test_degradation_charge() -> String:
	var r: RefCounted = _mr()
	r.call("register_chain", "code", ["modele_a", "modele_b", "modele_c"])
	var p: Dictionary = r.call("pick", "code", 80)
	if not bool(p.get("ok", false)):
		return "pick attendu ok : " + str(p.get("error", ""))
	if str(p.get("model", "")) != "modele_b" or not bool(p.get("degrade", false)):
		return "a charge 80 le modele suivant est attendu (degradation)"
	var p2: Dictionary = r.call("pick", "code", 70)
	if str(p2.get("model", "")) != "modele_b":
		return "le seuil de degradation est attendu a 70"
	var p3: Dictionary = r.call("pick", "code", 69)
	if str(p3.get("model", "")) != "modele_a":
		return "a charge 69 le modele de tete est attendu"
	return ""

func test_ecartement_echecs() -> String:
	var r: RefCounted = _mr()
	r.call("register_chain", "code", ["modele_a", "modele_b"])
	var ecarte: bool = false
	var i: int = 0
	while i < 3:
		ecarte = bool(r.call("report_failure", "code", "modele_a"))
		i += 1
	if not ecarte:
		return "le 3e echec consecutif devrait ecarter le modele"
	var p: Dictionary = r.call("pick", "code", 0)
	if str(p.get("model", "")) != "modele_b":
		return "le modele sain devrait etre choisi apres ecartement"
	return ""

func test_reset_failures() -> String:
	var r: RefCounted = _mr()
	r.call("register_chain", "code", ["modele_a", "modele_b"])
	r.call("report_failure", "code", "modele_a")
	r.call("report_failure", "code", "modele_a")
	var n: int = int(r.call("reset_failures", "code"))
	if n != 1:
		return "1 cle d echec remise a zero attendue, obtenu : " + str(n)
	var p: Dictionary = r.call("pick", "code", 0)
	if str(p.get("model", "")) != "modele_a":
		return "le modele devrait revenir en tete apres reset"
	return ""

func test_history_et_stats() -> String:
	var r: RefCounted = _mr()
	r.call("pick", "code", 0)
	r.call("pick", "code", 80)
	r.call("pick", "code", 5)
	var h: Array = r.call("history")
	if (h as Array).size() != 3:
		return "3 decisions attendues dans l historique"
	var s: Dictionary = r.call("stats")
	if int(s.get("chaines", 0)) < 2:
		return "au moins 2 chaines attendues (defaut + code)"
	var modeles: int = int(s.get("modeles", 0))
	if modeles < 3:
		return "au moins 3 modeles attendus au total"
	if int(s.get("decisions", 0)) != 3:
		return "3 decisions attendues dans les stats"
	return ""
