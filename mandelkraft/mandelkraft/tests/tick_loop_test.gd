extends RefCounted

func _tl() -> TickLoop:
	var t: TickLoop = TickLoop.new()
	return t

func _phase_ok(_tick: int) -> String:
	return ""

func _phase_couteuse(_tick: int) -> Dictionary:
	return {"ms": 5, "message": ""}

func _phase_echec(_tick: int) -> String:
	return "erreur simulee"

func test_instantane_aller_retour() -> String:
	var t: TickLoop = _tl()
	t.register_phase("logique", Callable(self, "_phase_ok"))
	t.avancer(32)
	var snap: Dictionary = t.vers_dico()
	t.avancer(32)
	if not t.charger_dico(snap):
		return "la restauration devrait reussir"
	if t.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if t.tick != int(snap.get("tick", -1)):
		return "le compteur de ticks devrait etre restaure"
	return ""
func test_enregistrement_et_doublon() -> String:
	var t: TickLoop = _tl()
	if not bool(t.register_phase("logique", Callable(self, "_phase_ok")).get("ok", false)):
		return "enregistrement refuse"
	if bool(t.register_phase("logique", Callable(self, "_phase_ok")).get("ok", false)):
		return "doublon de phase accepte"
	if bool(t.register_phase("", Callable(self, "_phase_ok")).get("ok", false)):
		return "nom vide accepte"
	return ""

func test_pas_fixe() -> String:
	var t: TickLoop = _tl()
	t.register_phase("logique", Callable(self, "_phase_ok"))
	var r: Dictionary = t.avancer(32)
	if int(r.get("ticks", -1)) != 2:
		return "32 ms devraient produire exactement 2 ticks de 16 ms"
	if int(t.etat().get("en_attente_ms", -1)) != 0:
		return "l accumulateur devrait etre vide"
	return ""

func test_reste_en_attente() -> String:
	var t: TickLoop = _tl()
	t.register_phase("logique", Callable(self, "_phase_ok"))
	t.avancer(20)
	if int(t.etat().get("en_attente_ms", -1)) != 4:
		return "le reste de 4 ms devrait rester en attente"
	t.avancer(12)
	if int(t.etat().get("tick", -1)) != 2:
		return "20 + 12 ms devraient produire 2 ticks au total"
	return ""

func test_duree_negative_refusee() -> String:
	var t: TickLoop = _tl()
	if bool(t.avancer(-1).get("ok", true)):
		return "une duree negative devrait etre refusee"
	if int(t.etat().get("tick", -1)) != 0:
		return "aucun tick ne devrait etre execute"
	return ""

func test_ordre_des_phases() -> String:
	var t: TickLoop = _tl()
	t.register_phase("entrees", Callable(self, "_phase_ok"))
	t.register_phase("logique", Callable(self, "_phase_ok"))
	t.register_phase("rendu", Callable(self, "_phase_ok"))
	var r: Dictionary = t.avancer(16)
	if int(r.get("ticks", 0)) != 1:
		return "un tick devrait etre execute"
	if int(t.etat().get("phases", 0)) != 3:
		return "les 3 phases devraient etre enregistrees"
	return ""

func test_budget_depasse() -> String:
	var t: TickLoop = _tl()
	t.register_phase("lourd", Callable(self, "_phase_couteuse"))
	t.avancer(16)
	if int(t.etat().get("depassements", -1)) != 1:
		return "5 ms par tick devraient depasser le budget de 2 ms"
	return ""

func test_determinisme_empreinte() -> String:
	var t1: TickLoop = _tl()
	var t2: TickLoop = _tl()
	t1.register_phase("logique", Callable(self, "_phase_ok"))
	t2.register_phase("logique", Callable(self, "_phase_ok"))
	t1.avancer(48)
	t2.avancer(16)
	t2.avancer(32)
	if t1.empreinte != t2.empreinte:
		return "deux boucles nourries des memes entrees devraient avoir la meme empreinte"
	t2.avancer(16)
	if t1.empreinte == t2.empreinte:
		return "des ticks supplementaires devraient changer l empreinte"
	return ""

func test_reinitialiser_et_rapport() -> String:
	var t: TickLoop = _tl()
	t.register_phase("logique", Callable(self, "_phase_echec"))
	t.avancer(32)
	t.reinitialiser()
	var e: Dictionary = t.etat()
	if int(e.get("tick", -1)) != 0:
		return "apres remise a zero le tick devrait valoir 0"
	if str(t.rapport()).find("tick 0") < 0:
		return "le rapport devrait afficher tick 0"
	return ""