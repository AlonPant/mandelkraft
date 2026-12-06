extends RefCounted

func _b() -> MpscBus:
	var b: MpscBus = MpscBus.new()
	return b

func test_instantane_aller_retour() -> String:
	var b: MpscBus = _b()
	b.publier("p1", "m1")
	var snap: Dictionary = b.vers_dico()
	b.publier("p1", "m2")
	if not b.charger_dico(snap):
		return "la restauration devrait reussir"
	if b.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if b.en_attente() != 1:
		return "un seul message devrait etre en attente"
	return ""
func test_publier_consommer() -> String:
	var b: MpscBus = _b()
	if not bool(b.publier("ia", "bonjour")):
		return "la publication devrait reussir"
	var sortis: PackedStringArray = b.consommer(4)
	if sortis.size() != 1:
		return "1 message devrait etre consomme"
	if str(sortis[0]) != "ia>bonjour":
		return "le message devrait porter son producteur"
	return ""

func test_deux_producteurs_equite() -> String:
	var b: MpscBus = _b()
	b.publier("a", "m1")
	b.publier("b", "m2")
	b.publier("a", "m3")
	var sortis: PackedStringArray = b.consommer(10)
	if sortis.size() != 3:
		return "3 messages devraient etre consommes"
	if str(sortis[0]).begins_with("a>") and str(sortis[1]).begins_with("b>"):
		return ""
	return "les anneaux devraient etre servis a tour de role"

func test_sature_ecrasement() -> String:
	var b: MpscBus = _b()
	for i: int in range(MpscBus.MAX_ANNEAU + 4):
		b.publier("x", "n" + str(i))
	var s: Dictionary = b.stats()
	if int(s.get("perdus", -1)) != 4:
		return "4 messages devraient avoir ete ecrases"
	if b.en_attente() != MpscBus.MAX_ANNEAU:
		return "l anneau devrait etre plein"
	return ""

func test_producteur_invalide() -> String:
	var b: MpscBus = _b()
	if bool(b.publier("", "x")):
		return "un producteur vide devrait etre refuse"
	if bool(b.publier("un-producteur-beaucoup-trop-long", "x")):
		return "un producteur trop long devrait etre refuse"
	if bool(b.publier("ia", "  ")):
		return "un message vide devrait etre refuse"
	return ""

func test_max_producteurs() -> String:
	var b: MpscBus = _b()
	for i: int in range(MpscBus.MAX_PRODUCTEURS):
		if not bool(b.publier("p" + str(i), "m")):
			return "le producteur " + str(i) + " devrait etre accepte"
	if bool(b.publier("p_en_trop", "m")):
		return "le 9e producteur devrait etre refuse"
	if b.producteurs().size() != MpscBus.MAX_PRODUCTEURS:
		return "8 producteurs devraient etre enregistres"
	return ""

func test_message_tronque() -> String:
	var b: MpscBus = _b()
	var long: String = ""
	for i: int in range(700):
		long += "z"
	b.publier("ia", long)
	var sortis: PackedStringArray = b.consommer(1)
	if str(sortis[0]).length() > 3 + MpscBus.MSG_MAX:
		return "le message devrait etre tronque"
	return ""

func test_reset() -> String:
	var b: MpscBus = _b()
	b.publier("ia", "x")
	b.reset()
	if b.en_attente() != 0:
		return "apres reset le bus devrait etre vide"
	if b.producteurs().size() != 0:
		return "apres reset les producteurs devraient etre effaces"
	if str(b.rapport()).find("0 message(s)") < 0:
		return "le rapport devrait montrer un bus vide"
	return ""

func test_rapport() -> String:
	var b: MpscBus = _b()
	b.publier("ia", "x")
	if str(b.rapport()).find("1 message(s)") < 0:
		return "le rapport devrait compter les messages"
	return ""