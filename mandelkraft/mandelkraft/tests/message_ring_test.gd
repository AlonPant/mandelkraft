extends RefCounted

func _ring() -> MessageRing:
	var r: MessageRing = MessageRing.new(8)
	return r

func test_instantane_aller_retour() -> String:
	var r: MessageRing = _ring()
	r.publier(1, "a")
	var snap: Dictionary = r.vers_dico()
	r.publier(1, "b")
	if not r.charger_dico(snap):
		return "la restauration devrait reussir"
	if r.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	var c: Dictionary = r.consommer()
	if str(c.get("charge", "")) != "a":
		return "le premier message devrait etre restaure"
	return ""
func test_publier_consommer_fifo() -> String:
	var r: MessageRing = _ring()
	r.publier(1, "premier")
	r.publier(2, "second")
	var e1: Dictionary = r.consommer()
	var e2: Dictionary = r.consommer()
	if int(e1.get("canal", 0)) != 1:
		return "le premier evenement consomme devrait etre le canal 1"
	if int(e2.get("canal", 0)) != 2:
		return "le second evenement consomme devrait etre le canal 2"
	return ""

func test_charge_conservee() -> String:
	var r: MessageRing = _ring()
	r.publier(5, "bonjour")
	var e: Dictionary = r.consommer()
	if str(e.get("charge", "")) != "bonjour":
		return "la charge utile devrait etre conservee"
	return ""

func test_file_vide() -> String:
	var r: MessageRing = _ring()
	if bool(r.consommer().get("ok", true)):
		return "consommer une file vide devrait echouer"
	return ""

func test_ecrasement_plus_ancien() -> String:
	var r: MessageRing = _ring()
	for i: int in range(10):
		r.publier(i, "e" + str(i))
	if r.nb_ecrasements() != 2:
		return "2 ecrasements devraient etre comptes pour 10 publications dans une file de 8"
	var e: Dictionary = r.consommer()
	if int(e.get("canal", 0)) != 2:
		return "les deux plus anciens devraient avoir ete ecrases"
	return ""

func test_enchainement_circulaire() -> String:
	var r: MessageRing = _ring()
	for i: int in range(20):
		r.publier(i % 3, "p" + str(i))
	var vus: int = 0
	while bool(r.consommer().get("ok", false)):
		vus += 1
	if vus != 8:
		return "la file de 8 devrait rendre exactement 8 evenements"
	return ""

func test_canal_negatif_refuse() -> String:
	var r: MessageRing = _ring()
	if r.publier(-1, "x"):
		return "un canal negatif devrait etre refuse"
	return ""

func test_vider() -> String:
	var r: MessageRing = _ring()
	r.publier(1, "a")
	r.publier(2, "b")
	r.vider()
	if r.consommer().get("ok", false):
		return "la file videe devrait etre vide"
	if str(r.rapport()).find("0 / 8") < 0:
		return "le rapport devrait afficher une file vide"
	return ""

func test_rapport_ecrasements() -> String:
	var r: MessageRing = _ring()
	for i: int in range(12):
		r.publier(1, "x")
	if str(r.rapport()).find("4 ecrasement") < 0:
		return "le rapport devrait afficher 4 ecrasements"
	return ""