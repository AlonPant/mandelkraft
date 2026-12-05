extends RefCounted
## tests de la boucle de preuve : preuve, echec simple, 3 echecs identiques,
## empreintes independantes, empreinte vide, plafond d historique, reset,
## stats.

func _pl() -> RefCounted:
	return load("res://addons/mandelkrafter/ai/core/proof_loop.gd").new()

func test_preuve() -> String:
	var p: RefCounted = _pl()
	var r: Dictionary = p.call("record_attempt", "abc123", "")
	if not bool(r.get("ok", false)):
		return "essai ok attendu : " + str(r.get("error", ""))
	if not bool(r.get("prouve", false)):
		return "un essai sans erreur devrait prouver l empreinte"
	if not bool(p.call("is_proven", "abc123")):
		return "is_proven attendu vrai"
	return ""

func test_echec_simple() -> String:
	var p: RefCounted = _pl()
	var r: Dictionary = p.call("record_attempt", "abc123", "2 tests en echec")
	if not bool(r.get("ok", false)):
		return "echec journalise attendu : " + str(r.get("error", ""))
	if bool(r.get("prouve", true)):
		return "un echec ne devrait pas prouver"
	if bool(p.call("is_proven", "abc123")):
		return "is_proven attendu faux"
	if bool(r.get("alternative", true)):
		return "un seul echec ne devrait pas exiger d alternative"
	if int(p.call("failure_count", "abc123")) != 1:
		return "compteur d echecs attendu 1"
	return ""

func test_trois_echecs_identiques() -> String:
	var p: RefCounted = _pl()
	p.call("record_attempt", "boucle", "echec 1")
	p.call("record_attempt", "boucle", "echec 1")
	var r3: Dictionary = p.call("record_attempt", "boucle", "echec 1")
	if not bool(r3.get("alternative", false)):
		return "3 echecs identiques devraient exiger une strategie alternative"
	if not bool(p.call("should_try_alternative", "boucle")):
		return "should_try_alternative attendu vrai"
	return ""

func test_empreintes_independantes() -> String:
	var p: RefCounted = _pl()
	p.call("record_attempt", "a", "echec")
	p.call("record_attempt", "a", "echec")
	p.call("record_attempt", "a", "echec")
	var r: Dictionary = p.call("record_attempt", "b", "echec")
	if bool(r.get("alternative", true)):
		return "une empreinte neuve devrait partir de zero"
	if not bool(p.call("should_try_alternative", "a")):
		return "l empreinte a devrait rester en alternative"
	p.call("record_attempt", "a", "")
	if not bool(p.call("is_proven", "a")):
		return "un essai ok devrait prouver malgre les echecs passes"
	return ""

func test_empreinte_vide() -> String:
	var p: RefCounted = _pl()
	var r: Dictionary = p.call("record_attempt", "", "")
	if bool(r.get("ok", true)):
		return "une empreinte vide devrait etre refusee"
	if bool(p.call("is_proven", "")):
		return "une empreinte vide ne devrait jamais etre prouvee"
	if bool(p.call("should_try_alternative", "")):
		return "une empreinte vide ne devrait jamais etre en alternative"
	return ""

func test_plafond_historique() -> String:
	var p: RefCounted = _pl()
	var i: int = 0
	while i < 70:
		p.call("record_attempt", "emp_" + str(i), "")
		i += 1
	var h: Array = p.call("history")
	if h.size() != 64:
		return "historique attendu plafonne a 64, obtenu : " + str(h.size())
	var premiere: Dictionary = h[0]
	if str(premiere.get("empreinte", "")) != "emp_6":
		return "les plus anciens devraient partir en premier (emp_6 attendu)"
	return ""

func test_reset() -> String:
	var p: RefCounted = _pl()
	p.call("record_attempt", "a", "echec")
	p.call("record_attempt", "a", "echec")
	p.call("reset")
	if bool(p.call("should_try_alternative", "a")):
		return "apres reset, aucun echec ne devrait rester"
	if not (p.call("history") as Array).is_empty():
		return "apres reset, l historique devrait etre vide"
	return ""

func test_stats() -> String:
	var p: RefCounted = _pl()
	p.call("record_attempt", "a", "echec")
	p.call("record_attempt", "a", "echec")
	p.call("record_attempt", "a", "echec")
	p.call("record_attempt", "b", "")
	var s: Dictionary = p.call("stats")
	if int(s.get("essais", 0)) != 4:
		return "4 essais attendus, obtenu : " + str(s.get("essais", 0))
	if int(s.get("prouvees", 0)) != 1:
		return "1 essai prouve attendu"
	if int(s.get("echecs", 0)) != 3:
		return "3 echecs attendus"
	if int(s.get("en_alternative", 0)) != 1:
		return "1 empreinte en alternative attendue"
	return ""
