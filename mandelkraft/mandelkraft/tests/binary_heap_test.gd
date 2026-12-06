extends RefCounted

func _h(cap: int = 64) -> BinaryHeap:
	var h: BinaryHeap = BinaryHeap.new(cap)
	return h

func test_instantane_aller_retour() -> String:
	var h: BinaryHeap = _h(16)
	h.pousser(1.0, "a")
	var snap: Dictionary = h.vers_dico()
	h.pousser(2.0, "b")
	if not h.charger_dico(snap):
		return "la restauration devrait reussir"
	if h.vers_dico() != snap:
		return "l etat restaure devrait egaler l instantane"
	if h.taille() != 1 or str(h.depiler().get("valeur", "")) != "a":
		return "le tas devrait etre restore a l identique"
	return ""
func test_pousser_depiler_ordre() -> String:
	var h: BinaryHeap = _h()
	h.pousser(5.0, "cinq")
	h.pousser(1.0, "un")
	h.pousser(3.0, "trois")
	var e1: Dictionary = h.depiler()
	var e2: Dictionary = h.depiler()
	var e3: Dictionary = h.depiler()
	if str(e1.get("valeur", "")) != "un":
		return "le premier depile devrait etre un"
	if str(e2.get("valeur", "")) != "trois":
		return "le second depile devrait etre trois"
	if str(e3.get("valeur", "")) != "cinq":
		return "le troisieme depile devrait etre cinq"
	return ""

func test_sommet_sans_depiler() -> String:
	var h: BinaryHeap = _h()
	h.pousser(7.0, "sept")
	h.pousser(2.0, "deux")
	var s: Dictionary = h.sommet()
	if str(s.get("valeur", "")) != "deux":
		return "le sommet devrait etre deux"
	if h.taille() != 2:
		return "le sommet ne devrait pas depiler"
	return ""

func test_depiler_vide() -> String:
	var h: BinaryHeap = _h()
	var e: Dictionary = h.depiler()
	if bool(e.get("ok", true)):
		return "depiler un tas vide devrait echouer"
	return ""

func test_refus() -> String:
	var h: BinaryHeap = _h()
	if bool(h.pousser(1.0, "")):
		return "une valeur vide devrait etre refusee"
	var h2: BinaryHeap = BinaryHeap.new(8)
	for i: int in range(10):
		h2.pousser(float(i), "v" + str(i))
	if h2.taille() != 8:
		return "le tas devrait etre sature a sa capacite"
	return ""

func test_priorites_egales() -> String:
	var h: BinaryHeap = _h()
	h.pousser(1.0, "premier")
	h.pousser(1.0, "second")
	var e: Dictionary = h.depiler()
	if str(e.get("valeur", "")) != "premier":
		return "a priorite egale l ancien devrait sortir d abord"
	return ""

func test_priorites_negatives() -> String:
	var h: BinaryHeap = _h()
	h.pousser(0.0, "zero")
	h.pousser(-5.0, "moins")
	var e: Dictionary = h.depiler()
	if str(e.get("valeur", "")) != "moins":
		return "la priorite negative devrait sortir en premier"
	return ""

func test_vider() -> String:
	var h: BinaryHeap = _h()
	h.pousser(1.0, "a")
	h.vider()
	if h.taille() != 0:
		return "apres vidage le tas devrait etre vide"
	if str(h.rapport()).find("0 entree(s)") < 0:
		return "le rapport devrait montrer un tas vide"
	return ""

func test_rapport() -> String:
	var h: BinaryHeap = _h()
	h.pousser(1.0, "alpha")
	if str(h.rapport()).find("alpha") < 0:
		return "le rapport devrait nommer le sommet"
	return ""